import 'package:flutter_test/flutter_test.dart';
import 'package:security_access/data/repositories/in_memory_auditoria_repository.dart';
import 'package:security_access/data/repositories/in_memory_auth_repository.dart';
import 'package:security_access/data/repositories/in_memory_invitacion_repository.dart';
import 'package:security_access/data/seed/cuentas_semilla.dart';
import 'package:security_access/domain/entities/estado_cuenta.dart';
import 'package:security_access/domain/entities/estado_visita.dart';
import 'package:security_access/domain/entities/rol_usuario.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/domain/usecases/consultar_auditoria.dart';
import 'package:security_access/domain/usecases/consultar_reporte_accesos.dart';
import 'package:security_access/domain/usecases/exportar_reporte_csv.dart';
import 'package:security_access/domain/usecases/iniciar_sesion.dart';
import 'package:security_access/domain/usecases/registrar_auditoria.dart';
import 'package:security_access/domain/usecases/resultado_inicio_sesion.dart';

void main() {
  final momento = DateTime(2026, 11, 24, 10, 30);
  const admin = Usuario(
    id: 'usr-admin',
    nombre: 'Ana Administradora',
    correo: 'admin@securityaccess.com',
    telefono: '555',
    rol: RolUsuario.administrador,
    estado: EstadoCuenta.activo,
  );
  const guardia = Usuario(
    id: 'usr-guardia',
    nombre: 'Marta Guardia',
    correo: 'guardia@securityaccess.com',
    telefono: '555',
    rol: RolUsuario.guardia,
    estado: EstadoCuenta.activo,
  );

  test('el inicio correcto y el fallido quedan en la auditoría', () async {
    final repositorio = InMemoryAuditoriaRepository();
    final auditoria = RegistrarAuditoria(repositorio, ahora: () => momento);
    final iniciar = IniciarSesion(
      InMemoryAuthRepository(CuentasSemilla.registros),
      auditoria: auditoria,
    );

    final desconocido = await iniciar(
      correo: 'nadie@securityaccess.com',
      contrasena: '12345678',
    );
    final incorrecta = await iniciar(
      correo: 'admin@securityaccess.com',
      contrasena: 'incorrecta',
    );
    final correcto = await iniciar(
      correo: 'admin@securityaccess.com',
      contrasena: 'Admin1234',
    );

    expect(desconocido, isA<InicioSesionCredencialesInvalidas>());
    expect(incorrecta, isA<InicioSesionCredencialesInvalidas>());
    expect(correcto, isA<InicioSesionExitoso>());

    final registros = await repositorio.listar();
    expect(registros, hasLength(3));
    expect(registros.first.usuarioNombre, 'nadie@securityaccess.com');
    expect(registros.first.resultado, 'Credenciales inválidas');
    expect(registros[1].usuarioNombre, 'Ana Administradora');
    expect(registros.last.operacion, 'Iniciar sesión');
    expect(registros.last.resultado, 'Correcto');
    expect(registros.last.rol, 'Administrador');
  });

  test(
    'solo el administrador consulta y los filtros acotan el resultado',
    () async {
      final repositorio = InMemoryAuditoriaRepository();
      var marca = momento;
      final auditoria = RegistrarAuditoria(repositorio, ahora: () => marca);
      await auditoria.anotar(
        usuario: admin,
        operacion: 'Crear vivienda',
        vivienda: '101',
        resultado: 'Correcto',
      );
      marca = momento.add(const Duration(minutes: 5));
      await auditoria.anotar(
        usuario: guardia,
        operacion: 'Registrar entrada',
        vivienda: '202',
        resultado: 'Código QR inválido',
      );
      final consultar = ConsultarAuditoria(repositorio);

      expect(await consultar(solicitante: guardia), isEmpty);
      final todas = await consultar(solicitante: admin);
      expect(todas, hasLength(2));
      expect(todas.first.operacion, 'Registrar entrada');

      final porVivienda = await consultar(solicitante: admin, vivienda: '101');
      expect(porVivienda, hasLength(1));
      expect(porVivienda.single.usuarioNombre, 'Ana Administradora');

      final porRol = await consultar(solicitante: admin, rol: 'Guardia');
      expect(porRol.single.resultado, 'Código QR inválido');

      final fueraDeRango = await consultar(
        solicitante: admin,
        desde: DateTime(2026, 11, 25),
      );
      expect(fueraDeRango, isEmpty);
    },
  );

  test(
    'el csv respeta el filtro y la exportación vacía avisa y se audita',
    () async {
      final invitaciones = InMemoryInvitacionRepository(
        visitas: [
          Visita(
            id: 'vis-1',
            viviendaId: 'viv-1',
            viviendaNumero: '101',
            residenteId: 'usr-residente',
            nombreVisitante: 'Ana Visitante',
            fecha: DateTime(2026, 11, 20, 9),
            entrada: DateTime(2026, 11, 20, 9),
            salida: DateTime(2026, 11, 20, 11),
            estado: EstadoVisita.completada,
            guardiaId: 'usr-guardia',
            numeroIdentificacion: 'ABC123',
          ),
        ],
      );
      final auth = InMemoryAuthRepository(CuentasSemilla.registros);
      final consultar = ConsultarReporteAccesos(invitaciones, auth);
      final repositorio = InMemoryAuditoriaRepository();
      final exportar = ExportarReporteCsv(
        consultar,
        RegistrarAuditoria(repositorio, ahora: () => momento),
      );

      final vacio = await exportar(administrador: admin, vivienda: '999');
      expect(vacio, isA<ExportacionVacia>());

      final lista = await exportar(administrador: admin, vivienda: '101');
      expect(lista, isA<ExportacionLista>());
      final contenido = (lista as ExportacionLista).contenido;
      expect(
        contenido,
        startsWith('Visitante,Vivienda,Entrada,Salida,Guardia'),
      );
      expect(contenido, contains('Ana Visitante'));
      expect(contenido, contains('101'));
      expect(contenido, contains('20/11/2026 09:00'));
      expect(lista.nombre, 'reporte-accesos.csv');

      final ajeno = await exportar(administrador: guardia);
      expect(ajeno, isA<ExportacionNoAutorizada>());

      final registros = await repositorio.listar();
      expect(registros, hasLength(2));
      expect(registros.first.resultado, 'No hay datos para exportar');
      expect(registros.last.operacion, 'Exportar reporte');
      expect(registros.last.resultado, 'Correcto');
    },
  );
}

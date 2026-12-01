import 'dart:io';

import 'package:mysql_client/mysql_client.dart';
import 'package:servidor/almacen_datos.dart';
import 'package:servidor/almacen_datos_mysql.dart';
import 'package:servidor/almacen_usuarios_mysql.dart';
import 'package:servidor/configuracion.dart';
import 'package:test/test.dart';

void main() {
  test('MySQL guarda y devuelve vivienda, visita y auditoría', () async {
    if (!File('config.json').existsSync()) {
      markTestSkipped('Sin config.json no se prueba MySQL.');
      return;
    }
    final config = Configuracion.leer();
    final viviendas = AlmacenViviendasMysql(config);
    final accesos = AlmacenAccesosMysql(config);
    final auditoria = AlmacenAuditoriaMysql(config);
    await viviendas.preparar();
    await accesos.preparar();
    await auditoria.preparar();

    final marca = DateTime.now().millisecondsSinceEpoch.toString();
    final viviendaId = 'viv-prueba-$marca';
    final visitaId = 'vis-prueba-$marca';
    final auditoriaId = 'aud-prueba-$marca';
    addTearDown(() => _limpiar(config, viviendaId, visitaId, auditoriaId));

    await viviendas.guardar(
      ViviendaRegistro(
        id: viviendaId,
        numero: 'prueba-$marca',
        direccion: 'Calle de prueba',
        estado: 'disponible',
      ),
    );
    await accesos.guardarVisita(
      VisitaRegistro(
        id: visitaId,
        viviendaId: viviendaId,
        residenteId: 'usr-prueba',
        nombreVisitante: 'Visita de prueba',
        fecha: '2026-12-01T10:00:00.000',
        estado: 'dentro',
        viviendaNumero: 'prueba-$marca',
      ),
    );
    await auditoria.agregar(
      AuditoriaRegistro(
        id: auditoriaId,
        fecha: '2026-12-01T10:00:00.000',
        usuarioNombre: 'Ana',
        rol: 'Administrador',
        operacion: 'Prueba',
        resultado: 'Correcto',
      ),
    );

    final vivienda = await viviendas.buscarPorId(viviendaId);
    final visitas = await accesos.listarVisitas();
    final registros = await auditoria.listar();

    expect(vivienda?.direccion, 'Calle de prueba');
    expect(
      visitas.where((visita) => visita.id == visitaId).single.nombreVisitante,
      'Visita de prueba',
    );
    expect(
      registros
          .where((registro) => registro.id == auditoriaId)
          .single
          .resultado,
      'Correcto',
    );
  });

  test('MySQL conserva el código de recuperación', () async {
    if (!File('config.json').existsSync()) {
      markTestSkipped('Sin config.json no se prueba MySQL.');
      return;
    }
    final config = Configuracion.leer();
    final usuarios = AlmacenUsuariosMysql(config);
    await usuarios.preparar();
    const codigo = '654321';
    addTearDown(() => usuarios.consumirCodigoRecuperacion(codigo));

    await usuarios.guardarCodigoRecuperacion(
      codigo: codigo,
      correo: 'admin@securityaccess.com',
      vence: '2026-12-01T10:15:00.000',
    );
    final guardado = await usuarios.buscarCodigoRecuperacion(codigo);
    await usuarios.consumirCodigoRecuperacion(codigo);
    final despues = await usuarios.buscarCodigoRecuperacion(codigo);

    expect(guardado?.correo, 'admin@securityaccess.com');
    expect(guardado?.vence, '2026-12-01T10:15:00.000');
    expect(despues, isNull);
  });
}

Future<void> _limpiar(
  Configuracion config,
  String viviendaId,
  String visitaId,
  String auditoriaId,
) async {
  final conexion = await MySQLConnection.createConnection(
    host: config.host,
    port: config.puertoMysql,
    userName: config.usuario,
    password: config.contrasena,
    databaseName: config.base,
    secure: true,
  );
  await conexion.connect();
  await conexion.execute('DELETE FROM visitas WHERE id = :id', {
    'id': visitaId,
  });
  await conexion.execute('DELETE FROM auditoria WHERE id = :id', {
    'id': auditoriaId,
  });
  await conexion.execute('DELETE FROM viviendas WHERE id = :id', {
    'id': viviendaId,
  });
  await conexion.close();
}

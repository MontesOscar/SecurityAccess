import 'package:flutter/material.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/data/correo/envio_codigo_emailjs.dart';
import 'package:security_access/data/red/cliente_api.dart';
import 'package:security_access/data/repositories/http_recuperacion_contrasena.dart';
import 'package:security_access/data/repositories/http_datos_repository.dart';
import 'package:security_access/data/repositories/in_memory_auditoria_repository.dart';
import 'package:security_access/data/repositories/http_auth_repository.dart';
import 'package:security_access/data/repositories/in_memory_auth_repository.dart';
import 'package:security_access/domain/repositories/auditoria_repository.dart';
import 'package:security_access/domain/repositories/auth_repository.dart';
import 'package:security_access/domain/repositories/invitacion_repository.dart';
import 'package:security_access/data/repositories/in_memory_invitacion_repository.dart';
import 'package:security_access/data/repositories/in_memory_vivienda_repository.dart';
import 'package:security_access/domain/repositories/vivienda_repository.dart';
import 'package:security_access/data/seed/cuentas_semilla.dart';
import 'package:security_access/domain/services/envio_codigo_recuperacion.dart';
import 'package:security_access/domain/entities/invitacion.dart';
import 'package:security_access/domain/entities/notificacion.dart';
import 'package:security_access/domain/entities/registro_auditoria.dart';
import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/domain/entities/vivienda.dart';
import 'package:security_access/domain/usecases/asignacion_vivienda.dart';
import 'package:security_access/domain/usecases/buscar_invitacion.dart';
import 'package:security_access/domain/usecases/cancelar_invitacion.dart';
import 'package:security_access/domain/usecases/consultar_historial_visitas.dart';
import 'package:security_access/domain/usecases/consultar_historial_vivienda.dart';
import 'package:security_access/domain/usecases/consultar_invitaciones.dart';
import 'package:security_access/domain/usecases/crear_invitacion.dart';
import 'package:security_access/domain/usecases/cambiar_estado_usuario.dart';
import 'package:security_access/domain/usecases/cambiar_estado_vivienda.dart';
import 'package:security_access/domain/usecases/cerrar_sesion.dart';
import 'package:security_access/domain/usecases/consultar_usuarios.dart';
import 'package:security_access/domain/usecases/consultar_viviendas.dart';
import 'package:security_access/domain/usecases/crear_usuario.dart';
import 'package:security_access/domain/usecases/crear_vivienda.dart';
import 'package:security_access/domain/usecases/editar_usuario.dart';
import 'package:security_access/domain/usecases/editar_vivienda.dart';
import 'package:security_access/domain/usecases/exportar_reporte_csv.dart';
import 'package:security_access/domain/usecases/iniciar_sesion.dart';
import 'package:security_access/domain/usecases/leer_qr.dart';
import 'package:security_access/domain/usecases/listar_viviendas_disponibles.dart';
import 'package:security_access/domain/usecases/rechazar_acceso.dart';
import 'package:security_access/domain/usecases/cambiar_contrasena.dart';
import 'package:security_access/domain/usecases/consultar_visitas_dentro.dart';
import 'package:security_access/domain/usecases/consultar_auditoria.dart';
import 'package:security_access/domain/usecases/consultar_notificaciones.dart';
import 'package:security_access/domain/usecases/consultar_reporte_accesos.dart';
import 'package:security_access/domain/usecases/notificar_evento_visita.dart';
import 'package:security_access/domain/usecases/recuperar_contrasena.dart';
import 'package:security_access/domain/usecases/registrar_auditoria.dart';
import 'package:security_access/domain/usecases/registrar_entrada.dart';
import 'package:security_access/domain/usecases/registrar_salida.dart';
import 'package:security_access/presentation/security_access_app.dart';
import 'package:security_access/presentation/session/session_controller.dart';

SecurityAccessApp crearAplicacion({
  List<Vivienda> viviendasIniciales = const [],
  List<Invitacion> invitacionesIniciales = const [],
  List<Visita> visitasIniciales = const [],
  List<Notificacion> notificacionesIniciales = const [],
  List<RegistroAuditoria> auditoriaInicial = const [],
  EnvioCodigoRecuperacion? envioRecuperacion,
  Duration inactividad = const Duration(minutes: 15),
  String? apiBaseUrl,
}) {
  final url = apiBaseUrl;
  final ClienteApi? api = url == null || url.isEmpty
      ? null
      : ClienteApi(base: Uri.parse(url));
  final AuthRepository repositorio = api == null
      ? InMemoryAuthRepository(CuentasSemilla.registros)
      : HttpAuthRepository(base: api.base, api: api);
  final ViviendaRepository viviendas = api == null
      ? InMemoryViviendaRepository(viviendasIniciales)
      : HttpViviendaRepository(api);
  final InvitacionRepository invitaciones = api == null
      ? InMemoryInvitacionRepository(
          invitaciones: invitacionesIniciales,
          visitas: visitasIniciales,
          notificaciones: notificacionesIniciales,
        )
      : HttpInvitacionRepository(api);
  final consultarViviendas = ConsultarViviendas(viviendas);
  final asignacion = AsignacionVivienda(viviendas);
  final listarViviendasDisponibles = ListarViviendasDisponibles(
    consultarViviendas,
  );
  final leerQr = LeerQr(invitaciones, viviendas);
  final notificar = NotificarEventoVisita(invitaciones, viviendas);
  final AuditoriaRepository auditoriaRepositorio = api == null
      ? InMemoryAuditoriaRepository(registros: auditoriaInicial)
      : HttpAuditoriaRepository(api);
  final auditoria = RegistrarAuditoria(auditoriaRepositorio);
  final consultarReporte = ConsultarReporteAccesos(invitaciones, repositorio);
  return SecurityAccessApp(
    dependencias: Dependencias(
      iniciarSesion: IniciarSesion(repositorio, auditoria: auditoria),
      cerrarSesion: CerrarSesion(repositorio),
      session: SessionController(),
      navigatorKey: GlobalKey<NavigatorState>(),
      crearVivienda: CrearVivienda(viviendas, auditoria: auditoria),
      consultarViviendas: consultarViviendas,
      editarVivienda: EditarVivienda(
        viviendas,
        usuarios: repositorio,
        auditoria: auditoria,
      ),
      cambiarEstadoVivienda: CambiarEstadoVivienda(
        viviendas,
        auditoria: auditoria,
      ),
      crearUsuario: CrearUsuario(repositorio, asignacion, auditoria: auditoria),
      consultarUsuarios: ConsultarUsuarios(repositorio),
      editarUsuario: EditarUsuario(
        repositorio,
        asignacion,
        auditoria: auditoria,
      ),
      cambiarEstadoUsuario: CambiarEstadoUsuario(
        repositorio,
        asignacion,
        auditoria: auditoria,
      ),
      listarViviendasDisponibles: listarViviendasDisponibles,
      crearInvitacion: CrearInvitacion(
        invitaciones,
        viviendas,
        auditoria: auditoria,
      ),
      consultarInvitaciones: ConsultarInvitaciones(invitaciones),
      buscarInvitacion: BuscarInvitacion(invitaciones),
      cancelarInvitacion: CancelarInvitacion(
        invitaciones,
        auditoria: auditoria,
      ),
      consultarHistorialVisitas: ConsultarHistorialVisitas(invitaciones),
      consultarHistorialVivienda: ConsultarHistorialVivienda(invitaciones),
      leerQr: leerQr,
      registrarEntrada: RegistrarEntrada(
        invitaciones,
        leerQr,
        notificar: notificar,
        auditoria: auditoria,
      ),
      rechazarAcceso: RechazarAcceso(
        invitaciones,
        notificar: notificar,
        auditoria: auditoria,
      ),
      registrarSalida: RegistrarSalida(
        invitaciones,
        notificar: notificar,
        auditoria: auditoria,
      ),
      consultarVisitasDentro: ConsultarVisitasDentro(invitaciones),
      cambiarContrasena: CambiarContrasena(repositorio),
      recuperarContrasena: api == null
          ? RecuperarContrasena(
              repositorio,
              envio: envioRecuperacion ?? const EnvioCodigoEmailJs(),
            )
          : HttpRecuperarContrasena(repositorio, api),
      consultarNotificaciones: ConsultarNotificaciones(invitaciones),
      consultarReporteAccesos: consultarReporte,
      exportarReporteCsv: ExportarReporteCsv(consultarReporte, auditoria),
      consultarAuditoria: ConsultarAuditoria(auditoriaRepositorio),
      inactividad: inactividad,
    ),
  );
}

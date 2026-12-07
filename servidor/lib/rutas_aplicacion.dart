import 'package:servidor/almacen_datos.dart';
import 'package:servidor/almacen_usuarios.dart';
import 'package:servidor/rutas_datos.dart';
import 'package:servidor/rutas_usuarios.dart';
import 'package:servidor/seguridad.dart';
import 'package:shelf/shelf.dart';

Handler rutasAplicacion({
  required AlmacenUsuarios usuarios,
  required AlmacenViviendas viviendas,
  required AlmacenAccesos accesos,
  required AlmacenAuditoria auditoria,
  Sesiones? sesiones,
  EnvioCorreo? envio,
  LimiteIntentos? limite,
  bool mostrarCodigoSiFallaCorreo = false,
}) {
  return protegerApi(
    _rutas(
      usuarios: usuarios,
      viviendas: viviendas,
      accesos: accesos,
      auditoria: auditoria,
    ),
    usuarios: usuarios,
    sesiones: sesiones ?? Sesiones(),
    envio: envio,
    limite: limite,
    mostrarCodigoSiFallaCorreo: mostrarCodigoSiFallaCorreo,
  );
}

Handler _rutas({
  required AlmacenUsuarios usuarios,
  required AlmacenViviendas viviendas,
  required AlmacenAccesos accesos,
  required AlmacenAuditoria auditoria,
}) {
  final usuariosHandler = rutasUsuarios(usuarios);
  final datosHandler = rutasDatos(
    viviendas: viviendas,
    accesos: accesos,
    auditoria: auditoria,
  );
  return (Request request) {
    final ruta = request.url.path;
    if (ruta.contains('viviendas') ||
        ruta.contains('invitaciones') ||
        ruta.contains('visitas') ||
        ruta.contains('rechazos') ||
        ruta.contains('notificaciones') ||
        ruta.contains('auditoria')) {
      return datosHandler(request);
    }
    return usuariosHandler(request);
  };
}

import 'dart:io';

import 'package:servidor/almacen_datos_mysql.dart';
import 'package:servidor/almacen_usuarios_mysql.dart';
import 'package:servidor/configuracion.dart';
import 'package:servidor/rutas_aplicacion.dart';
import 'package:servidor/seguridad.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final configuracion = Configuracion.leer();
  final usuarios = AlmacenUsuariosMysql(configuracion);
  final viviendas = AlmacenViviendasMysql(configuracion);
  final accesos = AlmacenAccesosMysql(configuracion);
  final auditoria = AlmacenAuditoriaMysql(configuracion);
  try {
    await usuarios.preparar();
    await viviendas.preparar();
    await accesos.preparar();
    await auditoria.preparar();
  } on Object catch (error) {
    final texto = error.toString().replaceAll(configuracion.contrasena, '***');
    stderr.writeln(
      'No se pudo abrir MySQL. Revisa usuario y contraseña en config.json.',
    );
    stderr.writeln(texto);
    exitCode = 1;
    return;
  }

  final servidor = await shelf_io.serve(
    rutasAplicacion(
      usuarios: usuarios,
      viviendas: viviendas,
      accesos: accesos,
      auditoria: auditoria,
      envio: EnvioEmailJs(
        servicio: configuracion.emailjsServicio,
        plantilla: configuracion.emailjsPlantilla,
        clavePublica: configuracion.emailjsClavePublica,
        clavePrivada: configuracion.emailjsClavePrivada,
      ),
      mostrarCodigoSiFallaCorreo: configuracion.mostrarCodigoSiFallaCorreo,
    ),
    InternetAddress.anyIPv4,
    configuracion.puertoApi,
  );
  stdout.writeln('API en http://${servidor.address.host}:${servidor.port}');
}

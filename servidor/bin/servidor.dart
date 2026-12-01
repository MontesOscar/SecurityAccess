import 'dart:io';

import 'package:servidor/almacen_usuarios_mysql.dart';
import 'package:servidor/configuracion.dart';
import 'package:servidor/rutas_usuarios.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final configuracion = Configuracion.leer();
  final almacen = AlmacenUsuariosMysql(configuracion);
  try {
    await almacen.preparar();
  } on Object catch (error) {
    final texto = error.toString().replaceAll(
      configuracion.contrasena,
      '***',
    );
    stderr.writeln(
      'No se pudo abrir MySQL. Revisa usuario y contraseña en config.json.',
    );
    stderr.writeln(texto);
    exitCode = 1;
    return;
  }

  final servidor = await shelf_io.serve(
    rutasUsuarios(almacen),
    InternetAddress.anyIPv4,
    configuracion.puertoApi,
  );
  stdout.writeln(
    'API de usuarios en http://${servidor.address.host}:${servidor.port}',
  );
}

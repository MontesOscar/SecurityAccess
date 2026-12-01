import 'dart:convert';
import 'dart:io';

class Configuracion {
  const Configuracion({
    required this.host,
    required this.puertoMysql,
    required this.usuario,
    required this.contrasena,
    required this.base,
    required this.puertoApi,
  });

  final String host;
  final int puertoMysql;
  final String usuario;
  final String contrasena;
  final String base;
  final int puertoApi;

  static Configuracion leer() {
    final archivo = File('config.json');
    if (!archivo.existsSync()) {
      throw StateError(
        'Falta config.json. Copia config.example.json a config.json y escribe la contraseña de MySQL.',
      );
    }
    final decodificado = jsonDecode(archivo.readAsStringSync());
    if (decodificado is! Map) {
      throw StateError('config.json no tiene el formato esperado.');
    }
    final contrasena = decodificado['contrasena'];
    if (contrasena is! String ||
        contrasena.isEmpty ||
        contrasena == 'escribe-la-contrasena-de-mysql') {
      throw StateError(
        'Escribe la contraseña de MySQL en config.json. Ese archivo no se sube a git.',
      );
    }
    final base = decodificado['base'];
    if (base is! String || !RegExp(r'^[a-z_]+$').hasMatch(base)) {
      throw StateError(
        'La base en config.json solo puede usar letras minusculas y _.',
      );
    }
    return Configuracion(
      host: decodificado['host'] as String? ?? '127.0.0.1',
      puertoMysql: decodificado['puertoMysql'] as int? ?? 3306,
      usuario: decodificado['usuario'] as String? ?? 'root',
      contrasena: contrasena,
      base: base,
      puertoApi: decodificado['puertoApi'] as int? ?? 8080,
    );
  }
}

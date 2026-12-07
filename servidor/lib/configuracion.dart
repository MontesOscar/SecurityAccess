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
    this.emailjsServicio = 'service_rl8fkxd',
    this.emailjsPlantilla = 'template_fv0dqo5',
    this.emailjsClavePublica = 'lG7PUn57LxZI9Q9c_',
    this.emailjsClavePrivada,
    this.mostrarCodigoSiFallaCorreo = false,
  });

  final String host;
  final int puertoMysql;
  final String usuario;
  final String contrasena;
  final String base;
  final int puertoApi;

  // EmailJS se llama desde la API. La clave privada (Account › API keys) es
  // opcional y no se sube a git; con ella EmailJS acepta llamadas de servidor.
  final String emailjsServicio;
  final String emailjsPlantilla;
  final String emailjsClavePublica;
  final String? emailjsClavePrivada;

  // Solo para pruebas: si el correo no sale, escribe el código en la consola.
  final bool mostrarCodigoSiFallaCorreo;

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
      emailjsServicio:
          decodificado['emailjsServicio'] as String? ?? 'service_rl8fkxd',
      emailjsPlantilla:
          decodificado['emailjsPlantilla'] as String? ?? 'template_fv0dqo5',
      emailjsClavePublica:
          decodificado['emailjsClavePublica'] as String? ?? 'lG7PUn57LxZI9Q9c_',
      emailjsClavePrivada: decodificado['emailjsClavePrivada'] as String?,
      mostrarCodigoSiFallaCorreo:
          decodificado['mostrarCodigoSiFallaCorreo'] as bool? ?? false,
    );
  }
}

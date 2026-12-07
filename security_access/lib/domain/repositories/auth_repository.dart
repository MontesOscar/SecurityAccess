import 'package:security_access/domain/entities/usuario.dart';

/// Resultado de comprobar correo y contraseña.
/// [usuario] es null si el correo no existe (o si el servidor no lo revela).
class Autenticacion {
  const Autenticacion({required this.usuario, required this.coincide});

  final Usuario? usuario;
  final bool coincide;
}

abstract class AuthRepository {
  /// Comprueba las credenciales y, si coinciden, deja lista la sesión remota.
  Future<Autenticacion> autenticar({
    required String correo,
    required String contrasena,
  });

  Future<List<Usuario>> listar();

  Future<Usuario?> buscarPorId(String id);

  Future<Usuario?> buscarPorCorreo(String correo);

  Future<bool> contrasenaCoincide({
    required String correo,
    required String contrasena,
  });

  Future<String> reservarId();

  Future<void> registrar(Usuario usuario, {required String contrasena});

  Future<void> actualizar(Usuario usuario);

  Future<void> abrirSesion(Usuario usuario);

  Future<void> cerrarSesion();

  Future<void> cambiarContrasena({
    required String correo,
    required String contrasena,
  });
}

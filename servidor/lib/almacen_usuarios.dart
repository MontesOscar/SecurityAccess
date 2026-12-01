class CorreoDuplicado implements Exception {
  const CorreoDuplicado();
}

class UsuarioRegistro {
  const UsuarioRegistro({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.telefono,
    required this.rol,
    required this.estado,
    this.viviendaId,
    this.viviendaNumero,
  });

  final String id;
  final String nombre;
  final String correo;
  final String telefono;
  final String rol;
  final String estado;
  final String? viviendaId;
  final String? viviendaNumero;

  Map<String, Object?> aJson() {
    return {
      'id': id,
      'nombre': nombre,
      'correo': correo,
      'telefono': telefono,
      'rol': rol,
      'estado': estado,
      'viviendaId': viviendaId,
      'viviendaNumero': viviendaNumero,
    };
  }
}

abstract class AlmacenUsuarios {
  Future<void> preparar();

  Future<List<UsuarioRegistro>> listar();

  Future<UsuarioRegistro?> buscarPorId(String id);

  Future<UsuarioRegistro?> buscarPorCorreo(String correo);

  Future<bool> contrasenaCoincide({
    required String correo,
    required String contrasena,
  });

  Future<String> reservarId();

  Future<void> registrar(UsuarioRegistro usuario, {required String contrasena});

  Future<void> actualizar(UsuarioRegistro usuario);

  Future<void> cambiarContrasena({
    required String correo,
    required String contrasena,
  });

  Future<void> guardarCodigoRecuperacion({
    required String codigo,
    required String correo,
    required String vence,
  });

  Future<CodigoRecuperacionRegistro?> buscarCodigoRecuperacion(String codigo);

  Future<void> consumirCodigoRecuperacion(String codigo);
}

class CodigoRecuperacionRegistro {
  const CodigoRecuperacionRegistro({required this.correo, required this.vence});

  final String correo;
  final String vence;
}

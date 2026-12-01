import 'package:security_access/domain/entities/estado_cuenta.dart';
import 'package:security_access/domain/entities/rol_usuario.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/falla_red.dart';

Usuario usuarioDesdeJson(Map<String, dynamic> json) {
  try {
    return Usuario(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
      telefono: json['telefono'] as String? ?? '',
      rol: RolUsuario.values.byName(json['rol'] as String),
      estado: EstadoCuenta.values.byName(json['estado'] as String),
      viviendaId: json['viviendaId'] as String?,
      viviendaNumero: json['viviendaNumero'] as String?,
    );
  } on Object {
    throw const RespuestaInvalida();
  }
}

Map<String, Object?> usuarioAJson(Usuario usuario, {String? contrasena}) {
  return {
    'id': usuario.id,
    'nombre': usuario.nombre,
    'correo': usuario.correo,
    'telefono': usuario.telefono,
    'rol': usuario.rol.name,
    'estado': usuario.estado.name,
    'viviendaId': usuario.viviendaId,
    'viviendaNumero': usuario.viviendaNumero,
    if (contrasena != null) 'contrasena': contrasena,
  };
}

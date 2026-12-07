import 'package:security_access/domain/entities/acceso_rechazado.dart';
import 'package:security_access/domain/entities/estado_invitacion.dart';
import 'package:security_access/domain/entities/estado_visita.dart';
import 'package:security_access/domain/entities/estado_vivienda.dart';
import 'package:security_access/domain/entities/invitacion.dart';
import 'package:security_access/domain/entities/motivo_rechazo.dart';
import 'package:security_access/domain/entities/notificacion.dart';
import 'package:security_access/domain/entities/registro_auditoria.dart';
import 'package:security_access/domain/entities/tipo_notificacion.dart';
import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/domain/entities/vivienda.dart';
import 'package:security_access/domain/falla_red.dart';

Map<String, Object?> viviendaAJson(Vivienda vivienda) {
  return {
    'id': vivienda.id,
    'numero': vivienda.numero,
    'direccion': vivienda.direccion,
    'estado': vivienda.estado.name,
    'residenteId': vivienda.residenteId,
    'residenteNombre': vivienda.residenteNombre,
  };
}

Vivienda viviendaDesdeJson(Map<String, dynamic> json) {
  return Vivienda(
    id: _texto(json, 'id'),
    numero: _texto(json, 'numero'),
    direccion: _texto(json, 'direccion'),
    estado: _enum(EstadoVivienda.values, json['estado']),
    residenteId: _opcional(json, 'residenteId'),
    residenteNombre: _opcional(json, 'residenteNombre'),
  );
}

Map<String, Object?> invitacionAJson(Invitacion invitacion) {
  return {
    'id': invitacion.id,
    'viviendaId': invitacion.viviendaId,
    'viviendaNumero': invitacion.viviendaNumero,
    'residenteId': invitacion.residenteId,
    'nombreVisitante': invitacion.nombreVisitante,
    'entrada': invitacion.entrada.toIso8601String(),
    'salida': invitacion.salida.toIso8601String(),
    'codigoQr': invitacion.codigoQr,
    'estado': invitacion.estado.name,
    'estadoVisita': invitacion.estadoVisita.name,
  };
}

Invitacion invitacionDesdeJson(Map<String, dynamic> json) {
  return Invitacion(
    id: _texto(json, 'id'),
    viviendaId: _texto(json, 'viviendaId'),
    viviendaNumero: _texto(json, 'viviendaNumero'),
    residenteId: _texto(json, 'residenteId'),
    nombreVisitante: _texto(json, 'nombreVisitante'),
    entrada: _fecha(json['entrada']),
    salida: _fecha(json['salida']),
    codigoQr: _texto(json, 'codigoQr'),
    estado: _enum(EstadoInvitacion.values, json['estado']),
    estadoVisita: _enum(EstadoVisita.values, json['estadoVisita']),
  );
}

Map<String, Object?> visitaAJson(Visita visita) {
  return {
    'id': visita.id,
    'viviendaId': visita.viviendaId,
    'residenteId': visita.residenteId,
    'nombreVisitante': visita.nombreVisitante,
    'viviendaNumero': visita.viviendaNumero,
    'fecha': visita.fecha.toIso8601String(),
    'entrada': visita.entrada?.toIso8601String(),
    'salida': visita.salida?.toIso8601String(),
    'estado': visita.estado.name,
    'guardiaId': visita.guardiaId,
    'tipoIdentificacion': visita.tipoIdentificacion,
    'numeroIdentificacion': visita.numeroIdentificacion,
    'invitacionId': visita.invitacionId,
    'guardiaSalidaId': visita.guardiaSalidaId,
    'motivoSalida': visita.motivoSalida,
  };
}

Visita visitaDesdeJson(Map<String, dynamic> json) {
  return Visita(
    id: _texto(json, 'id'),
    viviendaId: _texto(json, 'viviendaId'),
    residenteId: _texto(json, 'residenteId'),
    nombreVisitante: _texto(json, 'nombreVisitante'),
    viviendaNumero: _opcional(json, 'viviendaNumero') ?? '',
    fecha: _fecha(json['fecha']),
    entrada: _fechaOpcional(json['entrada']),
    salida: _fechaOpcional(json['salida']),
    estado: _enum(EstadoVisita.values, json['estado']),
    guardiaId: _opcional(json, 'guardiaId'),
    tipoIdentificacion: _opcional(json, 'tipoIdentificacion'),
    numeroIdentificacion: _opcional(json, 'numeroIdentificacion'),
    invitacionId: _opcional(json, 'invitacionId'),
    guardiaSalidaId: _opcional(json, 'guardiaSalidaId'),
    motivoSalida: _opcional(json, 'motivoSalida'),
  );
}

Map<String, Object?> rechazoAJson(AccesoRechazado rechazo) {
  return {
    'id': rechazo.id,
    'codigoQr': rechazo.codigoQr,
    'guardiaId': rechazo.guardiaId,
    'fecha': rechazo.fecha.toIso8601String(),
    'motivo': rechazo.motivo.name,
    'viviendaId': rechazo.viviendaId,
    'viviendaNumero': rechazo.viviendaNumero,
    'invitacionId': rechazo.invitacionId,
    'descripcion': rechazo.descripcion,
    'nombreVisitante': rechazo.nombreVisitante,
  };
}

AccesoRechazado rechazoDesdeJson(Map<String, dynamic> json) {
  return AccesoRechazado(
    id: _texto(json, 'id'),
    codigoQr: _texto(json, 'codigoQr'),
    guardiaId: _texto(json, 'guardiaId'),
    fecha: _fecha(json['fecha']),
    motivo: _enum(MotivoRechazo.values, json['motivo']),
    viviendaId: _opcional(json, 'viviendaId'),
    viviendaNumero: _opcional(json, 'viviendaNumero'),
    invitacionId: _opcional(json, 'invitacionId'),
    descripcion: _opcional(json, 'descripcion'),
    nombreVisitante: _opcional(json, 'nombreVisitante'),
  );
}

Map<String, Object?> notificacionAJson(Notificacion notificacion) {
  return {
    'id': notificacion.id,
    'residenteId': notificacion.residenteId,
    'viviendaId': notificacion.viviendaId,
    'nombreVisitante': notificacion.nombreVisitante,
    'fecha': notificacion.fecha.toIso8601String(),
    'tipo': notificacion.tipo.name,
    'motivo': notificacion.motivo,
  };
}

Notificacion notificacionDesdeJson(Map<String, dynamic> json) {
  return Notificacion(
    id: _texto(json, 'id'),
    residenteId: _texto(json, 'residenteId'),
    viviendaId: _texto(json, 'viviendaId'),
    nombreVisitante: _texto(json, 'nombreVisitante'),
    fecha: _fecha(json['fecha']),
    tipo: _enum(TipoNotificacion.values, json['tipo']),
    motivo: _opcional(json, 'motivo'),
  );
}

Map<String, Object?> auditoriaAJson(RegistroAuditoria registro) {
  return {
    'id': registro.id,
    'fecha': registro.fecha.toIso8601String(),
    'usuarioId': registro.usuarioId,
    'usuarioNombre': registro.usuarioNombre,
    'rol': registro.rol,
    'operacion': registro.operacion,
    'viviendaNumero': registro.viviendaNumero,
    'resultado': registro.resultado,
  };
}

RegistroAuditoria auditoriaDesdeJson(Map<String, dynamic> json) {
  return RegistroAuditoria(
    id: _texto(json, 'id'),
    fecha: _fecha(json['fecha']),
    usuarioId: _opcional(json, 'usuarioId') ?? '',
    // Un inicio de sesión fallido con un correo desconocido no tiene rol,
    // y si el correo venía vacío tampoco tiene nombre.
    usuarioNombre: _opcional(json, 'usuarioNombre') ?? '',
    rol: _opcional(json, 'rol') ?? '',
    operacion: _texto(json, 'operacion'),
    viviendaNumero: _opcional(json, 'viviendaNumero') ?? '',
    resultado: _texto(json, 'resultado'),
  );
}

String _texto(Map<String, dynamic> json, String campo) {
  final valor = json[campo];
  if (valor is! String || valor.isEmpty) {
    throw const RespuestaInvalida();
  }
  return valor;
}

String? _opcional(Map<String, dynamic> json, String campo) {
  final valor = json[campo];
  if (valor == null) {
    return null;
  }
  if (valor is! String) {
    throw const RespuestaInvalida();
  }
  final limpio = valor.trim();
  if (limpio.isEmpty) {
    return null;
  }
  return limpio;
}

DateTime _fecha(Object? valor) {
  if (valor is! String) {
    throw const RespuestaInvalida();
  }
  final fecha = DateTime.tryParse(valor);
  if (fecha == null) {
    throw const RespuestaInvalida();
  }
  return fecha;
}

DateTime? _fechaOpcional(Object? valor) {
  if (valor == null || (valor is String && valor.isEmpty)) {
    return null;
  }
  return _fecha(valor);
}

T _enum<T extends Enum>(List<T> valores, Object? nombre) {
  if (nombre is! String) {
    throw const RespuestaInvalida();
  }
  for (final valor in valores) {
    if (valor.name == nombre) {
      return valor;
    }
  }
  throw const RespuestaInvalida();
}

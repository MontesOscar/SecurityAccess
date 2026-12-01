class NumeroViviendaDuplicado implements Exception {
  const NumeroViviendaDuplicado();
}

class CodigoQrDuplicado implements Exception {
  const CodigoQrDuplicado();
}

class ViviendaRegistro {
  const ViviendaRegistro({
    required this.id,
    required this.numero,
    required this.direccion,
    required this.estado,
    this.residenteId,
    this.residenteNombre,
  });

  final String id;
  final String numero;
  final String direccion;
  final String estado;
  final String? residenteId;
  final String? residenteNombre;

  Map<String, Object?> aJson() {
    return {
      'id': id,
      'numero': numero,
      'direccion': direccion,
      'estado': estado,
      'residenteId': residenteId,
      'residenteNombre': residenteNombre,
    };
  }
}

class InvitacionRegistro {
  const InvitacionRegistro({
    required this.id,
    required this.viviendaId,
    required this.viviendaNumero,
    required this.residenteId,
    required this.nombreVisitante,
    required this.entrada,
    required this.salida,
    required this.codigoQr,
    required this.estado,
    required this.estadoVisita,
  });

  final String id;
  final String viviendaId;
  final String viviendaNumero;
  final String residenteId;
  final String nombreVisitante;
  final String entrada;
  final String salida;
  final String codigoQr;
  final String estado;
  final String estadoVisita;

  Map<String, Object?> aJson() {
    return {
      'id': id,
      'viviendaId': viviendaId,
      'viviendaNumero': viviendaNumero,
      'residenteId': residenteId,
      'nombreVisitante': nombreVisitante,
      'entrada': entrada,
      'salida': salida,
      'codigoQr': codigoQr,
      'estado': estado,
      'estadoVisita': estadoVisita,
    };
  }
}

class VisitaRegistro {
  const VisitaRegistro({
    required this.id,
    required this.viviendaId,
    required this.residenteId,
    required this.nombreVisitante,
    required this.fecha,
    required this.estado,
    this.viviendaNumero = '',
    this.entrada,
    this.salida,
    this.guardiaId,
    this.tipoIdentificacion,
    this.numeroIdentificacion,
    this.invitacionId,
    this.guardiaSalidaId,
    this.motivoSalida,
  });

  final String id;
  final String viviendaId;
  final String residenteId;
  final String nombreVisitante;
  final String viviendaNumero;
  final String fecha;
  final String? entrada;
  final String? salida;
  final String estado;
  final String? guardiaId;
  final String? tipoIdentificacion;
  final String? numeroIdentificacion;
  final String? invitacionId;
  final String? guardiaSalidaId;
  final String? motivoSalida;

  Map<String, Object?> aJson() {
    return {
      'id': id,
      'viviendaId': viviendaId,
      'residenteId': residenteId,
      'nombreVisitante': nombreVisitante,
      'viviendaNumero': viviendaNumero,
      'fecha': fecha,
      'entrada': entrada,
      'salida': salida,
      'estado': estado,
      'guardiaId': guardiaId,
      'tipoIdentificacion': tipoIdentificacion,
      'numeroIdentificacion': numeroIdentificacion,
      'invitacionId': invitacionId,
      'guardiaSalidaId': guardiaSalidaId,
      'motivoSalida': motivoSalida,
    };
  }
}

class RechazoRegistro {
  const RechazoRegistro({
    required this.id,
    required this.codigoQr,
    required this.guardiaId,
    required this.fecha,
    required this.motivo,
    this.viviendaId,
    this.viviendaNumero,
    this.invitacionId,
    this.descripcion,
    this.nombreVisitante,
  });

  final String id;
  final String codigoQr;
  final String guardiaId;
  final String fecha;
  final String motivo;
  final String? viviendaId;
  final String? viviendaNumero;
  final String? invitacionId;
  final String? descripcion;
  final String? nombreVisitante;

  Map<String, Object?> aJson() {
    return {
      'id': id,
      'codigoQr': codigoQr,
      'guardiaId': guardiaId,
      'fecha': fecha,
      'motivo': motivo,
      'viviendaId': viviendaId,
      'viviendaNumero': viviendaNumero,
      'invitacionId': invitacionId,
      'descripcion': descripcion,
      'nombreVisitante': nombreVisitante,
    };
  }
}

class NotificacionRegistro {
  const NotificacionRegistro({
    required this.id,
    required this.residenteId,
    required this.viviendaId,
    required this.nombreVisitante,
    required this.fecha,
    required this.tipo,
    this.motivo,
  });

  final String id;
  final String residenteId;
  final String viviendaId;
  final String nombreVisitante;
  final String fecha;
  final String tipo;
  final String? motivo;

  Map<String, Object?> aJson() {
    return {
      'id': id,
      'residenteId': residenteId,
      'viviendaId': viviendaId,
      'nombreVisitante': nombreVisitante,
      'fecha': fecha,
      'tipo': tipo,
      'motivo': motivo,
    };
  }
}

class AuditoriaRegistro {
  const AuditoriaRegistro({
    required this.id,
    required this.fecha,
    required this.usuarioNombre,
    required this.rol,
    required this.operacion,
    required this.resultado,
    this.usuarioId = '',
    this.viviendaNumero = '',
  });

  final String id;
  final String fecha;
  final String usuarioId;
  final String usuarioNombre;
  final String rol;
  final String operacion;
  final String viviendaNumero;
  final String resultado;

  Map<String, Object?> aJson() {
    return {
      'id': id,
      'fecha': fecha,
      'usuarioId': usuarioId,
      'usuarioNombre': usuarioNombre,
      'rol': rol,
      'operacion': operacion,
      'viviendaNumero': viviendaNumero,
      'resultado': resultado,
    };
  }
}

abstract class AlmacenViviendas {
  Future<void> preparar();
  Future<List<ViviendaRegistro>> listar();
  Future<ViviendaRegistro?> buscarPorId(String id);
  Future<ViviendaRegistro?> buscarPorNumero(String numero);
  Future<String> reservarId();
  Future<void> guardar(ViviendaRegistro vivienda);
}

abstract class AlmacenAccesos {
  Future<void> preparar();
  Future<List<InvitacionRegistro>> listarInvitaciones();
  Future<InvitacionRegistro?> buscarInvitacionPorId(String id);
  Future<InvitacionRegistro?> buscarInvitacionPorCodigo(String codigo);
  Future<String> reservarIdInvitacion();
  Future<String> reservarCodigo();
  Future<void> guardarInvitacion(InvitacionRegistro invitacion);
  Future<List<VisitaRegistro>> listarVisitas();
  Future<void> guardarVisita(VisitaRegistro visita);
  Future<String> reservarIdVisita();
  Future<List<RechazoRegistro>> listarRechazos();
  Future<void> guardarRechazo(RechazoRegistro rechazo);
  Future<String> reservarIdRechazo();
  Future<List<NotificacionRegistro>> listarNotificaciones();
  Future<void> guardarNotificacion(NotificacionRegistro notificacion);
  Future<String> reservarIdNotificacion();
}

abstract class AlmacenAuditoria {
  Future<void> preparar();
  Future<List<AuditoriaRegistro>> listar();
  Future<void> agregar(AuditoriaRegistro registro);
  Future<String> reservarId();
}

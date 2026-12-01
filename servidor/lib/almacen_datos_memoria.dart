import 'package:servidor/almacen_datos.dart';

class AlmacenViviendasMemoria implements AlmacenViviendas {
  final List<ViviendaRegistro> _viviendas = [];
  var _secuencia = 0;

  @override
  Future<void> preparar() async {}

  @override
  Future<List<ViviendaRegistro>> listar() async => List.of(_viviendas);

  @override
  Future<ViviendaRegistro?> buscarPorId(String id) async {
    for (final vivienda in _viviendas) {
      if (vivienda.id == id) {
        return vivienda;
      }
    }
    return null;
  }

  @override
  Future<ViviendaRegistro?> buscarPorNumero(String numero) async {
    final normalizado = numero.trim().toLowerCase();
    for (final vivienda in _viviendas) {
      if (vivienda.numero.toLowerCase() == normalizado) {
        return vivienda;
      }
    }
    return null;
  }

  @override
  Future<String> reservarId() async {
    _secuencia += 1;
    return 'viv-$_secuencia';
  }

  @override
  Future<void> guardar(ViviendaRegistro vivienda) async {
    final indice = _viviendas.indexWhere((actual) => actual.id == vivienda.id);
    if (indice >= 0) {
      _viviendas[indice] = vivienda;
      return;
    }
    if (await buscarPorNumero(vivienda.numero) != null) {
      throw const NumeroViviendaDuplicado();
    }
    _viviendas.add(vivienda);
  }
}

class AlmacenAccesosMemoria implements AlmacenAccesos {
  final List<InvitacionRegistro> _invitaciones = [];
  final List<VisitaRegistro> _visitas = [];
  final List<RechazoRegistro> _rechazos = [];
  final List<NotificacionRegistro> _notificaciones = [];
  var _invitacionesN = 0;
  var _visitasN = 0;
  var _rechazosN = 0;
  var _notificacionesN = 0;

  @override
  Future<void> preparar() async {}

  @override
  Future<List<InvitacionRegistro>> listarInvitaciones() async =>
      List.of(_invitaciones);

  @override
  Future<InvitacionRegistro?> buscarInvitacionPorId(String id) async {
    for (final invitacion in _invitaciones) {
      if (invitacion.id == id) {
        return invitacion;
      }
    }
    return null;
  }

  @override
  Future<InvitacionRegistro?> buscarInvitacionPorCodigo(String codigo) async {
    for (final invitacion in _invitaciones) {
      if (invitacion.codigoQr == codigo) {
        return invitacion;
      }
    }
    return null;
  }

  @override
  Future<String> reservarIdInvitacion() async {
    _invitacionesN += 1;
    return 'inv-$_invitacionesN';
  }

  @override
  Future<String> reservarCodigo() async {
    return 'SA-${_invitacionesN.toString().padLeft(6, '0')}';
  }

  @override
  Future<void> guardarInvitacion(InvitacionRegistro invitacion) async {
    final indice = _invitaciones.indexWhere(
      (actual) => actual.id == invitacion.id,
    );
    if (indice >= 0) {
      _invitaciones[indice] = invitacion;
      return;
    }
    if (await buscarInvitacionPorCodigo(invitacion.codigoQr) != null) {
      throw const CodigoQrDuplicado();
    }
    _invitaciones.add(invitacion);
  }

  @override
  Future<List<VisitaRegistro>> listarVisitas() async => List.of(_visitas);

  @override
  Future<void> guardarVisita(VisitaRegistro visita) async {
    final indice = _visitas.indexWhere((actual) => actual.id == visita.id);
    if (indice >= 0) {
      _visitas[indice] = visita;
      return;
    }
    _visitas.add(visita);
  }

  @override
  Future<String> reservarIdVisita() async {
    _visitasN += 1;
    return 'vis-$_visitasN';
  }

  @override
  Future<List<RechazoRegistro>> listarRechazos() async => List.of(_rechazos);

  @override
  Future<void> guardarRechazo(RechazoRegistro rechazo) async {
    _rechazos.add(rechazo);
  }

  @override
  Future<String> reservarIdRechazo() async {
    _rechazosN += 1;
    return 'rec-$_rechazosN';
  }

  @override
  Future<List<NotificacionRegistro>> listarNotificaciones() async =>
      List.of(_notificaciones);

  @override
  Future<void> guardarNotificacion(NotificacionRegistro notificacion) async {
    _notificaciones.add(notificacion);
  }

  @override
  Future<String> reservarIdNotificacion() async {
    _notificacionesN += 1;
    return 'not-$_notificacionesN';
  }
}

class AlmacenAuditoriaMemoria implements AlmacenAuditoria {
  final List<AuditoriaRegistro> _registros = [];
  var _secuencia = 0;

  @override
  Future<void> preparar() async {}

  @override
  Future<List<AuditoriaRegistro>> listar() async => List.of(_registros);

  @override
  Future<void> agregar(AuditoriaRegistro registro) async {
    _registros.add(registro);
  }

  @override
  Future<String> reservarId() async {
    _secuencia += 1;
    return 'aud-$_secuencia';
  }
}

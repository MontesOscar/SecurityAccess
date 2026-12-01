import 'package:security_access/data/red/cliente_api.dart';
import 'package:security_access/data/red/datos_json.dart';
import 'package:security_access/domain/entities/acceso_rechazado.dart';
import 'package:security_access/domain/entities/invitacion.dart';
import 'package:security_access/domain/entities/notificacion.dart';
import 'package:security_access/domain/entities/registro_auditoria.dart';
import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/domain/entities/vivienda.dart';
import 'package:security_access/domain/falla_red.dart';
import 'package:security_access/domain/repositories/auditoria_repository.dart';
import 'package:security_access/domain/repositories/invitacion_repository.dart';
import 'package:security_access/domain/repositories/vivienda_repository.dart';

class HttpViviendaRepository implements ViviendaRepository {
  HttpViviendaRepository(this._api);

  final ClienteApi _api;

  @override
  Future<List<Vivienda>> listar() async {
    final respuesta = await _api.enviar(metodo: 'GET', ruta: 'viviendas');
    return [
      for (final item in _lista(respuesta)) viviendaDesdeJson(_mapa(item)),
    ];
  }

  @override
  Future<Vivienda?> buscarPorId(String id) async {
    final respuesta = await _api.enviar(
      metodo: 'GET',
      ruta: 'viviendas/${Uri.encodeComponent(id)}',
    );
    if (respuesta.codigo == 404) {
      return null;
    }
    _exigir(respuesta, 200);
    return viviendaDesdeJson(_mapa(respuesta.cuerpo));
  }

  @override
  Future<Vivienda?> buscarPorNumero(String numero) async {
    final respuesta = await _api.enviar(
      metodo: 'GET',
      ruta: 'viviendas?numero=${Uri.encodeQueryComponent(numero)}',
    );
    if (respuesta.codigo == 404) {
      return null;
    }
    _exigir(respuesta, 200);
    return viviendaDesdeJson(_mapa(respuesta.cuerpo));
  }

  @override
  Future<String> reservarId() => _id(_api, 'viviendas/reservar');

  @override
  Future<void> guardar(Vivienda vivienda) async {
    final respuesta = await _api.enviar(
      metodo: 'PUT',
      ruta: 'viviendas',
      cuerpo: viviendaAJson(vivienda),
    );
    if (respuesta.codigo == 409) {
      throw StateError('La vivienda ya está registrada');
    }
    _exigir(respuesta, 200);
  }
}

class HttpInvitacionRepository implements InvitacionRepository {
  HttpInvitacionRepository(this._api);

  final ClienteApi _api;

  @override
  Future<List<Invitacion>> listar() async {
    final respuesta = await _api.enviar(metodo: 'GET', ruta: 'invitaciones');
    return [
      for (final item in _lista(respuesta)) invitacionDesdeJson(_mapa(item)),
    ];
  }

  @override
  Future<Invitacion?> buscarPorId(String id) async {
    final respuesta = await _api.enviar(
      metodo: 'GET',
      ruta: 'invitaciones/${Uri.encodeComponent(id)}',
    );
    if (respuesta.codigo == 404) {
      return null;
    }
    _exigir(respuesta, 200);
    return invitacionDesdeJson(_mapa(respuesta.cuerpo));
  }

  @override
  Future<Invitacion?> buscarPorCodigo(String codigo) async {
    final respuesta = await _api.enviar(
      metodo: 'GET',
      ruta: 'invitaciones?codigo=${Uri.encodeQueryComponent(codigo)}',
    );
    if (respuesta.codigo == 404) {
      return null;
    }
    _exigir(respuesta, 200);
    return invitacionDesdeJson(_mapa(respuesta.cuerpo));
  }

  @override
  Future<String> reservarId() => _id(_api, 'invitaciones/reservar');

  @override
  Future<String> reservarCodigo() async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'invitaciones/codigo',
      cuerpo: {},
    );
    _exigir(respuesta, 200);
    final codigo = _mapa(respuesta.cuerpo)['codigo'];
    if (codigo is! String || codigo.isEmpty) {
      throw const RespuestaInvalida();
    }
    return codigo;
  }

  @override
  Future<void> guardar(Invitacion invitacion) async {
    final respuesta = await _api.enviar(
      metodo: 'PUT',
      ruta: 'invitaciones',
      cuerpo: invitacionAJson(invitacion),
    );
    if (respuesta.codigo == 409) {
      throw StateError('El código QR ya existe.');
    }
    _exigir(respuesta, 200);
  }

  @override
  Future<List<Visita>> listarVisitas() async {
    final respuesta = await _api.enviar(metodo: 'GET', ruta: 'visitas');
    return [for (final item in _lista(respuesta)) visitaDesdeJson(_mapa(item))];
  }

  @override
  Future<void> guardarVisita(Visita visita) async {
    final respuesta = await _api.enviar(
      metodo: 'PUT',
      ruta: 'visitas',
      cuerpo: visitaAJson(visita),
    );
    _exigir(respuesta, 200);
  }

  @override
  Future<String> reservarIdVisita() => _id(_api, 'visitas/reservar');

  @override
  Future<List<AccesoRechazado>> listarRechazos() async {
    final respuesta = await _api.enviar(metodo: 'GET', ruta: 'rechazos');
    return [
      for (final item in _lista(respuesta)) rechazoDesdeJson(_mapa(item)),
    ];
  }

  @override
  Future<void> guardarRechazo(AccesoRechazado rechazo) async {
    final respuesta = await _api.enviar(
      metodo: 'PUT',
      ruta: 'rechazos',
      cuerpo: rechazoAJson(rechazo),
    );
    _exigir(respuesta, 200);
  }

  @override
  Future<String> reservarIdRechazo() => _id(_api, 'rechazos/reservar');

  @override
  Future<List<Notificacion>> listarNotificaciones() async {
    final respuesta = await _api.enviar(metodo: 'GET', ruta: 'notificaciones');
    return [
      for (final item in _lista(respuesta)) notificacionDesdeJson(_mapa(item)),
    ];
  }

  @override
  Future<void> guardarNotificacion(Notificacion notificacion) async {
    final respuesta = await _api.enviar(
      metodo: 'PUT',
      ruta: 'notificaciones',
      cuerpo: notificacionAJson(notificacion),
    );
    _exigir(respuesta, 200);
  }

  @override
  Future<String> reservarIdNotificacion() =>
      _id(_api, 'notificaciones/reservar');
}

class HttpAuditoriaRepository implements AuditoriaRepository {
  HttpAuditoriaRepository(this._api);

  final ClienteApi _api;

  @override
  Future<List<RegistroAuditoria>> listar() async {
    final respuesta = await _api.enviar(metodo: 'GET', ruta: 'auditoria');
    return [
      for (final item in _lista(respuesta)) auditoriaDesdeJson(_mapa(item)),
    ];
  }

  @override
  Future<void> agregar(RegistroAuditoria registro) async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'auditoria',
      cuerpo: auditoriaAJson(registro),
    );
    _exigir(respuesta, 201);
  }

  @override
  Future<String> reservarId() => _id(_api, 'auditoria/reservar');
}

Future<String> _id(ClienteApi api, String ruta) async {
  final respuesta = await api.enviar(metodo: 'POST', ruta: ruta, cuerpo: {});
  _exigir(respuesta, 200);
  final id = _mapa(respuesta.cuerpo)['id'];
  if (id is! String || id.isEmpty) {
    throw const RespuestaInvalida();
  }
  return id;
}

List<Object?> _lista(RespuestaHttp respuesta) {
  _exigir(respuesta, 200);
  final lista = respuesta.cuerpo;
  if (lista is! List) {
    throw const RespuestaInvalida();
  }
  return lista;
}

void _exigir(RespuestaHttp respuesta, int esperado) {
  if (respuesta.codigo == esperado) {
    return;
  }
  throw PeticionRechazada(respuesta.codigo);
}

Map<String, dynamic> _mapa(Object? cuerpo) {
  if (cuerpo is! Map) {
    throw const RespuestaInvalida();
  }
  return cuerpo.map((clave, valor) => MapEntry(clave.toString(), valor));
}

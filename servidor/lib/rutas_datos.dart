import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:servidor/almacen_datos.dart';

Handler rutasDatos({
  required AlmacenViviendas viviendas,
  required AlmacenAccesos accesos,
  required AlmacenAuditoria auditoria,
}) {
  final router = Router()
    ..get('/viviendas', (Request request) async {
      final numero = request.url.queryParameters['numero'];
      if (numero != null) {
        final vivienda = await viviendas.buscarPorNumero(numero);
        if (vivienda == null) {
          return _json(404, {'mensaje': 'No encontramos lo que buscabas.'});
        }
        return _json(200, vivienda.aJson());
      }
      final lista = await viviendas.listar();
      return _lista([for (final vivienda in lista) vivienda.aJson()]);
    })
    ..post('/viviendas/reservar', (Request request) async {
      return _json(200, {'id': await viviendas.reservarId()});
    })
    ..put('/viviendas', (Request request) async {
      final cuerpo = await _leer(request);
      try {
        await viviendas.guardar(_vivienda(cuerpo));
      } on NumeroViviendaDuplicado {
        return _json(409, {'mensaje': 'La vivienda ya está registrada'});
      }
      return _json(200, {'guardada': true});
    })
    ..get('/viviendas/<id>', (Request request, String id) async {
      final vivienda = await viviendas.buscarPorId(id);
      if (vivienda == null) {
        return _json(404, {'mensaje': 'No encontramos lo que buscabas.'});
      }
      return _json(200, vivienda.aJson());
    })
    ..get('/invitaciones', (Request request) async {
      final codigo = request.url.queryParameters['codigo'];
      if (codigo != null) {
        final invitacion = await accesos.buscarInvitacionPorCodigo(codigo);
        if (invitacion == null) {
          return _json(404, {'mensaje': 'No encontramos lo que buscabas.'});
        }
        return _json(200, invitacion.aJson());
      }
      final lista = await accesos.listarInvitaciones();
      return _lista([for (final invitacion in lista) invitacion.aJson()]);
    })
    ..get('/invitaciones/<id>', (Request request, String id) async {
      final invitacion = await accesos.buscarInvitacionPorId(id);
      if (invitacion == null) {
        return _json(404, {'mensaje': 'No encontramos lo que buscabas.'});
      }
      return _json(200, invitacion.aJson());
    })
    ..post('/invitaciones/reservar', (Request request) async {
      return _json(200, {'id': await accesos.reservarIdInvitacion()});
    })
    ..post('/invitaciones/codigo', (Request request) async {
      return _json(200, {'codigo': await accesos.reservarCodigo()});
    })
    ..put('/invitaciones', (Request request) async {
      try {
        await accesos.guardarInvitacion(_invitacion(await _leer(request)));
      } on CodigoQrDuplicado {
        return _json(409, {'mensaje': 'El código QR ya existe.'});
      }
      return _json(200, {'guardada': true});
    })
    ..get('/visitas', (Request request) async {
      final lista = await accesos.listarVisitas();
      return _lista([for (final visita in lista) visita.aJson()]);
    })
    ..post('/visitas/reservar', (Request request) async {
      return _json(200, {'id': await accesos.reservarIdVisita()});
    })
    ..put('/visitas', (Request request) async {
      await accesos.guardarVisita(_visita(await _leer(request)));
      return _json(200, {'guardada': true});
    })
    ..get('/rechazos', (Request request) async {
      final lista = await accesos.listarRechazos();
      return _lista([for (final rechazo in lista) rechazo.aJson()]);
    })
    ..post('/rechazos/reservar', (Request request) async {
      return _json(200, {'id': await accesos.reservarIdRechazo()});
    })
    ..put('/rechazos', (Request request) async {
      await accesos.guardarRechazo(_rechazo(await _leer(request)));
      return _json(200, {'guardado': true});
    })
    ..get('/notificaciones', (Request request) async {
      final lista = await accesos.listarNotificaciones();
      return _lista([for (final notificacion in lista) notificacion.aJson()]);
    })
    ..post('/notificaciones/reservar', (Request request) async {
      return _json(200, {'id': await accesos.reservarIdNotificacion()});
    })
    ..put('/notificaciones', (Request request) async {
      await accesos.guardarNotificacion(_notificacion(await _leer(request)));
      return _json(200, {'guardada': true});
    })
    ..get('/auditoria', (Request request) async {
      final lista = await auditoria.listar();
      return _lista([for (final registro in lista) registro.aJson()]);
    })
    ..post('/auditoria/reservar', (Request request) async {
      return _json(200, {'id': await auditoria.reservarId()});
    })
    ..post('/auditoria', (Request request) async {
      await auditoria.agregar(_auditoria(await _leer(request)));
      return _json(201, {'registrada': true});
    });

  return (Request request) async {
    if (request.method == 'OPTIONS') {
      return _vacio(204);
    }
    try {
      final respuesta = await router.call(request);
      return respuesta.change(headers: _cors);
    } on FormatException {
      return _json(400, {
        'mensaje': 'La solicitud no es válida. Avisa al equipo de desarrollo.',
      });
    } catch (_) {
      return _json(500, {'mensaje': 'El servidor tuvo un problema'});
    }
  };
}

const _cors = {
  'access-control-allow-origin': '*',
  'access-control-allow-methods': 'GET, POST, PUT, PATCH, OPTIONS',
  'access-control-allow-headers':
      'content-type, authorization, ngrok-skip-browser-warning',
  'content-type': 'application/json; charset=utf-8',
};

Response _json(int codigo, Map<String, Object?> cuerpo) {
  return Response(codigo, body: jsonEncode(cuerpo), headers: _cors);
}

Response _lista(List<Map<String, Object?>> cuerpo) {
  return Response(200, body: jsonEncode(cuerpo), headers: _cors);
}

Response _vacio(int codigo) => Response(codigo, headers: _cors);

Future<Map<String, Object?>> _leer(Request request) async {
  final texto = await request.readAsString();
  final decodificado = jsonDecode(texto);
  if (decodificado is! Map) {
    throw const FormatException();
  }
  return decodificado.map((clave, valor) => MapEntry(clave.toString(), valor));
}

String _texto(Map<String, Object?> cuerpo, String campo) {
  final valor = cuerpo[campo];
  if (valor is! String) {
    throw const FormatException();
  }
  return valor.trim();
}

String? _opcional(Map<String, Object?> cuerpo, String campo) {
  final valor = cuerpo[campo];
  if (valor == null || (valor is String && valor.trim().isEmpty)) {
    return null;
  }
  if (valor is! String) {
    throw const FormatException();
  }
  return valor.trim();
}

ViviendaRegistro _vivienda(Map<String, Object?> cuerpo) {
  return ViviendaRegistro(
    id: _texto(cuerpo, 'id'),
    numero: _texto(cuerpo, 'numero'),
    direccion: _texto(cuerpo, 'direccion'),
    estado: _texto(cuerpo, 'estado'),
    residenteId: _opcional(cuerpo, 'residenteId'),
    residenteNombre: _opcional(cuerpo, 'residenteNombre'),
  );
}

InvitacionRegistro _invitacion(Map<String, Object?> cuerpo) {
  return InvitacionRegistro(
    id: _texto(cuerpo, 'id'),
    viviendaId: _texto(cuerpo, 'viviendaId'),
    viviendaNumero: _texto(cuerpo, 'viviendaNumero'),
    residenteId: _texto(cuerpo, 'residenteId'),
    nombreVisitante: _texto(cuerpo, 'nombreVisitante'),
    entrada: _texto(cuerpo, 'entrada'),
    salida: _texto(cuerpo, 'salida'),
    codigoQr: _texto(cuerpo, 'codigoQr'),
    estado: _texto(cuerpo, 'estado'),
    estadoVisita: _texto(cuerpo, 'estadoVisita'),
  );
}

VisitaRegistro _visita(Map<String, Object?> cuerpo) {
  return VisitaRegistro(
    id: _texto(cuerpo, 'id'),
    viviendaId: _texto(cuerpo, 'viviendaId'),
    residenteId: _texto(cuerpo, 'residenteId'),
    nombreVisitante: _texto(cuerpo, 'nombreVisitante'),
    viviendaNumero: _opcional(cuerpo, 'viviendaNumero') ?? '',
    fecha: _texto(cuerpo, 'fecha'),
    entrada: _opcional(cuerpo, 'entrada'),
    salida: _opcional(cuerpo, 'salida'),
    estado: _texto(cuerpo, 'estado'),
    guardiaId: _opcional(cuerpo, 'guardiaId'),
    tipoIdentificacion: _opcional(cuerpo, 'tipoIdentificacion'),
    numeroIdentificacion: _opcional(cuerpo, 'numeroIdentificacion'),
    invitacionId: _opcional(cuerpo, 'invitacionId'),
    guardiaSalidaId: _opcional(cuerpo, 'guardiaSalidaId'),
    motivoSalida: _opcional(cuerpo, 'motivoSalida'),
  );
}

RechazoRegistro _rechazo(Map<String, Object?> cuerpo) {
  return RechazoRegistro(
    id: _texto(cuerpo, 'id'),
    codigoQr: _texto(cuerpo, 'codigoQr'),
    guardiaId: _texto(cuerpo, 'guardiaId'),
    fecha: _texto(cuerpo, 'fecha'),
    motivo: _texto(cuerpo, 'motivo'),
    viviendaId: _opcional(cuerpo, 'viviendaId'),
    viviendaNumero: _opcional(cuerpo, 'viviendaNumero'),
    invitacionId: _opcional(cuerpo, 'invitacionId'),
    descripcion: _opcional(cuerpo, 'descripcion'),
    nombreVisitante: _opcional(cuerpo, 'nombreVisitante'),
  );
}

NotificacionRegistro _notificacion(Map<String, Object?> cuerpo) {
  return NotificacionRegistro(
    id: _texto(cuerpo, 'id'),
    residenteId: _texto(cuerpo, 'residenteId'),
    viviendaId: _texto(cuerpo, 'viviendaId'),
    nombreVisitante: _texto(cuerpo, 'nombreVisitante'),
    fecha: _texto(cuerpo, 'fecha'),
    tipo: _texto(cuerpo, 'tipo'),
    motivo: _opcional(cuerpo, 'motivo'),
  );
}

AuditoriaRegistro _auditoria(Map<String, Object?> cuerpo) {
  return AuditoriaRegistro(
    id: _texto(cuerpo, 'id'),
    fecha: _texto(cuerpo, 'fecha'),
    usuarioId: _opcional(cuerpo, 'usuarioId') ?? '',
    usuarioNombre: _texto(cuerpo, 'usuarioNombre'),
    rol: _texto(cuerpo, 'rol'),
    operacion: _texto(cuerpo, 'operacion'),
    viviendaNumero: _opcional(cuerpo, 'viviendaNumero') ?? '',
    resultado: _texto(cuerpo, 'resultado'),
  );
}

import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:servidor/almacen_usuarios.dart';

Handler rutasUsuarios(AlmacenUsuarios almacen) {
  final router = Router()
    ..get('/salud', (Request request) {
      return _json(200, {'estado': 'ok'});
    })
    ..get('/usuarios', (Request request) async {
      final correo = request.url.queryParameters['correo'];
      if (correo != null) {
        final usuario = await almacen.buscarPorCorreo(correo);
        if (usuario == null) {
          return _json(404, {'mensaje': 'No encontramos lo que buscabas.'});
        }
        return _json(200, usuario.aJson());
      }
      final usuarios = await almacen.listar();
      return _cuerpo(
        200,
        jsonEncode([for (final usuario in usuarios) usuario.aJson()]),
      );
    })
    ..post('/usuarios/verificar', (Request request) async {
      final cuerpo = await _leer(request);
      final coincide = await almacen.contrasenaCoincide(
        correo: _texto(cuerpo, 'correo'),
        contrasena: _texto(cuerpo, 'contrasena'),
      );
      return _json(200, {'coincide': coincide});
    })
    ..post('/usuarios/reservar', (Request request) async {
      return _json(200, {'id': await almacen.reservarId()});
    })
    ..post('/usuarios/recuperacion/consultar', (Request request) async {
      final cuerpo = await _leer(request);
      final registro = await almacen.buscarCodigoRecuperacion(
        _texto(cuerpo, 'codigo'),
      );
      if (registro == null) {
        return _json(404, {'mensaje': 'No encontramos lo que buscabas.'});
      }
      return _json(200, {'correo': registro.correo, 'vence': registro.vence});
    })
    ..post('/usuarios/recuperacion/consumir', (Request request) async {
      final cuerpo = await _leer(request);
      await almacen.consumirCodigoRecuperacion(_texto(cuerpo, 'codigo'));
      return _json(200, {'consumido': true});
    })
    ..post('/usuarios/recuperacion', (Request request) async {
      final cuerpo = await _leer(request);
      await almacen.guardarCodigoRecuperacion(
        codigo: _texto(cuerpo, 'codigo'),
        correo: _texto(cuerpo, 'correo'),
        vence: _texto(cuerpo, 'vence'),
      );
      return _json(200, {'guardado': true});
    })
    ..post('/usuarios/contrasena', (Request request) async {
      final cuerpo = await _leer(request);
      await almacen.cambiarContrasena(
        correo: _texto(cuerpo, 'correo'),
        contrasena: _texto(cuerpo, 'contrasena'),
      );
      return _json(200, {'actualizada': true});
    })
    ..post('/usuarios', (Request request) async {
      final cuerpo = await _leer(request);
      try {
        await almacen.registrar(
          _usuario(cuerpo),
          contrasena: _texto(cuerpo, 'contrasena'),
        );
      } on CorreoDuplicado {
        return _json(409, {'mensaje': 'El correo ya está registrado'});
      }
      return _json(201, {'registrado': true});
    })
    ..get('/usuarios/<id>', (Request request, String id) async {
      final usuario = await almacen.buscarPorId(id);
      if (usuario == null) {
        return _json(404, {'mensaje': 'No encontramos lo que buscabas.'});
      }
      return _json(200, usuario.aJson());
    })
    ..patch('/usuarios/<id>', (Request request, String id) async {
      final cuerpo = await _leer(request);
      final actual = await almacen.buscarPorId(id);
      if (actual == null) {
        return _json(404, {'mensaje': 'No encontramos lo que buscabas.'});
      }
      await almacen.actualizar(
        UsuarioRegistro(
          id: actual.id,
          nombre: _texto(cuerpo, 'nombre'),
          correo: actual.correo,
          telefono: _texto(cuerpo, 'telefono'),
          rol: _texto(cuerpo, 'rol'),
          estado: _texto(cuerpo, 'estado'),
          viviendaId: _opcional(cuerpo, 'viviendaId'),
          viviendaNumero: _opcional(cuerpo, 'viviendaNumero'),
        ),
      );
      return _json(200, {'actualizado': true});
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
  return _cuerpo(codigo, jsonEncode(cuerpo));
}

Response _cuerpo(int codigo, String cuerpo) {
  return Response(codigo, body: cuerpo, headers: _cors);
}

Response _vacio(int codigo) {
  return Response(codigo, headers: _cors);
}

Future<Map<String, Object?>> _leer(Request request) async {
  final texto = await request.readAsString();
  if (texto.trim().isEmpty) {
    throw const FormatException();
  }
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
  if (valor == null) {
    return null;
  }
  if (valor is! String || valor.trim().isEmpty) {
    return null;
  }
  return valor.trim();
}

UsuarioRegistro _usuario(Map<String, Object?> cuerpo) {
  return UsuarioRegistro(
    id: _texto(cuerpo, 'id'),
    nombre: _texto(cuerpo, 'nombre'),
    correo: _texto(cuerpo, 'correo').toLowerCase(),
    telefono: _texto(cuerpo, 'telefono'),
    rol: _texto(cuerpo, 'rol'),
    estado: _texto(cuerpo, 'estado'),
    viviendaId: _opcional(cuerpo, 'viviendaId'),
    viviendaNumero: _opcional(cuerpo, 'viviendaNumero'),
  );
}

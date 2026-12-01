import 'dart:convert';

import 'package:servidor/almacen_usuarios_memoria.dart';
import 'package:servidor/rutas_usuarios.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late Handler handler;

  setUp(() async {
    final almacen = AlmacenUsuariosMemoria();
    await almacen.preparar();
    handler = rutasUsuarios(almacen);
  });

  test('la cuenta semilla entra y una contraseña distinta no', () async {
    final correcta = await _enviar(handler, 'POST', '/usuarios/verificar', {
      'correo': 'admin@securityaccess.com',
      'contrasena': 'Admin1234',
    });
    final incorrecta = await _enviar(handler, 'POST', '/usuarios/verificar', {
      'correo': 'admin@securityaccess.com',
      'contrasena': 'otra',
    });

    expect(correcta.statusCode, 200);
    expect(jsonDecode(await correcta.readAsString()), {'coincide': true});
    expect(jsonDecode(await incorrecta.readAsString()), {'coincide': false});
  });

  test('un correo desconocido responde 404 y no trae la contraseña', () async {
    final respuesta = await _enviar(
      handler,
      'GET',
      '/usuarios?correo=nadie@securityaccess.com',
      null,
    );
    final ana = await _enviar(
      handler,
      'GET',
      '/usuarios?correo=admin@securityaccess.com',
      null,
    );

    expect(respuesta.statusCode, 404);
    final cuerpo = jsonDecode(await ana.readAsString()) as Map<String, Object?>;
    expect(cuerpo['nombre'], 'Ana Administradora');
    expect(cuerpo.containsKey('contrasena'), isFalse);
    expect(cuerpo.containsKey('contrasena_hash'), isFalse);
  });

  test('un usuario nuevo se conserva y puede cambiar la contraseña', () async {
    final id = await _enviar(handler, 'POST', '/usuarios/reservar', {});
    final nuevoId =
        (jsonDecode(await id.readAsString()) as Map<String, Object?>)['id'];
    final alta = await _enviar(handler, 'POST', '/usuarios', {
      'id': nuevoId,
      'nombre': 'Carmen Nueva',
      'correo': 'carmen@securityaccess.com',
      'telefono': '555',
      'rol': 'residente',
      'estado': 'activo',
      'contrasena': 'Acceso123',
    });
    await _enviar(handler, 'POST', '/usuarios/contrasena', {
      'correo': 'carmen@securityaccess.com',
      'contrasena': 'OtraClave1',
    });
    final lista = await _enviar(handler, 'GET', '/usuarios', null);
    final acceso = await _enviar(handler, 'POST', '/usuarios/verificar', {
      'correo': 'carmen@securityaccess.com',
      'contrasena': 'OtraClave1',
    });

    expect(alta.statusCode, 201);
    final usuarios = jsonDecode(await lista.readAsString()) as List<Object?>;
    expect(
      usuarios.where((usuario) {
        return usuario is Map &&
            usuario['correo'] == 'carmen@securityaccess.com';
      }),
      hasLength(1),
    );
    expect(jsonDecode(await acceso.readAsString()), {'coincide': true});
  });
}

Future<Response> _enviar(
  Handler handler,
  String metodo,
  String ruta,
  Map<String, Object?>? cuerpo,
) {
  return handler(
    Request(
      metodo,
      Uri.parse('http://localhost$ruta'),
      body: cuerpo == null ? null : jsonEncode(cuerpo),
      headers: cuerpo == null ? null : {'content-type': 'application/json'},
    ),
  ) as Future<Response>;
}

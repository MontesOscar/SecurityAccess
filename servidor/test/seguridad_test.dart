import 'dart:convert';
import 'dart:math';

import 'package:servidor/almacen_datos_memoria.dart';
import 'package:servidor/almacen_usuarios_memoria.dart';
import 'package:servidor/rutas_aplicacion.dart';
import 'package:servidor/seguridad.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

class _CorreoFalso implements EnvioCorreo {
  final enviados = <String, String>{};

  @override
  Future<bool> enviarCodigo({
    required String correo,
    required String codigo,
  }) async {
    enviados[correo] = codigo;
    return true;
  }
}

void main() {
  late Handler api;
  late _CorreoFalso correo;

  setUp(() async {
    final usuarios = AlmacenUsuariosMemoria();
    final viviendas = AlmacenViviendasMemoria();
    final accesos = AlmacenAccesosMemoria();
    final auditoria = AlmacenAuditoriaMemoria();
    await usuarios.preparar();
    await viviendas.preparar();
    await accesos.preparar();
    await auditoria.preparar();
    correo = _CorreoFalso();
    api = rutasAplicacion(
      usuarios: usuarios,
      viviendas: viviendas,
      accesos: accesos,
      auditoria: auditoria,
      envio: correo,
      limite: LimiteIntentos(maximo: 3),
    );
  });

  Future<String> entrar(String correo, String contrasena) async {
    final respuesta = await _enviar(api, 'POST', '/sesion', {
      'correo': correo,
      'contrasena': contrasena,
    });
    expect(respuesta.statusCode, 200);
    final cuerpo = jsonDecode(await respuesta.readAsString()) as Map;
    return cuerpo['token'] as String;
  }

  test('sin token la API no entrega datos ni cambia contraseñas', () async {
    final lista = await _enviar(api, 'GET', '/usuarios', null);
    final viviendas = await _enviar(api, 'GET', '/viviendas', null);
    final cambio = await _enviar(api, 'POST', '/usuarios/contrasena', {
      'correo': 'admin@securityaccess.com',
      'contrasena': 'Hackeada1',
    });
    final falso = await _enviar(api, 'GET', '/usuarios', null, token: 'x');

    expect(lista.statusCode, 401);
    expect(viviendas.statusCode, 401);
    expect(cambio.statusCode, 401);
    expect(falso.statusCode, 401);
    expect((await _enviar(api, 'GET', '/salud', null)).statusCode, 200);
  });

  test(
    'el inicio de sesión entrega token y rechaza la contraseña mala',
    () async {
      final mala = await _enviar(api, 'POST', '/sesion', {
        'correo': 'admin@securityaccess.com',
        'contrasena': 'otra',
      });
      final inactivo = await _enviar(api, 'POST', '/sesion', {
        'correo': 'inactivo@securityaccess.com',
        'contrasena': 'Inactivo1',
      });
      final token = await entrar('ADMIN@securityaccess.com', 'Admin1234');
      final lista = await _enviar(api, 'GET', '/usuarios', null, token: token);

      expect(mala.statusCode, 401);
      expect(
        (jsonDecode(await inactivo.readAsString()) as Map)['token'],
        isNull,
      );
      expect(lista.statusCode, 200);

      await _enviar(api, 'POST', '/sesion/cerrar', {}, token: token);
      final despues = await _enviar(
        api,
        'GET',
        '/usuarios',
        null,
        token: token,
      );
      expect(despues.statusCode, 401);
    },
  );

  test('demasiados intentos fallidos bloquean al cliente', () async {
    for (var i = 0; i < 3; i++) {
      await _enviar(api, 'POST', '/sesion', {
        'correo': 'admin@securityaccess.com',
        'contrasena': 'mala$i',
      });
    }
    final bloqueado = await _enviar(api, 'POST', '/sesion', {
      'correo': 'admin@securityaccess.com',
      'contrasena': 'Admin1234',
    });
    expect(bloqueado.statusCode, 429);
  });

  test('cada quien cambia solo su contraseña y no su rol', () async {
    final residente = await entrar(
      'residente@securityaccess.com',
      'Residente1',
    );
    final ajena = await _enviar(api, 'POST', '/usuarios/contrasena', {
      'correo': 'admin@securityaccess.com',
      'contrasena': 'Hackeada1',
    }, token: residente);
    final propia = await _enviar(api, 'POST', '/usuarios/contrasena', {
      'correo': 'residente@securityaccess.com',
      'contrasena': 'NuevaClave1',
    }, token: residente);
    final ascenso = await _enviar(api, 'PATCH', '/usuarios/usr-residente', {
      'nombre': 'Luis',
      'telefono': '',
      'rol': 'administrador',
      'estado': 'activo',
    }, token: residente);
    final lista = await _enviar(
      api,
      'GET',
      '/usuarios',
      null,
      token: residente,
    );
    final alta = await _enviar(
      api,
      'POST',
      '/usuarios/reservar',
      {},
      token: residente,
    );

    expect(ajena.statusCode, 403);
    expect(propia.statusCode, 200);
    expect(ascenso.statusCode, 403);
    expect(lista.statusCode, 403);
    expect(alta.statusCode, 403);
    await entrar('residente@securityaccess.com', 'NuevaClave1');
  });

  test('la recuperación genera el código en el servidor', () async {
    final viejo = await _enviar(api, 'POST', '/usuarios/recuperacion', {
      'codigo': '000000',
      'correo': 'admin@securityaccess.com',
      'vence': '2099-01-01T00:00:00.000',
    });
    final solicitud = await _enviar(api, 'POST', '/recuperacion/solicitar', {
      'correo': 'admin@securityaccess.com',
    });
    final desconocido = await _enviar(api, 'POST', '/recuperacion/solicitar', {
      'correo': 'nadie@securityaccess.com',
    });
    final codigo = correo.enviados['admin@securityaccess.com']!;
    final malo = await _enviar(api, 'POST', '/recuperacion/restablecer', {
      'codigo': codigo == '999999' ? '999998' : '999999',
      'contrasena': 'NuevaClave1',
    });
    final reutilizada = await _enviar(
      api,
      'POST',
      '/recuperacion/restablecer',
      {'codigo': codigo, 'contrasena': 'Admin1234'},
    );
    final bueno = await _enviar(api, 'POST', '/recuperacion/restablecer', {
      'codigo': codigo,
      'contrasena': 'NuevaClave1',
    });
    final otraVez = await _enviar(api, 'POST', '/recuperacion/restablecer', {
      'codigo': codigo,
      'contrasena': 'OtraClave2',
    });

    expect(viejo.statusCode, 410);
    expect(solicitud.statusCode, 200);
    expect(desconocido.statusCode, 200);
    expect(correo.enviados.keys, ['admin@securityaccess.com']);
    expect(malo.statusCode, 400);
    expect(
      (jsonDecode(await reutilizada.readAsString()) as Map)['motivo'],
      'reutilizada',
    );
    expect(bueno.statusCode, 200);
    expect(otraVez.statusCode, 400);
    await entrar('admin@securityaccess.com', 'NuevaClave1');
  });

  test('sin sesión solo se anota un inicio de sesión fallido', () async {
    Map<String, Object?> registro(String operacion, String resultado) => {
      'id': 'aud-${Random().nextInt(99999)}',
      'fecha': '2026-12-07T10:00:00.000',
      'usuarioNombre': 'x',
      'rol': '',
      'operacion': operacion,
      'resultado': resultado,
    };
    final fallo = await _enviar(
      api,
      'POST',
      '/auditoria',
      registro('Iniciar sesión', 'Credenciales inválidas'),
    );
    final falso = await _enviar(
      api,
      'POST',
      '/auditoria',
      registro('Crear vivienda', 'Correcto'),
    );
    expect(fallo.statusCode, 201);
    expect(falso.statusCode, 401);
  });
}

Future<Response> _enviar(
  Handler handler,
  String metodo,
  String ruta,
  Map<String, Object?>? cuerpo, {
  String? token,
}) async {
  return await handler(
    Request(
      metodo,
      Uri.parse('http://localhost$ruta'),
      body: cuerpo == null ? null : jsonEncode(cuerpo),
      headers: {
        if (cuerpo != null) 'content-type': 'application/json',
        if (token != null) 'authorization': 'Bearer $token',
      },
    ),
  );
}

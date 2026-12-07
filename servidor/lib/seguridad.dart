import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:servidor/almacen_usuarios.dart';
import 'package:shelf/shelf.dart';

/// Cabeceras CORS compartidas. `authorization` hace falta para el token y
/// `ngrok-skip-browser-warning` para que ngrok no responda con su página de aviso.
const corsSeguridad = {
  'access-control-allow-origin': '*',
  'access-control-allow-methods': 'GET, POST, PUT, PATCH, OPTIONS',
  'access-control-allow-headers':
      'content-type, authorization, ngrok-skip-browser-warning',
  'content-type': 'application/json; charset=utf-8',
};

const operacionInicioSesion = 'Iniciar sesión';
const _rolAdministrador = 'administrador';

class SesionActiva {
  SesionActiva({
    required this.usuarioId,
    required this.correo,
    required this.rol,
    required this.ultimoUso,
  });

  final String usuarioId;
  final String correo;
  final String rol;
  DateTime ultimoUso;

  bool get esAdministrador => rol == _rolAdministrador;
}

/// Tokens de sesión en memoria. Si la API se reinicia, todos vuelven a entrar.
class Sesiones {
  Sesiones({
    this.vigencia = const Duration(hours: 12),
    DateTime Function()? ahora,
    Random? aleatorio,
  }) : _ahora = ahora ?? DateTime.now,
       _aleatorio = aleatorio ?? Random.secure();

  final Duration vigencia;
  final DateTime Function() _ahora;
  final Random _aleatorio;
  final Map<String, SesionActiva> _activas = {};

  String abrir(UsuarioRegistro usuario) {
    final bytes = List<int>.generate(32, (_) => _aleatorio.nextInt(256));
    final token = base64Url.encode(bytes).replaceAll('=', '');
    _activas[token] = SesionActiva(
      usuarioId: usuario.id,
      correo: usuario.correo,
      rol: usuario.rol,
      ultimoUso: _ahora(),
    );
    return token;
  }

  SesionActiva? buscar(String token) {
    final sesion = _activas[token];
    if (sesion == null) {
      return null;
    }
    final ahora = _ahora();
    if (ahora.difference(sesion.ultimoUso) > vigencia) {
      _activas.remove(token);
      return null;
    }
    sesion.ultimoUso = ahora;
    return sesion;
  }

  void cerrar(String token) => _activas.remove(token);

  void cerrarDeCorreo(String correo) {
    _activas.removeWhere((_, sesion) => sesion.correo == correo);
  }
}

/// Cuenta fallos por cliente para frenar a quien prueba contraseñas o códigos.
class LimiteIntentos {
  LimiteIntentos({
    this.maximo = 10,
    this.ventana = const Duration(minutes: 15),
    DateTime Function()? ahora,
  }) : _ahora = ahora ?? DateTime.now;

  final int maximo;
  final Duration ventana;
  final DateTime Function() _ahora;
  final Map<String, List<DateTime>> _fallos = {};

  bool bloqueado(String clave) => _recientes(clave).length >= maximo;

  void fallo(String clave) => _recientes(clave).add(_ahora());

  void limpiar(String clave) => _fallos.remove(clave);

  List<DateTime> _recientes(String clave) {
    final limite = _ahora().subtract(ventana);
    final lista = _fallos.putIfAbsent(clave, () => []);
    lista.removeWhere((fecha) => fecha.isBefore(limite));
    return lista;
  }
}

abstract class EnvioCorreo {
  Future<bool> enviarCodigo({required String correo, required String codigo});
}

class EnvioEmailJs implements EnvioCorreo {
  EnvioEmailJs({
    required this.servicio,
    required this.plantilla,
    required this.clavePublica,
    this.clavePrivada,
  });

  final String servicio;
  final String plantilla;
  final String clavePublica;
  final String? clavePrivada;

  @override
  Future<bool> enviarCodigo({
    required String correo,
    required String codigo,
  }) async {
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final peticion = await cliente.postUrl(
        Uri.https('api.emailjs.com', 'api/v1.0/email/send'),
      );
      peticion.headers.contentType = ContentType.json;
      peticion.write(
        jsonEncode({
          'service_id': servicio,
          'template_id': plantilla,
          'user_id': clavePublica,
          if (clavePrivada != null && clavePrivada!.isNotEmpty)
            'accessToken': clavePrivada,
          'template_params': {'to_email': correo, 'codigo': codigo},
        }),
      );
      final respuesta = await peticion.close();
      final texto = await respuesta.transform(utf8.decoder).join();
      if (respuesta.statusCode == 200) {
        return true;
      }
      stderr.writeln('EmailJS respondió ${respuesta.statusCode}: $texto');
      return false;
    } on Object catch (error) {
      stderr.writeln('EmailJS no respondió: $error');
      return false;
    } finally {
      cliente.close();
    }
  }
}

String? reglaContrasena(String valor) {
  final tieneMayuscula = RegExp(r'[A-ZÁÉÍÓÚÜÑ]').hasMatch(valor);
  final tieneNumero = RegExp(r'[0-9]').hasMatch(valor);
  if (valor.length < 8 || !tieneMayuscula || !tieneNumero) {
    return 'La contraseña debe tener al menos 8 caracteres, una mayúscula y un número';
  }
  return null;
}

/// Envuelve la API: atiende inicio de sesión y recuperación, y exige un token
/// válido en todo lo demás.
Handler protegerApi(
  Handler api, {
  required AlmacenUsuarios usuarios,
  required Sesiones sesiones,
  EnvioCorreo? envio,
  LimiteIntentos? limite,
  DateTime Function()? ahora,
  Random? aleatorio,
  bool mostrarCodigoSiFallaCorreo = false,
}) {
  final intentos = limite ?? LimiteIntentos();
  final reloj = ahora ?? DateTime.now;
  final azar = aleatorio ?? Random.secure();

  Future<Response> iniciarSesion(Request request) async {
    final cliente = 'sesion:${_cliente(request)}';
    if (intentos.bloqueado(cliente)) {
      return _demasiados();
    }
    final cuerpo = await _leer(request);
    final correo = _texto(cuerpo, 'correo').toLowerCase();
    final contrasena = _texto(cuerpo, 'contrasena');
    final usuario = await usuarios.buscarPorCorreo(correo);
    final coincide =
        usuario != null &&
        await usuarios.contrasenaCoincide(
          correo: correo,
          contrasena: contrasena,
        );
    if (usuario == null || !coincide) {
      intentos.fallo(cliente);
      return _json(401, {'mensaje': 'Credenciales inválidas'});
    }
    intentos.limpiar(cliente);
    if (usuario.estado != 'activo') {
      // Sin token: la app solo necesita saber que la cuenta está desactivada.
      return _json(200, {'usuario': usuario.aJson(), 'token': null});
    }
    return _json(200, {
      'usuario': usuario.aJson(),
      'token': sesiones.abrir(usuario),
    });
  }

  Future<Response> solicitarRecuperacion(Request request) async {
    final cliente = 'solicitud:${_cliente(request)}';
    if (intentos.bloqueado(cliente)) {
      return _demasiados();
    }
    // Cada solicitud cuenta, para que nadie use la API para mandar correos sin fin.
    intentos.fallo(cliente);
    final correo = _texto(await _leer(request), 'correo').toLowerCase();
    final usuario = await usuarios.buscarPorCorreo(correo);
    if (usuario != null) {
      final codigo = List.generate(6, (_) => azar.nextInt(10)).join();
      await usuarios.guardarCodigoRecuperacion(
        codigo: codigo,
        correo: usuario.correo,
        vence: reloj().add(const Duration(minutes: 15)).toIso8601String(),
      );
      final enviado =
          await envio?.enviarCodigo(correo: usuario.correo, codigo: codigo) ??
          false;
      if (!enviado && mostrarCodigoSiFallaCorreo) {
        stdout.writeln(
          'El correo no salió. Código de recuperación de ${usuario.correo}: $codigo',
        );
      }
    }
    // Misma respuesta exista o no la cuenta.
    return _json(200, {
      'mensaje': 'Si está registrado, recibirás instrucciones',
    });
  }

  Future<Response> restablecer(Request request) async {
    final cliente = 'codigo:${_cliente(request)}';
    if (intentos.bloqueado(cliente)) {
      return _demasiados();
    }
    final cuerpo = await _leer(request);
    final codigo = _texto(cuerpo, 'codigo');
    final nueva = _texto(cuerpo, 'contrasena');
    final regla = reglaContrasena(nueva);
    if (regla != null) {
      return _json(400, {'motivo': 'regla', 'mensaje': regla});
    }
    final guardado = codigo.isEmpty
        ? null
        : await usuarios.buscarCodigoRecuperacion(codigo);
    final vence = guardado == null ? null : DateTime.tryParse(guardado.vence);
    if (guardado == null || vence == null || !reloj().isBefore(vence)) {
      intentos.fallo(cliente);
      return _json(400, {
        'motivo': 'codigo',
        'mensaje': 'El código no es válido o ya venció',
      });
    }
    final repetida = await usuarios.contrasenaCoincide(
      correo: guardado.correo,
      contrasena: nueva,
    );
    if (repetida) {
      return _json(400, {
        'motivo': 'reutilizada',
        'mensaje': 'No se puede reutilizar la contraseña anterior',
      });
    }
    await usuarios.cambiarContrasena(
      correo: guardado.correo,
      contrasena: nueva,
    );
    await usuarios.consumirCodigoRecuperacion(codigo);
    sesiones.cerrarDeCorreo(guardado.correo);
    intentos.limpiar(cliente);
    return _json(200, {'actualizada': true});
  }

  return (Request request) async {
    if (request.method == 'OPTIONS') {
      return Response(204, headers: corsSeguridad);
    }
    final ruta = request.url.path;
    try {
      // Rutas públicas.
      if (request.method == 'GET' && ruta == 'salud') {
        return await api(request);
      }
      if (request.method == 'POST' && ruta == 'sesion') {
        return await iniciarSesion(request);
      }
      if (request.method == 'POST' && ruta == 'recuperacion/solicitar') {
        return await solicitarRecuperacion(request);
      }
      if (request.method == 'POST' && ruta == 'recuperacion/restablecer') {
        return await restablecer(request);
      }
      // La recuperación vieja dejaba al teléfono crear sus propios códigos.
      if (ruta.startsWith('usuarios/recuperacion')) {
        return _json(410, {'mensaje': 'Usa /recuperacion/restablecer'});
      }

      final token = _token(request);
      final sesion = token == null ? null : sesiones.buscar(token);

      if (sesion == null) {
        // Sin sesión solo se anota en la auditoría un inicio de sesión fallido.
        return await _auditoriaSinSesion(request, api);
      }
      if (request.method == 'POST' && ruta == 'sesion/cerrar') {
        sesiones.cerrar(token!);
        return _json(200, {'cerrada': true});
      }

      final usuarioActual = await usuarios.buscarPorId(sesion.usuarioId);
      if (usuarioActual == null || usuarioActual.estado != 'activo') {
        sesiones.cerrar(token!);
        return _sinSesion();
      }
      final esAdmin = usuarioActual.rol == _rolAdministrador;

      // Contraseñas: cada quien verifica y cambia solo la suya.
      if (request.method == 'POST' &&
          (ruta == 'usuarios/verificar' || ruta == 'usuarios/contrasena')) {
        final texto = await request.readAsString();
        final cuerpo = _decodificar(texto);
        if (_texto(cuerpo, 'correo').toLowerCase() != usuarioActual.correo) {
          return _prohibido();
        }
        if (ruta == 'usuarios/contrasena') {
          final regla = reglaContrasena(_texto(cuerpo, 'contrasena'));
          if (regla != null) {
            return _json(400, {'motivo': 'regla', 'mensaje': regla});
          }
        }
        return await api(request.change(body: texto));
      }

      // Alta de usuarios: solo el administrador.
      if (request.method == 'POST' &&
          (ruta == 'usuarios' || ruta == 'usuarios/reservar') &&
          !esAdmin) {
        return _prohibido();
      }

      // Lista completa de usuarios y bitácora de auditoría: solo el administrador.
      final esLista =
          request.method == 'GET' &&
          ruta == 'usuarios' &&
          !request.url.queryParameters.containsKey('correo');
      if ((esLista || (request.method == 'GET' && ruta == 'auditoria')) &&
          !esAdmin) {
        return _prohibido();
      }

      // Edición: el administrador edita a cualquiera; los demás solo su
      // nombre y teléfono, sin tocar rol, estado ni vivienda.
      if (request.method == 'PATCH' &&
          ruta.startsWith('usuarios/') &&
          !esAdmin) {
        final id = Uri.decodeComponent(ruta.substring('usuarios/'.length));
        if (id != usuarioActual.id) {
          return _prohibido();
        }
        final texto = await request.readAsString();
        final cuerpo = _decodificar(texto);
        if (_texto(cuerpo, 'rol') != usuarioActual.rol ||
            _texto(cuerpo, 'estado') != usuarioActual.estado ||
            _vacioANulo(cuerpo['viviendaId']) != usuarioActual.viviendaId) {
          return _prohibido();
        }
        return await api(request.change(body: texto));
      }

      return await api(request.change(context: {'sesion': sesion}));
    } on FormatException {
      return _json(400, {
        'mensaje': 'La solicitud no es válida. Avisa al equipo de desarrollo.',
      });
    } catch (_) {
      return _json(500, {'mensaje': 'El servidor tuvo un problema'});
    }
  };
}

Future<Response> _auditoriaSinSesion(Request request, Handler api) async {
  final ruta = request.url.path;
  if (request.method == 'POST' && ruta == 'auditoria/reservar') {
    return await api(request);
  }
  if (request.method == 'POST' && ruta == 'auditoria') {
    final texto = await request.readAsString();
    final cuerpo = _decodificar(texto);
    final esFalloDeInicio =
        cuerpo['operacion'] == operacionInicioSesion &&
        cuerpo['resultado'] != 'Correcto';
    if (esFalloDeInicio) {
      return await api(request.change(body: texto));
    }
  }
  return _sinSesion();
}

String? _token(Request request) {
  final valor = request.headers['authorization'];
  if (valor == null || !valor.startsWith('Bearer ')) {
    return null;
  }
  final token = valor.substring('Bearer '.length).trim();
  return token.isEmpty ? null : token;
}

String _cliente(Request request) {
  // Detrás de ngrok la IP real llega en X-Forwarded-For.
  final reenviado = request.headers['x-forwarded-for'];
  if (reenviado != null && reenviado.isNotEmpty) {
    return reenviado.split(',').first.trim();
  }
  final conexion = request.context['shelf.io.connection_info'];
  if (conexion is HttpConnectionInfo) {
    return conexion.remoteAddress.address;
  }
  return 'desconocido';
}

String? _vacioANulo(Object? valor) {
  if (valor is! String || valor.trim().isEmpty) {
    return null;
  }
  return valor.trim();
}

Response _json(int codigo, Map<String, Object?> cuerpo) {
  return Response(codigo, body: jsonEncode(cuerpo), headers: corsSeguridad);
}

Response _sinSesion() =>
    _json(401, {'mensaje': 'Tu sesión terminó. Vuelve a iniciar sesión.'});

Response _prohibido() =>
    _json(403, {'mensaje': 'No tienes permiso para hacer esto.'});

Response _demasiados() => _json(429, {
  'mensaje': 'Demasiados intentos. Espera unos minutos e intenta de nuevo.',
});

Future<Map<String, Object?>> _leer(Request request) async {
  return _decodificar(await request.readAsString());
}

Map<String, Object?> _decodificar(String texto) {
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

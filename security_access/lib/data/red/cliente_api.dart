import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:security_access/domain/falla_red.dart';

class RespuestaHttp {
  const RespuestaHttp(this.codigo, this.cuerpo);

  final int codigo;
  final Object? cuerpo;
}

class ClienteApi {
  ClienteApi({required this.base, http.Client? cliente})
    : _cliente = cliente ?? http.Client();

  final Uri base;
  final http.Client _cliente;

  /// Token que entrega la API al iniciar sesión. Viaja en cada petición.
  String? token;

  static const _espera = Duration(seconds: 12);
  Map<String, String> get _encabezados => {
    'content-type': 'application/json; charset=utf-8',
    // Sin esto ngrok puede responder con su página de aviso en vez de la API.
    'ngrok-skip-browser-warning': 'true',
    if (token != null) 'authorization': 'Bearer $token',
  };

  Future<RespuestaHttp> enviar({
    required String metodo,
    required String ruta,
    Map<String, Object?>? cuerpo,
  }) async {
    final uri = base.resolve(ruta);
    try {
      final respuesta = await _pedir(metodo, uri, cuerpo).timeout(_espera);
      if (respuesta.statusCode >= 500) {
        throw ErrorDelServidor(respuesta.statusCode);
      }
      if (respuesta.body.trim().isEmpty) {
        return RespuestaHttp(respuesta.statusCode, null);
      }
      try {
        return RespuestaHttp(respuesta.statusCode, jsonDecode(respuesta.body));
      } on FormatException {
        throw const RespuestaInvalida();
      }
    } on FallaRed {
      rethrow;
    } on TimeoutException {
      throw const TiempoAgotado();
    } on http.ClientException {
      throw const SinConexion();
    }
  }

  Future<http.Response> _pedir(
    String metodo,
    Uri uri,
    Map<String, Object?>? cuerpo,
  ) {
    final texto = cuerpo == null ? null : jsonEncode(cuerpo);
    return switch (metodo) {
      'GET' => _cliente.get(uri, headers: _encabezados),
      'POST' => _cliente.post(uri, headers: _encabezados, body: texto),
      'PUT' => _cliente.put(uri, headers: _encabezados, body: texto),
      'PATCH' => _cliente.patch(uri, headers: _encabezados, body: texto),
      _ => throw ArgumentError(metodo),
    };
  }
}

import 'package:flutter/material.dart';
import 'package:security_access/app/crear_aplicacion.dart';

const _api = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://127.0.0.1:8080/',
);

void main() {
  runApp(crearAplicacion(apiBaseUrl: _api));
}

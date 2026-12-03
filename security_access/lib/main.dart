import 'package:flutter/material.dart';
import 'package:security_access/app/crear_aplicacion.dart';

const _api = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8080/',
);

void main() {
  runApp(crearAplicacion(apiBaseUrl: _api));
}

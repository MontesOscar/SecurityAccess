import 'package:flutter/services.dart';

const _canal = MethodChannel('com.example.security_access/descargas');

Future<void> descargarArchivoCsv({
  required String nombre,
  required String contenido,
}) {
  return _canal.invokeMethod<void>('guardarCsv', {
    'nombre': nombre,
    'contenido': contenido,
  });
}

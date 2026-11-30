import 'dart:convert';

import 'package:web/web.dart';

Future<void> descargarArchivoCsv({
  required String nombre,
  required String contenido,
}) async {
  final enlace = document.createElement('a') as HTMLAnchorElement
    ..href = Uri.dataFromString(
      contenido,
      mimeType: 'text/csv',
      encoding: utf8,
    ).toString()
    ..download = nombre
    ..style.display = 'none';
  document.body?.children.add(enlace);
  enlace.click();
  enlace.remove();
}

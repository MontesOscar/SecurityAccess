import 'dart:io';
import 'dart:typed_data';

import 'package:security_access/presentation/invitaciones/resultado_compartir_qr.dart';
import 'package:share_plus/share_plus.dart';

Future<ResultadoCompartirQr> compartirPng({
  required Uint8List png,
  required String nombre,
  required String texto,
}) async {
  final seguro = nombre.replaceAll(RegExp(r'[/\\]'), '_');
  final archivo = File(
    '${Directory.systemTemp.path}${Platform.pathSeparator}$seguro',
  );
  await archivo.writeAsBytes(png, flush: true);
  final resultado = await SharePlus.instance.share(
    ShareParams(
      files: [XFile(archivo.path, mimeType: 'image/png', name: nombre)],
      fileNameOverrides: [nombre],
      text: texto,
      title: 'Invitación de acceso',
    ),
  );
  if (resultado.status == ShareResultStatus.dismissed) {
    return ResultadoCompartirQr.cancelado;
  }
  return ResultadoCompartirQr.menu;
}

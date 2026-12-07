import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Los campos de fecha y hora son de solo lectura y abren un calendario o un
/// reloj. En las pruebas se llena el valor elegido directamente.
Future<void> elegirEnCampo(
  WidgetTester tester,
  Finder campo,
  String valor,
) async {
  final texto = tester.widget<TextField>(
    find.descendant(of: campo, matching: find.byType(TextField)),
  );
  texto.controller!.text = valor;
  await tester.pump();
}

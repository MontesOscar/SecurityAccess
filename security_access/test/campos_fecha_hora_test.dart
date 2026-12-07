import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_access/presentation/comun/campos_fecha_hora.dart';

void main() {
  Widget envolver(Widget hijo) {
    return MaterialApp(
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: hijo),
    );
  }

  testWidgets('el campo de fecha abre el calendario en español', (
    tester,
  ) async {
    final controlador = TextEditingController(text: '10/12/2026');
    var cambios = 0;
    await tester.pumpWidget(
      envolver(
        CampoFecha(
          controller: controlador,
          etiqueta: 'Fecha de entrada *',
          primera: DateTime(2026, 1, 1),
          ultima: DateTime(2027, 12, 31),
          onChanged: () => cambios++,
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('ACEPTAR'), findsOneWidget);
    expect(find.textContaining('diciembre'), findsWidgets);

    await tester.tap(find.text('15'));
    await tester.tap(find.text('ACEPTAR'));
    await tester.pumpAndSettle();

    expect(controlador.text, '15/12/2026');
    expect(cambios, 1);
  });

  testWidgets('el filtro de fecha se puede quitar con la ✕', (tester) async {
    final controlador = TextEditingController(text: '01/12/2026');
    await tester.pumpWidget(
      envolver(
        CampoFecha(controller: controlador, etiqueta: 'Desde', borrable: true),
      ),
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(controlador.text, isEmpty);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('el campo de hora abre el reloj y guarda HH:mm', (tester) async {
    final controlador = TextEditingController(text: '09:30');
    await tester.pumpWidget(
      envolver(
        CampoHora(controller: controlador, etiqueta: 'Hora de entrada *'),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('ACEPTAR'), findsOneWidget);

    await tester.tap(find.text('ACEPTAR'));
    await tester.pumpAndSettle();

    expect(controlador.text, '09:30');
  });
}

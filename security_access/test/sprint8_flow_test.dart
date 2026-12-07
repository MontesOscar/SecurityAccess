import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_access/app/crear_aplicacion.dart';
import 'package:security_access/domain/entities/estado_visita.dart';
import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/presentation/reportes/descargar_csv.dart';

void main() {
  Future<void> entrar(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('campo-correo')),
      'admin@securityaccess.com',
    );
    await tester.enterText(
      find.byKey(const Key('campo-contrasena')),
      'Admin1234',
    );
    await tester.tap(find.byKey(const Key('boton-iniciar-sesion')));
    await tester.pumpAndSettle();
  }

  Future<void> preparar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => descargarCsvParaPruebas = null);
  }

  Future<void> aviso(WidgetTester tester, String mensaje) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(mensaje), findsWidgets);
    final messenger = tester.state<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    );
    messenger.hideCurrentSnackBar();
    await tester.pumpAndSettle();
  }

  testWidgets('el administrador filtra la auditoría de su inicio de sesión', (
    tester,
  ) async {
    await preparar(tester);
    await tester.pumpWidget(crearAplicacion());
    await entrar(tester);
    await tester.tap(find.byKey(const Key('abrir-auditoria')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pagina-auditoria')), findsOneWidget);
    expect(find.textContaining('Iniciar sesión'), findsOneWidget);
    expect(find.textContaining('Ana Administradora'), findsOneWidget);
    expect(find.text('Editar'), findsNothing);
    expect(find.text('Eliminar'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('campo-operacion-auditoria')),
      'Crear vivienda',
    );
    await tester.tap(find.byKey(const Key('boton-filtrar-auditoria')));
    await tester.pumpAndSettle();
    expect(find.text('No hay registros de auditoría.'), findsOneWidget);
  });

  testWidgets('un reporte vacío informa que no hay datos para exportar', (
    tester,
  ) async {
    await preparar(tester);
    var descargo = false;
    descargarCsvParaPruebas = (nombre, contenido) async {
      descargo = true;
    };
    await tester.pumpWidget(crearAplicacion());
    await entrar(tester);
    await tester.tap(find.byKey(const Key('abrir-reporte')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('boton-exportar-csv')));
    await aviso(tester, 'No hay datos para exportar');
    expect(descargo, isFalse);
  });

  testWidgets('el csv descargado contiene el acceso filtrado', (tester) async {
    await preparar(tester);
    String? contenido;
    descargarCsvParaPruebas = (nombre, datos) async {
      contenido = datos;
      expect(nombre, 'reporte-accesos.csv');
    };
    await tester.pumpWidget(
      crearAplicacion(
        visitasIniciales: [
          Visita(
            id: 'vis-1',
            viviendaId: 'viv-1',
            viviendaNumero: '101',
            residenteId: 'usr-residente',
            nombreVisitante: 'Ana Visitante',
            fecha: DateTime(2026, 11, 20, 9),
            entrada: DateTime(2026, 11, 20, 9),
            estado: EstadoVisita.dentro,
            guardiaId: 'usr-guardia',
          ),
        ],
      ),
    );
    await entrar(tester);
    await tester.tap(find.byKey(const Key('abrir-reporte')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('campo-vivienda-reporte')),
      '101',
    );
    await tester.tap(find.byKey(const Key('boton-exportar-csv')));
    await aviso(tester, 'Se descargó el reporte');
    expect(contenido, contains('Ana Visitante'));
    expect(contenido, contains('Visitante,Vivienda,Entrada'));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('abrir-auditoria')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Exportar reporte'), findsOneWidget);
  });
}

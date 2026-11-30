import 'package:security_access/presentation/reportes/descargar_csv_plataforma.dart'
    if (dart.library.js_interop) 'package:security_access/presentation/reportes/descargar_csv_web.dart'
    as plataforma;

typedef DescargarCsvPrueba = Future<void> Function(
  String nombre,
  String contenido,
);

DescargarCsvPrueba? descargarCsvParaPruebas;

Future<void> descargarCsv({required String nombre, required String contenido}) {
  final prueba = descargarCsvParaPruebas;
  if (prueba != null) {
    return prueba(nombre, contenido);
  }
  return plataforma.descargarArchivoCsv(nombre: nombre, contenido: contenido);
}

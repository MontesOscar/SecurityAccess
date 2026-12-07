import 'package:flutter/material.dart';
import 'package:security_access/app/crear_aplicacion.dart';

// Los dos valores llegan con --dart-define-from-file=ambientes/<ambiente>.json.
// Sin archivo, la app queda en desarrollo apuntando al emulador de Android.
const _ambiente = String.fromEnvironment(
  'AMBIENTE',
  defaultValue: 'desarrollo',
);
const _api = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8080/',
);

void main() {
  final app = crearAplicacion(apiBaseUrl: _api);
  if (_ambiente == 'produccion') {
    runApp(app);
    return;
  }
  // Fuera de producción se marca la pantalla para no confundir los ambientes.
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Banner(
        message: _ambiente.toUpperCase(),
        location: BannerLocation.topStart,
        child: app,
      ),
    ),
  );
}

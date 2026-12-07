import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/presentation/auth_gate.dart';
import 'package:security_access/presentation/comun/marco_telefono.dart';
import 'package:security_access/presentation/comun/tema_app.dart';
import 'package:security_access/presentation/session/vigilar_inactividad.dart';

class SecurityAccessApp extends StatelessWidget {
  const SecurityAccessApp({required this.dependencias, super.key});

  final Dependencias dependencias;

  @override
  Widget build(BuildContext context) {
    return DependenciasApp(
      dependencias: dependencias,
      child: MaterialApp(
        navigatorKey: dependencias.navigatorKey,
        title: 'Security Access',
        theme: temaSecurityAccess(),
        // Español de México para el calendario, el reloj y los textos de Material.
        locale: const Locale('es', 'MX'),
        supportedLocales: const [Locale('es', 'MX'), Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AuthGate(),
        builder: (context, child) {
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
              systemNavigationBarColor: Color(0xFFF7F7F8),
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
            child: VigilarInactividad(
              child: MarcoTelefono(child: child ?? const SizedBox.shrink()),
            ),
          );
        },
      ),
    );
  }
}

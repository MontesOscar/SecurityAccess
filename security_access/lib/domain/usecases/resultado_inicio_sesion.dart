import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/falla_red.dart';

sealed class ResultadoInicioSesion {
  const ResultadoInicioSesion();
}

class InicioSesionExitoso extends ResultadoInicioSesion {
  const InicioSesionExitoso(this.usuario);

  final Usuario usuario;
}

class InicioSesionCredencialesInvalidas extends ResultadoInicioSesion {
  const InicioSesionCredencialesInvalidas();
}

class InicioSesionCuentaInactiva extends ResultadoInicioSesion {
  const InicioSesionCuentaInactiva();
}

class InicioSesionFalloRed extends ResultadoInicioSesion {
  const InicioSesionFalloRed(this.falla);

  final FallaRed falla;
}

import 'package:flutter/foundation.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/usecases/iniciar_sesion.dart';
import 'package:security_access/domain/usecases/resultado_inicio_sesion.dart';
import 'package:security_access/presentation/comun/mensaje_falla_red.dart';
import 'package:security_access/presentation/comun/validacion_formulario.dart';
import 'package:security_access/presentation/login/login_state.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this._iniciarSesion, required this._alIngresar});

  final IniciarSesion _iniciarSesion;
  final void Function(Usuario usuario) _alIngresar;

  LoginState state = const LoginState();

  static const credencialesInvalidas = 'Credenciales inválidas';
  static const cuentaInactiva = 'Su cuenta se encuentra desactivada';

  void corregirCorreo() => _limpiar(correo: true);

  void corregirContrasena() => _limpiar(contrasena: true);

  void _limpiar({bool correo = false, bool contrasena = false}) {
    state = state.copyWith(
      errorCorreo: correo ? null : state.errorCorreo,
      errorContrasena: contrasena ? null : state.errorContrasena,
      limpiarErroresCampo: true,
      limpiarMensaje: true,
    );
    notifyListeners();
  }

  Future<void> enviar({
    required String correo,
    required String contrasena,
  }) async {
    if (state.cargando) {
      return;
    }

    final errorCorreo = ValidacionFormulario.correo(correo);
    final errorContrasena = ValidacionFormulario.contrasena(contrasena);
    if (errorCorreo != null || errorContrasena != null) {
      state = state.copyWith(
        errorCorreo: errorCorreo,
        errorContrasena: errorContrasena,
        limpiarMensaje: true,
        limpiarErroresCampo: true,
      );
      notifyListeners();
      return;
    }

    state = state.copyWith(
      cargando: true,
      limpiarMensaje: true,
      limpiarErroresCampo: true,
    );
    notifyListeners();

    final resultado = await _iniciarSesion(
      correo: correo,
      contrasena: contrasena,
    );

    switch (resultado) {
      case InicioSesionExitoso(:final usuario):
        _alIngresar(usuario);
      case InicioSesionCredencialesInvalidas():
        state = state.copyWith(
          cargando: false,
          mensaje: credencialesInvalidas,
          limpiarMensaje: true,
          limpiarErroresCampo: true,
        );
        notifyListeners();
      case InicioSesionCuentaInactiva():
        state = state.copyWith(
          cargando: false,
          mensaje: cuentaInactiva,
          limpiarMensaje: true,
          limpiarErroresCampo: true,
        );
        notifyListeners();
      case InicioSesionFalloRed(:final falla):
        state = state.copyWith(
          cargando: false,
          mensaje: mensajePara(falla),
          limpiarMensaje: true,
          limpiarErroresCampo: true,
        );
        notifyListeners();
    }
  }
}

import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/falla_red.dart';
import 'package:security_access/domain/repositories/auth_repository.dart';
import 'package:security_access/domain/usecases/registrar_auditoria.dart';
import 'package:security_access/domain/usecases/resultado_inicio_sesion.dart';

class IniciarSesion {
  const IniciarSesion(this._repositorio, {this.auditoria});

  final AuthRepository _repositorio;
  final RegistrarAuditoria? auditoria;

  static const operacion = 'Iniciar sesión';

  Future<ResultadoInicioSesion> call({
    required String correo,
    required String contrasena,
  }) async {
    final correoNormalizado = correo.trim().toLowerCase();
    if (correoNormalizado.isEmpty || contrasena.isEmpty) {
      await _registrar(
        nombre: correoNormalizado,
        resultado: 'Credenciales inválidas',
      );
      return const InicioSesionCredencialesInvalidas();
    }

    try {
      final usuario = await _repositorio.buscarPorCorreo(correoNormalizado);
      if (usuario == null) {
        await _registrar(
          nombre: correoNormalizado,
          resultado: 'Credenciales inválidas',
        );
        return const InicioSesionCredencialesInvalidas();
      }

      final coincide = await _repositorio.contrasenaCoincide(
        correo: correoNormalizado,
        contrasena: contrasena,
      );
      if (!coincide) {
        await _registrar(usuario: usuario, resultado: 'Credenciales inválidas');
        return const InicioSesionCredencialesInvalidas();
      }

      if (!usuario.estaActivo) {
        await _registrar(
          usuario: usuario,
          resultado: 'Su cuenta se encuentra desactivada',
        );
        return const InicioSesionCuentaInactiva();
      }

      await _repositorio.abrirSesion(usuario);
      await _registrar(
        usuario: usuario,
        resultado: RegistrarAuditoria.correcto,
      );
      return InicioSesionExitoso(usuario);
    } on FallaRed catch (falla) {
      return InicioSesionFalloRed(falla);
    }
  }

  Future<void> _registrar({
    Usuario? usuario,
    String nombre = '',
    required String resultado,
  }) {
    return auditoria?.anotar(
          usuario: usuario,
          nombre: nombre,
          operacion: operacion,
          resultado: resultado,
        ) ??
        Future.value();
  }
}

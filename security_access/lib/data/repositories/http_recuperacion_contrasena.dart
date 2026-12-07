import 'package:security_access/data/red/cliente_api.dart';
import 'package:security_access/domain/falla_red.dart';
import 'package:security_access/domain/usecases/recuperar_contrasena.dart';
import 'package:security_access/domain/usecases/regla_contrasena.dart';
import 'package:security_access/presentation/comun/mensaje_falla_red.dart';

/// Con API, el código lo genera, envía y valida el servidor. El teléfono solo
/// pide el código y luego manda el código con la contraseña nueva.
class HttpRecuperarContrasena extends RecuperarContrasena {
  HttpRecuperarContrasena(super.repositorio, this._api);

  final ClienteApi _api;

  @override
  Future<ResultadoSolicitudRecuperacion> solicitar(String correo) async {
    try {
      await _api.enviar(
        metodo: 'POST',
        ruta: 'recuperacion/solicitar',
        cuerpo: {'correo': correo.trim().toLowerCase()},
      );
    } on FallaRed {
      // Mismo aviso pase lo que pase, para no revelar qué correos existen.
    }
    return const SolicitudRecuperacionEmitida('');
  }

  @override
  Future<ResultadoRestablecerContrasena> restablecer({
    required String codigo,
    required String nueva,
    required String confirmacion,
  }) async {
    if (nueva != confirmacion) {
      return const RestablecimientoRechazado(RecuperarContrasena.noCoinciden);
    }
    final regla = reglaContrasena(nueva);
    if (regla != null) {
      return RestablecimientoRechazado(regla);
    }
    try {
      final respuesta = await _api.enviar(
        metodo: 'POST',
        ruta: 'recuperacion/restablecer',
        cuerpo: {'codigo': codigo.trim(), 'contrasena': nueva},
      );
      if (respuesta.codigo == 200) {
        return const ContrasenaRestablecida();
      }
      final cuerpo = respuesta.cuerpo;
      final motivo = cuerpo is Map ? cuerpo['motivo'] : null;
      final mensaje = cuerpo is Map ? cuerpo['mensaje'] : null;
      return RestablecimientoRechazado(switch (motivo) {
        'codigo' => RecuperarContrasena.codigoInvalido,
        'reutilizada' => RecuperarContrasena.reutilizada,
        _ when mensaje is String && mensaje.isNotEmpty => mensaje,
        _ => RecuperarContrasena.codigoInvalido,
      });
    } on FallaRed catch (falla) {
      return RestablecimientoRechazado(mensajePara(falla));
    }
  }
}

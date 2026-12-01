import 'package:security_access/data/red/cliente_api.dart';
import 'package:security_access/domain/falla_red.dart';
import 'package:security_access/domain/repositories/codigos_recuperacion_repository.dart';

class HttpCodigosRecuperacion implements CodigosRecuperacionRepository {
  HttpCodigosRecuperacion(this._api);

  final ClienteApi _api;

  @override
  Future<void> guardar({
    required String codigo,
    required String correo,
    required DateTime vence,
  }) async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'usuarios/recuperacion',
      cuerpo: {
        'codigo': codigo,
        'correo': correo,
        'vence': vence.toIso8601String(),
      },
    );
    _exigir(respuesta, 200);
  }

  @override
  Future<CodigoRecuperacionGuardado?> buscar(String codigo) async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'usuarios/recuperacion/consultar',
      cuerpo: {'codigo': codigo},
    );
    if (respuesta.codigo == 404) {
      return null;
    }
    _exigir(respuesta, 200);
    final cuerpo = _mapa(respuesta.cuerpo);
    final correo = cuerpo['correo'];
    final vence = cuerpo['vence'];
    final fecha = vence is String ? DateTime.tryParse(vence) : null;
    if (correo is! String || correo.isEmpty || fecha == null) {
      throw const RespuestaInvalida();
    }
    return CodigoRecuperacionGuardado(correo: correo, vence: fecha);
  }

  @override
  Future<void> consumir(String codigo) async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'usuarios/recuperacion/consumir',
      cuerpo: {'codigo': codigo},
    );
    _exigir(respuesta, 200);
  }

  void _exigir(RespuestaHttp respuesta, int esperado) {
    if (respuesta.codigo == esperado) {
      return;
    }
    throw PeticionRechazada(respuesta.codigo);
  }

  Map<String, dynamic> _mapa(Object? cuerpo) {
    if (cuerpo is! Map) {
      throw const RespuestaInvalida();
    }
    return cuerpo.map((clave, valor) => MapEntry(clave.toString(), valor));
  }
}

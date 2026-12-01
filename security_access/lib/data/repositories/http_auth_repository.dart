import 'package:security_access/data/red/cliente_api.dart';
import 'package:security_access/data/red/usuario_json.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/falla_red.dart';
import 'package:security_access/domain/repositories/auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({required Uri base, ClienteApi? api})
    : _api = api ?? ClienteApi(base: base);

  final ClienteApi _api;
  Usuario? sesionActual;

  @override
  Future<List<Usuario>> listar() async {
    final respuesta = await _api.enviar(metodo: 'GET', ruta: 'usuarios');
    _exigir(respuesta, 200);
    final lista = respuesta.cuerpo;
    if (lista is! List) {
      throw const RespuestaInvalida();
    }
    return [for (final item in lista) usuarioDesdeJson(_mapa(item))];
  }

  @override
  Future<Usuario?> buscarPorId(String id) async {
    final respuesta = await _api.enviar(
      metodo: 'GET',
      ruta: 'usuarios/${Uri.encodeComponent(id)}',
    );
    if (respuesta.codigo == 404) {
      return null;
    }
    _exigir(respuesta, 200);
    return usuarioDesdeJson(_mapa(respuesta.cuerpo));
  }

  @override
  Future<Usuario?> buscarPorCorreo(String correo) async {
    final respuesta = await _api.enviar(
      metodo: 'GET',
      ruta: 'usuarios?correo=${Uri.encodeQueryComponent(correo)}',
    );
    if (respuesta.codigo == 404) {
      return null;
    }
    _exigir(respuesta, 200);
    return usuarioDesdeJson(_mapa(respuesta.cuerpo));
  }

  @override
  Future<bool> contrasenaCoincide({
    required String correo,
    required String contrasena,
  }) async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'usuarios/verificar',
      cuerpo: {'correo': correo, 'contrasena': contrasena},
    );
    _exigir(respuesta, 200);
    final cuerpo = _mapa(respuesta.cuerpo);
    return cuerpo['coincide'] == true;
  }

  @override
  Future<String> reservarId() async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'usuarios/reservar',
      cuerpo: {},
    );
    _exigir(respuesta, 200);
    final id = _mapa(respuesta.cuerpo)['id'];
    if (id is! String || id.isEmpty) {
      throw const RespuestaInvalida();
    }
    return id;
  }

  @override
  Future<void> registrar(Usuario usuario, {required String contrasena}) async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'usuarios',
      cuerpo: usuarioAJson(usuario, contrasena: contrasena),
    );
    _exigir(respuesta, 201);
  }

  @override
  Future<void> actualizar(Usuario usuario) async {
    final respuesta = await _api.enviar(
      metodo: 'PATCH',
      ruta: 'usuarios/${Uri.encodeComponent(usuario.id)}',
      cuerpo: usuarioAJson(usuario),
    );
    if (respuesta.codigo == 404) {
      return;
    }
    _exigir(respuesta, 200);
  }

  @override
  Future<void> abrirSesion(Usuario usuario) async {
    sesionActual = usuario;
  }

  @override
  Future<void> cerrarSesion() async {
    sesionActual = null;
  }

  @override
  Future<void> cambiarContrasena({
    required String correo,
    required String contrasena,
  }) async {
    final respuesta = await _api.enviar(
      metodo: 'POST',
      ruta: 'usuarios/contrasena',
      cuerpo: {'correo': correo, 'contrasena': contrasena},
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

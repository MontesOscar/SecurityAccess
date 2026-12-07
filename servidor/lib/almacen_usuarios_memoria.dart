import 'package:servidor/almacen_usuarios.dart';
import 'package:servidor/cuentas_iniciales.dart';
import 'package:servidor/hash_contrasena.dart';

class _Guardado {
  _Guardado({required this.usuario, required this.contrasenaHash});

  UsuarioRegistro usuario;
  String contrasenaHash;
}

class AlmacenUsuariosMemoria implements AlmacenUsuarios {
  final List<_Guardado> _registros = [];
  final Map<String, CodigoRecuperacionRegistro> _codigos = {};
  var _secuencia = 0;

  @override
  Future<void> preparar() async {
    if (_registros.isNotEmpty) {
      return;
    }
    for (final cuenta in cuentasIniciales) {
      _registros.add(
        _Guardado(
          usuario: UsuarioRegistro(
            id: cuenta.id,
            nombre: cuenta.nombre,
            correo: cuenta.correo,
            telefono: '',
            rol: cuenta.rol,
            estado: cuenta.estado,
          ),
          contrasenaHash: hashContrasena(cuenta.contrasena),
        ),
      );
    }
  }

  @override
  Future<List<UsuarioRegistro>> listar() async {
    return [for (final registro in _registros) registro.usuario];
  }

  @override
  Future<UsuarioRegistro?> buscarPorId(String id) async {
    for (final registro in _registros) {
      if (registro.usuario.id == id) {
        return registro.usuario;
      }
    }
    return null;
  }

  @override
  Future<UsuarioRegistro?> buscarPorCorreo(String correo) async {
    final registro = _buscar(correo);
    return registro?.usuario;
  }

  @override
  Future<bool> contrasenaCoincide({
    required String correo,
    required String contrasena,
  }) async {
    final registro = _buscar(correo);
    if (registro == null) {
      return false;
    }
    return registro.contrasenaHash == hashContrasena(contrasena);
  }

  @override
  Future<String> reservarId() async {
    _secuencia += 1;
    return 'usr-$_secuencia';
  }

  @override
  Future<void> registrar(
    UsuarioRegistro usuario, {
    required String contrasena,
  }) async {
    if (_buscar(usuario.correo) != null) {
      throw const CorreoDuplicado();
    }
    _registros.add(
      _Guardado(usuario: usuario, contrasenaHash: hashContrasena(contrasena)),
    );
  }

  @override
  Future<void> actualizar(UsuarioRegistro usuario) async {
    final indice = _registros.indexWhere(
      (registro) => registro.usuario.id == usuario.id,
    );
    if (indice < 0) {
      return;
    }
    _registros[indice].usuario = usuario;
  }

  @override
  Future<void> cambiarContrasena({
    required String correo,
    required String contrasena,
  }) async {
    final registro = _buscar(correo);
    if (registro == null) {
      return;
    }
    registro.contrasenaHash = hashContrasena(contrasena);
  }

  @override
  Future<void> guardarCodigoRecuperacion({
    required String codigo,
    required String correo,
    required String vence,
  }) async {
    _codigos[hashContrasena(codigo)] = CodigoRecuperacionRegistro(
      correo: correo,
      vence: vence,
    );
  }

  @override
  Future<CodigoRecuperacionRegistro?> buscarCodigoRecuperacion(
    String codigo,
  ) async {
    return _codigos[hashContrasena(codigo)];
  }

  @override
  Future<void> consumirCodigoRecuperacion(String codigo) async {
    _codigos.remove(hashContrasena(codigo));
  }

  _Guardado? _buscar(String correo) {
    final normalizado = correo.trim().toLowerCase();
    for (final registro in _registros) {
      if (registro.usuario.correo.toLowerCase() == normalizado) {
        return registro;
      }
    }
    return null;
  }
}

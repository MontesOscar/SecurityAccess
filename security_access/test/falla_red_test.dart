import 'package:flutter_test/flutter_test.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/falla_red.dart';
import 'package:security_access/domain/repositories/auth_repository.dart';
import 'package:security_access/domain/usecases/iniciar_sesion.dart';
import 'package:security_access/domain/usecases/resultado_inicio_sesion.dart';
import 'package:security_access/presentation/comun/mensaje_falla_red.dart';

void main() {
  test('traduce cada falla de red al aviso de la pantalla', () {
    expect(
      mensajePara(const SinConexion()),
      'Sin conexión. Revisa tu red e intenta de nuevo.',
    );
    expect(
      mensajePara(const TiempoAgotado()),
      'El servidor tardó demasiado en responder. Intenta de nuevo.',
    );
    expect(
      mensajePara(const ErrorDelServidor(500)),
      'El servidor tuvo un problema (500). Intenta más tarde.',
    );
    expect(
      mensajePara(const PeticionRechazada(404)),
      'No encontramos lo que buscabas.',
    );
    expect(
      mensajePara(const PeticionRechazada(401)),
      'No tienes permiso para ver esta información.',
    );
    expect(
      mensajePara(const PeticionRechazada(403)),
      'No tienes permiso para ver esta información.',
    );
    expect(
      mensajePara(const PeticionRechazada(400)),
      'La solicitud no es válida. Avisa al equipo de desarrollo.',
    );
    expect(
      mensajePara(const RespuestaInvalida()),
      'Llegaron datos que no entendemos. Avisa al equipo de desarrollo.',
    );
  });

  test('el inicio de sesión no abre sesión si la API no responde', () async {
    final resultado = await IniciarSesion(_AuthQueFalla())(
      correo: 'admin@securityaccess.com',
      contrasena: 'Admin1234',
    );

    expect(resultado, isA<InicioSesionFalloRed>());
    final falla = (resultado as InicioSesionFalloRed).falla;
    expect(
      mensajePara(falla),
      'Sin conexión. Revisa tu red e intenta de nuevo.',
    );
  });
}

class _AuthQueFalla implements AuthRepository {
  @override
  Future<Autenticacion> autenticar({
    required String correo,
    required String contrasena,
  }) async {
    throw const SinConexion();
  }

  @override
  Future<Usuario?> buscarPorCorreo(String correo) async {
    throw const SinConexion();
  }

  @override
  Future<void> abrirSesion(Usuario usuario) async {}

  @override
  Future<void> actualizar(Usuario usuario) async {}

  @override
  Future<Usuario?> buscarPorId(String id) async => null;

  @override
  Future<void> cambiarContrasena({
    required String correo,
    required String contrasena,
  }) async {}

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<bool> contrasenaCoincide({
    required String correo,
    required String contrasena,
  }) async => false;

  @override
  Future<List<Usuario>> listar() async => const [];

  @override
  Future<void> registrar(Usuario usuario, {required String contrasena}) async {}

  @override
  Future<String> reservarId() async => 'usr-1';
}

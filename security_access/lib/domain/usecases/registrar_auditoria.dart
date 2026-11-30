import 'package:security_access/domain/entities/registro_auditoria.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/repositories/auditoria_repository.dart';

class RegistrarAuditoria {
  RegistrarAuditoria(this._repositorio, {DateTime Function()? ahora})
    : _ahora = ahora ?? DateTime.now;

  final AuditoriaRepository _repositorio;
  final DateTime Function() _ahora;

  static const correcto = 'Correcto';

  Future<void> anotar({
    Usuario? usuario,
    String nombre = '',
    String rol = '',
    required String operacion,
    String vivienda = '',
    required String resultado,
  }) async {
    await _repositorio.agregar(
      RegistroAuditoria(
        id: await _repositorio.reservarId(),
        fecha: _ahora(),
        usuarioId: usuario?.id ?? '',
        usuarioNombre: usuario?.nombre ?? nombre,
        rol: usuario?.rol.etiqueta ?? rol,
        operacion: operacion,
        viviendaNumero: vivienda,
        resultado: resultado,
      ),
    );
  }
}

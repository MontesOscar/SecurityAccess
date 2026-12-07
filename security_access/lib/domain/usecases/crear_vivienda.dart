import 'package:security_access/domain/entities/estado_vivienda.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/entities/vivienda.dart';
import 'package:security_access/domain/repositories/vivienda_repository.dart';
import 'package:security_access/domain/usecases/registrar_auditoria.dart';
import 'package:security_access/domain/usecases/resultado_crear_vivienda.dart';

class CrearVivienda {
  const CrearVivienda(this._repositorio, {this.auditoria});

  final ViviendaRepository _repositorio;
  final RegistrarAuditoria? auditoria;

  static const operacion = 'Crear vivienda';

  Future<ResultadoCrearVivienda> call({
    required String numero,
    required String direccion,
    Usuario? responsable,
  }) async {
    final numeroLimpio = numero.trim();
    final direccionLimpia = direccion.trim();
    if (numeroLimpio.isEmpty || direccionLimpia.isEmpty) {
      await _anotar(responsable, 'Datos inválidos', numeroLimpio);
      return const DatosViviendaInvalidos();
    }

    final existente = await _repositorio.buscarPorNumero(numeroLimpio);
    if (existente != null) {
      await _anotar(
        responsable,
        'La vivienda ya está registrada',
        numeroLimpio,
      );
      return const ViviendaYaRegistrada();
    }

    final vivienda = Vivienda(
      id: await _repositorio.reservarId(),
      numero: numeroLimpio,
      direccion: direccionLimpia,
      estado: EstadoVivienda.disponible,
    );
    await _repositorio.guardar(vivienda);
    await _anotar(responsable, RegistrarAuditoria.correcto, numeroLimpio);
    return ViviendaCreada(vivienda);
  }

  Future<void> _anotar(
    Usuario? responsable,
    String resultado,
    String vivienda,
  ) {
    return auditoria?.anotar(
          usuario: responsable,
          operacion: operacion,
          vivienda: vivienda,
          resultado: resultado,
        ) ??
        Future.value();
  }
}

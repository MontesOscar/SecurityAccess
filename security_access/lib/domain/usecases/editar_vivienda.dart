import 'package:security_access/domain/entities/estado_vivienda.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/repositories/auth_repository.dart';
import 'package:security_access/domain/repositories/vivienda_repository.dart';
import 'package:security_access/domain/usecases/registrar_auditoria.dart';
import 'package:security_access/domain/usecases/resultado_editar_vivienda.dart';

class EditarVivienda {
  const EditarVivienda(
    this._repositorio, {
    AuthRepository? usuarios,
    this.auditoria,
  }) : _usuarios = usuarios;

  final ViviendaRepository _repositorio;
  final AuthRepository? _usuarios;
  final RegistrarAuditoria? auditoria;

  Future<ResultadoEditarVivienda> call({
    required String id,
    required String direccion,
    String? residenteId,
    String? residenteNombre,
    required bool confirmarCambioResidente,
    Usuario? responsable,
  }) async {
    final actual = await _repositorio.buscarPorId(id);
    if (actual == null) {
      return const ViviendaEdicionNoEncontrada();
    }

    final direccionLimpia = direccion.trim();
    if (direccionLimpia.isEmpty) {
      return const DatosEdicionInvalidos();
    }

    final nuevoResidenteId = _vacioANulo(residenteId);
    final nuevoResidenteNombre = _vacioANulo(residenteNombre);
    final cambiaResidente = actual.residenteId != nuevoResidenteId;
    if (cambiaResidente && !confirmarCambioResidente) {
      return const EdicionRequiereConfirmacion();
    }

    final nuevoResidente = await _residenteAsignable(nuevoResidenteId);
    if (nuevoResidenteId != null &&
        _usuarios != null &&
        nuevoResidente == null) {
      return const ResidenteNoAsignable();
    }

    final estado = actual.estado == EstadoVivienda.inactiva
        ? EstadoVivienda.inactiva
        : nuevoResidenteId == null
        ? EstadoVivienda.disponible
        : EstadoVivienda.asignada;
    final actualizada = actual.copyWith(
      direccion: direccionLimpia,
      estado: estado,
      residenteId: nuevoResidenteId,
      residenteNombre: nuevoResidente?.nombre ?? nuevoResidenteNombre,
      limpiarResidente: true,
    );
    await _sincronizarResidentes(
      viviendaId: actual.id,
      numero: actual.numero,
      residenteAnteriorId: actual.residenteId,
      nuevoResidente: nuevoResidente,
    );
    await _repositorio.guardar(actualizada);
    await auditoria?.anotar(
      usuario: responsable,
      operacion: 'Editar vivienda',
      vivienda: actual.numero,
      resultado: RegistrarAuditoria.correcto,
    );
    return ViviendaActualizada(actualizada);
  }

  Future<Usuario?> _residenteAsignable(String? id) async {
    final usuarios = _usuarios;
    if (id == null || usuarios == null) {
      return null;
    }
    final usuario = await usuarios.buscarPorId(id);
    if (usuario == null || !usuario.estaActivo || !usuario.esResidente) {
      return null;
    }
    return usuario;
  }

  Future<void> _sincronizarResidentes({
    required String viviendaId,
    required String numero,
    required String? residenteAnteriorId,
    required Usuario? nuevoResidente,
  }) async {
    final usuarios = _usuarios;
    if (usuarios == null) {
      return;
    }
    if (nuevoResidente != null &&
        nuevoResidente.viviendaId != null &&
        nuevoResidente.viviendaId != viviendaId) {
      final otra = await _repositorio.buscarPorId(nuevoResidente.viviendaId!);
      if (otra != null) {
        await _repositorio.guardar(
          otra.copyWith(
            estado: otra.estado == EstadoVivienda.inactiva
                ? EstadoVivienda.inactiva
                : EstadoVivienda.disponible,
            limpiarResidente: true,
          ),
        );
      }
    }
    if (residenteAnteriorId != null &&
        residenteAnteriorId != nuevoResidente?.id) {
      final anterior = await usuarios.buscarPorId(residenteAnteriorId);
      if (anterior != null && anterior.viviendaId == viviendaId) {
        await usuarios.actualizar(anterior.copyWith(limpiarVivienda: true));
      }
    }
    if (nuevoResidente != null) {
      await usuarios.actualizar(
        nuevoResidente.copyWith(
          viviendaId: viviendaId,
          viviendaNumero: numero,
          limpiarVivienda: true,
        ),
      );
    }
  }

  String? _vacioANulo(String? valor) {
    final limpio = valor?.trim();
    if (limpio == null || limpio.isEmpty) {
      return null;
    }
    return limpio;
  }
}

import 'package:flutter/foundation.dart';
import 'package:security_access/domain/entities/estado_vivienda.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/usecases/cambiar_estado_vivienda.dart';
import 'package:security_access/domain/usecases/consultar_viviendas.dart';
import 'package:security_access/domain/usecases/resultado_cambio_estado_vivienda.dart';
import 'package:security_access/presentation/viviendas/viviendas_state.dart';

class ViviendasViewModel extends ChangeNotifier {
  ViviendasViewModel({
    required this._consultar,
    required this._cambiarEstado,
    this.responsable,
  });

  final ConsultarViviendas _consultar;
  final CambiarEstadoVivienda _cambiarEstado;
  final Usuario? responsable;

  ViviendasState state = const ViviendasState();

  static const desactivada = 'Vivienda desactivada correctamente';
  static const reactivada = 'Vivienda reactivada correctamente';

  Future<void> cargar() async {
    final viviendas = await _consultar(
      estado: state.filtro,
      texto: state.busqueda,
    );
    state = state.copyWith(viviendas: viviendas, cargando: false);
    notifyListeners();
  }

  Future<void> cambiarFiltro(EstadoVivienda? filtro) async {
    state = state.copyWith(filtro: filtro, limpiarFiltro: true);
    await cargar();
  }

  Future<void> buscar(String texto) async {
    state = state.copyWith(busqueda: texto);
    await cargar();
  }

  Future<String?> desactivar(String id) {
    return _cambiar(id: id, activar: false, mensaje: desactivada);
  }

  Future<String?> reactivar(String id) {
    return _cambiar(id: id, activar: true, mensaje: reactivada);
  }

  Future<String?> _cambiar({
    required String id,
    required bool activar,
    required String mensaje,
  }) async {
    final resultado = await _cambiarEstado(
      id: id,
      activar: activar,
      responsable: responsable,
    );
    if (resultado is! EstadoViviendaActualizado) {
      return null;
    }
    await cargar();
    return mensaje;
  }
}

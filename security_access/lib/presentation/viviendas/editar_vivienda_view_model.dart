import 'package:flutter/foundation.dart';
import 'package:security_access/domain/entities/estado_cuenta.dart';
import 'package:security_access/domain/entities/rol_usuario.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/entities/vivienda.dart';
import 'package:security_access/domain/usecases/consultar_usuarios.dart';
import 'package:security_access/domain/usecases/editar_vivienda.dart';
import 'package:security_access/domain/usecases/resultado_editar_vivienda.dart';
import 'package:security_access/presentation/comun/validacion_formulario.dart';

class EditarViviendaState {
  const EditarViviendaState({
    this.guardando = false,
    this.cargado = false,
    this.residentes = const [],
    this.residenteId,
    this.errorDireccion,
    this.errorResidente,
    this.mensaje,
  });

  final bool guardando;
  final bool cargado;
  final List<Usuario> residentes;
  final String? residenteId;
  final String? errorDireccion;
  final String? errorResidente;
  final String? mensaje;

  EditarViviendaState copyWith({
    bool? guardando,
    bool? cargado,
    List<Usuario>? residentes,
    String? residenteId,
    String? errorDireccion,
    String? errorResidente,
    String? mensaje,
    bool fijarResidente = false,
    bool limpiarErrores = false,
    bool limpiarMensaje = false,
  }) {
    return EditarViviendaState(
      guardando: guardando ?? this.guardando,
      cargado: cargado ?? this.cargado,
      residentes: residentes ?? this.residentes,
      residenteId: fijarResidente
          ? residenteId
          : residenteId ?? this.residenteId,
      errorDireccion: limpiarErrores
          ? errorDireccion
          : errorDireccion ?? this.errorDireccion,
      errorResidente: limpiarErrores
          ? errorResidente
          : errorResidente ?? this.errorResidente,
      mensaje: limpiarMensaje ? mensaje : mensaje ?? this.mensaje,
    );
  }
}

class EditarViviendaViewModel extends ChangeNotifier {
  EditarViviendaViewModel({
    required EditarVivienda editar,
    required ConsultarUsuarios consultarUsuarios,
    required this.vivienda,
    this.responsable,
  }) : _editar = editar,
       _consultarUsuarios = consultarUsuarios,
       state = EditarViviendaState(residenteId: vivienda.residenteId);

  final EditarVivienda _editar;
  final ConsultarUsuarios _consultarUsuarios;
  final Vivienda vivienda;
  final Usuario? responsable;
  EditarViviendaState state;
  var _consultaIniciada = false;

  bool get cambiaResidente => state.residenteId != vivienda.residenteId;

  Future<void> cargar() async {
    if (_consultaIniciada) {
      return;
    }
    _consultaIniciada = true;
    final residentes = await _consultarUsuarios(
      rol: RolUsuario.residente,
      estado: EstadoCuenta.activo,
    );
    final residenteId =
        residentes.any((usuario) => usuario.id == vivienda.residenteId)
        ? vivienda.residenteId
        : null;
    state = state.copyWith(
      cargado: true,
      residentes: residentes,
      residenteId: residenteId,
      fijarResidente: true,
    );
    notifyListeners();
  }

  void seleccionarResidente(String? residenteId) {
    state = state.copyWith(
      residenteId: residenteId,
      fijarResidente: true,
      errorResidente: null,
      errorDireccion: state.errorDireccion,
      limpiarErrores: true,
    );
    notifyListeners();
  }

  void corregirDireccion() {
    if (state.errorDireccion == null && state.mensaje == null) {
      return;
    }
    state = state.copyWith(
      errorDireccion: null,
      errorResidente: state.errorResidente,
      limpiarErrores: true,
      limpiarMensaje: true,
    );
    notifyListeners();
  }

  Future<bool> guardar(
    String direccion, {
    required bool confirmarCambioResidente,
  }) async {
    if (state.guardando) {
      return false;
    }

    final errorDireccion = ValidacionFormulario.direccion(direccion);
    if (errorDireccion != null) {
      state = state.copyWith(
        errorDireccion: errorDireccion,
        errorResidente: state.errorResidente,
        limpiarErrores: true,
        limpiarMensaje: true,
      );
      notifyListeners();
      return false;
    }

    state = state.copyWith(
      guardando: true,
      limpiarErrores: true,
      limpiarMensaje: true,
    );
    notifyListeners();

    final residente = _residenteSeleccionado();
    final resultado = await _editar(
      id: vivienda.id,
      direccion: direccion,
      residenteId: state.residenteId,
      residenteNombre: residente?.nombre,
      confirmarCambioResidente: confirmarCambioResidente,
      responsable: responsable,
    );

    switch (resultado) {
      case ViviendaActualizada():
        return true;
      case ResidenteNoAsignable():
        state = state.copyWith(
          guardando: false,
          errorResidente: ResidenteNoAsignable.mensaje,
          limpiarErrores: true,
          limpiarMensaje: true,
        );
        notifyListeners();
        return false;
      case DatosEdicionInvalidos():
      case EdicionRequiereConfirmacion():
      case ViviendaEdicionNoEncontrada():
        state = state.copyWith(
          guardando: false,
          errorDireccion: 'No se pudo actualizar la vivienda',
          limpiarErrores: true,
          limpiarMensaje: true,
        );
        notifyListeners();
        return false;
    }
  }

  Usuario? _residenteSeleccionado() {
    for (final residente in state.residentes) {
      if (residente.id == state.residenteId) {
        return residente;
      }
    }
    return null;
  }
}

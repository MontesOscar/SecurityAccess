import 'package:security_access/domain/entities/registro_auditoria.dart';
import 'package:security_access/domain/entities/rol_usuario.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/repositories/auditoria_repository.dart';

class ConsultarAuditoria {
  const ConsultarAuditoria(this._repositorio);

  final AuditoriaRepository _repositorio;

  static const soloAdministrador =
      'Solo un administrador puede consultar la auditoría';

  Future<List<RegistroAuditoria>> call({
    required Usuario solicitante,
    String usuario = '',
    String rol = '',
    String operacion = '',
    String vivienda = '',
    DateTime? desde,
    DateTime? hasta,
  }) async {
    if (solicitante.rol != RolUsuario.administrador) {
      return const [];
    }
    final nombre = usuario.trim().toLowerCase();
    final operacionFiltro = operacion.trim().toLowerCase();
    final viviendaFiltro = vivienda.trim().toLowerCase();
    final registros = await _repositorio.listar();
    final propios = registros.where((registro) {
      if (nombre.isNotEmpty &&
          !registro.usuarioNombre.toLowerCase().contains(nombre)) {
        return false;
      }
      if (rol.isNotEmpty && registro.rol != rol) {
        return false;
      }
      if (operacionFiltro.isNotEmpty &&
          !registro.operacion.toLowerCase().contains(operacionFiltro)) {
        return false;
      }
      if (viviendaFiltro.isNotEmpty &&
          !registro.viviendaNumero.toLowerCase().contains(viviendaFiltro)) {
        return false;
      }
      final dia = DateTime(
        registro.fecha.year,
        registro.fecha.month,
        registro.fecha.day,
      );
      if (desde != null &&
          dia.isBefore(DateTime(desde.year, desde.month, desde.day))) {
        return false;
      }
      if (hasta != null &&
          dia.isAfter(DateTime(hasta.year, hasta.month, hasta.day))) {
        return false;
      }
      return true;
    }).toList();
    propios.sort((a, b) => b.fecha.compareTo(a.fecha));
    return propios;
  }
}

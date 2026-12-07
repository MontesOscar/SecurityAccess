import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/domain/repositories/invitacion_repository.dart';

class ConsultarHistorialVivienda {
  const ConsultarHistorialVivienda(this._repositorio);

  final InvitacionRepository _repositorio;

  Future<List<Visita>> call(String viviendaId) async {
    final visitas = await _repositorio.listarVisitas();
    final propias = visitas
        .where((visita) => visita.viviendaId == viviendaId)
        .toList();
    propias.sort((a, b) => b.fecha.compareTo(a.fecha));
    return propias;
  }
}

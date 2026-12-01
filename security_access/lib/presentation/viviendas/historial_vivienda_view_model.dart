import 'package:flutter/foundation.dart';
import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/domain/usecases/consultar_historial_vivienda.dart';

class HistorialViviendaViewModel extends ChangeNotifier {
  HistorialViviendaViewModel({
    required this._consultar,
    required this.viviendaId,
  });

  final ConsultarHistorialVivienda _consultar;
  final String viviendaId;
  List<Visita> visitas = const [];

  Future<void> cargar() async {
    visitas = await _consultar(viviendaId);
    notifyListeners();
  }
}

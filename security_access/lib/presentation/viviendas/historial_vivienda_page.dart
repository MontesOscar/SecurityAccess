import 'package:flutter/material.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/domain/entities/vivienda.dart';
import 'package:security_access/presentation/comun/fecha_hora.dart';
import 'package:security_access/presentation/viviendas/historial_vivienda_view_model.dart';

class HistorialViviendaPage extends StatefulWidget {
  const HistorialViviendaPage({required this.vivienda, super.key});

  final Vivienda vivienda;

  @override
  State<HistorialViviendaPage> createState() => _HistorialViviendaPageState();
}

class _HistorialViviendaPageState extends State<HistorialViviendaPage> {
  HistorialViviendaViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel != null) {
      return;
    }
    _viewModel = HistorialViviendaViewModel(
      consultar: DependenciasApp.of(context).consultarHistorialVivienda,
      viviendaId: widget.vivienda.id,
    );
    _viewModel!.cargar();
  }

  @override
  void dispose() {
    _viewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel!;
    return Scaffold(
      key: const Key('pagina-historial-vivienda'),
      appBar: AppBar(title: Text('Historial ${widget.vivienda.numero}')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final visitas = viewModel.visitas;
          if (visitas.isEmpty) {
            return const Center(child: Text('Aún no hay visitas registradas.'));
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              for (final visita in visitas) _TarjetaVisita(visita: visita),
            ],
          );
        },
      ),
    );
  }
}

class _TarjetaVisita extends StatelessWidget {
  const _TarjetaVisita({required this.visita});

  final Visita visita;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('visita-vivienda-${visita.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              visita.nombreVisitante,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              formatearFecha(visita.fecha),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(visita.estado.etiqueta),
          ],
        ),
      ),
    );
  }
}

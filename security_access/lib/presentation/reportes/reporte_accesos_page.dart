import 'package:flutter/material.dart';
import 'package:security_access/presentation/comun/campos_fecha_hora.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/domain/entities/estado_visita.dart';
import 'package:security_access/domain/entities/fila_reporte_acceso.dart';
import 'package:security_access/domain/usecases/consultar_reporte_accesos.dart';
import 'package:security_access/domain/usecases/exportar_reporte_csv.dart';
import 'package:security_access/presentation/comun/fecha_hora.dart';
import 'package:security_access/presentation/comun/mostrar_aviso.dart';
import 'package:security_access/presentation/reportes/descargar_csv.dart';

class ReporteAccesosPage extends StatefulWidget {
  const ReporteAccesosPage({super.key});

  @override
  State<ReporteAccesosPage> createState() => _ReporteAccesosPageState();
}

class _ReporteAccesosPageState extends State<ReporteAccesosPage> {
  final _vivienda = TextEditingController();
  final _desde = TextEditingController();
  final _hasta = TextEditingController();
  String? _estado;
  var _inicio = false;
  var _filas = const <FilaReporteAcceso>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicio) {
      return;
    }
    _inicio = true;
    _cargar();
  }

  @override
  void dispose() {
    _vivienda.dispose();
    _desde.dispose();
    _hasta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('pagina-reporte'),
      appBar: AppBar(title: const Text('Reporte de accesos')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            key: const Key('campo-vivienda-reporte'),
            controller: _vivienda,
            decoration: const InputDecoration(labelText: 'Vivienda'),
          ),
          const SizedBox(height: 12),
          CampoFecha(
            key: const Key('campo-desde-reporte'),
            controller: _desde,
            etiqueta: 'Desde',
            borrable: true,
          ),
          const SizedBox(height: 12),
          CampoFecha(
            key: const Key('campo-hasta-reporte'),
            controller: _hasta,
            etiqueta: 'Hasta',
            borrable: true,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            key: ValueKey('estado-${_estado ?? 'todos'}'),
            initialValue: _estado,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Estado'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Todos')),
              DropdownMenuItem(
                value: EstadoVisita.dentro.etiqueta,
                child: Text(EstadoVisita.dentro.etiqueta),
              ),
              DropdownMenuItem(
                value: EstadoVisita.completada.etiqueta,
                child: Text(EstadoVisita.completada.etiqueta),
              ),
              const DropdownMenuItem(
                value: ConsultarReporteAccesos.estadoRechazado,
                child: Text(ConsultarReporteAccesos.estadoRechazado),
              ),
            ],
            onChanged: (valor) => setState(() => _estado = valor),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('boton-filtrar-reporte'),
            onPressed: _cargar,
            child: const Text('Filtrar'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            key: const Key('boton-exportar-csv'),
            onPressed: _exportar,
            child: const Text('Exportar CSV'),
          ),
          const SizedBox(height: 16),
          if (_filas.isEmpty)
            const Text('No hay accesos para mostrar.')
          else
            for (final fila in _filas) _TarjetaReporte(fila: fila),
        ],
      ),
    );
  }

  Future<void> _cargar() async {
    final desde = _fecha(_desde.text);
    final hasta = _fecha(_hasta.text);
    if ((_desde.text.trim().isNotEmpty && desde == null) ||
        (_hasta.text.trim().isNotEmpty && hasta == null)) {
      if (mounted) {
        mostrarAviso(context, 'La fecha no es válida');
      }
      return;
    }
    final filas = await DependenciasApp.of(context).consultarReporteAccesos(
      desde: desde,
      hasta: hasta,
      vivienda: _vivienda.text,
      estado: _estado,
    );
    if (!mounted) {
      return;
    }
    setState(() => _filas = filas);
  }

  Future<void> _exportar() async {
    final desde = _fecha(_desde.text);
    final hasta = _fecha(_hasta.text);
    if ((_desde.text.trim().isNotEmpty && desde == null) ||
        (_hasta.text.trim().isNotEmpty && hasta == null)) {
      if (mounted) {
        mostrarAviso(context, 'La fecha no es válida');
      }
      return;
    }
    final administrador = DependenciasApp.of(context).session.usuario;
    if (administrador == null) {
      return;
    }
    final resultado = await DependenciasApp.of(context).exportarReporteCsv(
      administrador: administrador,
      desde: desde,
      hasta: hasta,
      vivienda: _vivienda.text,
      estado: _estado,
    );
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case ExportacionLista(:final nombre, :final contenido):
        try {
          await descargarCsv(nombre: nombre, contenido: contenido);
        } on Exception {
          if (mounted) {
            mostrarAviso(context, 'No se pudo descargar el reporte');
          }
          return;
        }
        if (mounted) {
          mostrarAviso(context, ExportacionLista.mensaje);
        }
      case ExportacionVacia():
        mostrarAviso(context, ExportacionVacia.mensaje);
      case ExportacionNoAutorizada():
        mostrarAviso(
          context,
          'Solo un administrador puede exportar el reporte',
        );
    }
  }

  DateTime? _fecha(String texto) {
    if (texto.trim().isEmpty) {
      return null;
    }
    return leerFecha(texto);
  }
}

class _TarjetaReporte extends StatelessWidget {
  const _TarjetaReporte({required this.fila});

  final FilaReporteAcceso fila;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final entrada = fila.entrada == null
        ? 'Sin entrada'
        : formatearFechaHora(fila.entrada!);
    final salida = fila.salida == null
        ? 'Sin salida'
        : formatearFechaHora(fila.salida!);
    return Card(
      key: Key('fila-reporte-${fila.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${fila.visitante} · Vivienda ${fila.viviendaNumero}',
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Entrada: $entrada\nSalida: $salida\n'
              'Guardia: ${fila.guardia}\n'
              '${fila.identificacion.isEmpty ? '' : 'Identificación: ${fila.identificacion}\n'}'
              'Estado: ${fila.estado}',
              style: tema.textTheme.bodySmall,
            ),
            if (fila.sinSalida) ...[
              const SizedBox(height: 8),
              Text(
                'Sin salida',
                key: Key('marca-sin-salida-${fila.id}'),
                style: tema.textTheme.labelLarge?.copyWith(
                  color: tema.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

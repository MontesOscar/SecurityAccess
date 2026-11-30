import 'package:security_access/domain/entities/fila_reporte_acceso.dart';
import 'package:security_access/domain/entities/rol_usuario.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/usecases/consultar_reporte_accesos.dart';
import 'package:security_access/domain/usecases/registrar_auditoria.dart';

sealed class ResultadoExportarReporte {
  const ResultadoExportarReporte();
}

class ExportacionLista extends ResultadoExportarReporte {
  const ExportacionLista({required this.nombre, required this.contenido});

  static const mensaje = 'Se descargó el reporte';

  final String nombre;
  final String contenido;
}

class ExportacionVacia extends ResultadoExportarReporte {
  const ExportacionVacia();

  static const mensaje = 'No hay datos para exportar';
}

class ExportacionNoAutorizada extends ResultadoExportarReporte {
  const ExportacionNoAutorizada();
}

class ExportarReporteCsv {
  const ExportarReporteCsv(this._consultar, this._auditoria);

  final ConsultarReporteAccesos _consultar;
  final RegistrarAuditoria? _auditoria;

  static const operacion = 'Exportar reporte';

  Future<ResultadoExportarReporte> call({
    required Usuario administrador,
    DateTime? desde,
    DateTime? hasta,
    String vivienda = '',
    String? estado,
  }) async {
    if (administrador.rol != RolUsuario.administrador) {
      return const ExportacionNoAutorizada();
    }
    final filas = await _consultar(
      desde: desde,
      hasta: hasta,
      vivienda: vivienda,
      estado: estado,
    );
    if (filas.isEmpty) {
      await _auditoria?.anotar(
        usuario: administrador,
        operacion: operacion,
        vivienda: vivienda,
        resultado: ExportacionVacia.mensaje,
      );
      return const ExportacionVacia();
    }
    final contenido = _csv(filas);
    await _auditoria?.anotar(
      usuario: administrador,
      operacion: operacion,
      vivienda: vivienda,
      resultado: RegistrarAuditoria.correcto,
    );
    return ExportacionLista(
      nombre: 'reporte-accesos.csv',
      contenido: contenido,
    );
  }

  String _csv(List<FilaReporteAcceso> filas) {
    final lineas = <String>[
      'Visitante,Vivienda,Entrada,Salida,Guardia,Identificacion,Estado',
      for (final fila in filas)
        [
          fila.visitante,
          fila.viviendaNumero,
          fila.entrada == null ? '' : _fecha(fila.entrada!),
          fila.salida == null ? '' : _fecha(fila.salida!),
          fila.guardia,
          fila.identificacion,
          fila.estado,
        ].map(_celda).join(','),
    ];
    return lineas.join('\n');
  }

  String _celda(String valor) {
    final limpio = valor.replaceAll('"', '""');
    return '"$limpio"';
  }

  String _fecha(DateTime valor) {
    final dia = valor.day.toString().padLeft(2, '0');
    final mes = valor.month.toString().padLeft(2, '0');
    final hora = valor.hour.toString().padLeft(2, '0');
    final minuto = valor.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${valor.year} $hora:$minuto';
  }
}

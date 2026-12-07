import 'package:flutter/material.dart';
import 'package:security_access/presentation/comun/fecha_hora.dart';

/// Campo de fecha que abre el calendario al tocarlo. El texto sigue en
/// formato dd/MM/aaaa para que los view models lo lean igual que antes.
class CampoFecha extends StatelessWidget {
  const CampoFecha({
    required this.controller,
    required this.etiqueta,
    this.errorText,
    this.onChanged,
    this.primera,
    this.ultima,
    this.borrable = false,
    super.key,
  });

  final TextEditingController controller;
  final String etiqueta;
  final String? errorText;
  final VoidCallback? onChanged;
  final DateTime? primera;
  final DateTime? ultima;

  /// Para filtros opcionales: muestra una ✕ para quitar la fecha.
  final bool borrable;

  @override
  Widget build(BuildContext context) {
    return _CampoSelector(
      controller: controller,
      etiqueta: etiqueta,
      errorText: errorText,
      icono: Icons.calendar_today_outlined,
      borrable: borrable,
      onChanged: onChanged,
      elegir: () async {
        final hoy = DateTime.now();
        final desde = primera ?? DateTime(hoy.year - 5);
        final hasta = ultima ?? DateTime(hoy.year + 5, 12, 31);
        var inicial = leerFecha(controller.text) ?? hoy;
        if (inicial.isBefore(desde)) inicial = desde;
        if (inicial.isAfter(hasta)) inicial = hasta;
        final elegida = await showDatePicker(
          context: context,
          initialDate: inicial,
          firstDate: desde,
          lastDate: hasta,
          helpText: etiqueta.replaceAll(' *', ''),
        );
        return elegida == null ? null : formatearFecha(elegida);
      },
    );
  }
}

/// Campo de hora que abre el reloj (24 h) al tocarlo. Formato HH:mm.
class CampoHora extends StatelessWidget {
  const CampoHora({
    required this.controller,
    required this.etiqueta,
    this.errorText,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String etiqueta;
  final String? errorText;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return _CampoSelector(
      controller: controller,
      etiqueta: etiqueta,
      errorText: errorText,
      icono: Icons.schedule_outlined,
      borrable: false,
      onChanged: onChanged,
      elegir: () async {
        final actual = combinarFechaHora('01/01/2000', controller.text);
        final elegida = await showTimePicker(
          context: context,
          initialTime: actual == null
              ? TimeOfDay.now()
              : TimeOfDay.fromDateTime(actual),
          helpText: etiqueta.replaceAll(' *', ''),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child!,
          ),
        );
        if (elegida == null) {
          return null;
        }
        return formatearHora(
          DateTime(2000, 1, 1, elegida.hour, elegida.minute),
        );
      },
    );
  }
}

class _CampoSelector extends StatelessWidget {
  const _CampoSelector({
    required this.controller,
    required this.etiqueta,
    required this.errorText,
    required this.icono,
    required this.borrable,
    required this.onChanged,
    required this.elegir,
  });

  final TextEditingController controller;
  final String etiqueta;
  final String? errorText;
  final IconData icono;
  final bool borrable;
  final VoidCallback? onChanged;
  final Future<String?> Function() elegir;

  Future<void> _abrir() async {
    final valor = await elegir();
    if (valor == null) {
      return;
    }
    controller.text = valor;
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, valor, _) {
        final conValor = valor.text.isNotEmpty;
        return TextField(
          controller: controller,
          readOnly: true,
          showCursor: false,
          onTap: _abrir,
          decoration: InputDecoration(
            labelText: etiqueta,
            hintText: 'Toca para elegir',
            errorText: errorText,
            prefixIcon: Icon(icono),
            suffixIcon: borrable && conValor
                ? IconButton(
                    tooltip: 'Quitar',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      controller.clear();
                      onChanged?.call();
                    },
                  )
                : null,
          ),
        );
      },
    );
  }
}

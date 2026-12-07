import 'package:flutter/material.dart';
import 'package:security_access/domain/entities/usuario.dart';

class FormularioVivienda extends StatelessWidget {
  const FormularioVivienda({
    required this.numero,
    required this.direccion,
    required this.residente,
    required this.numeroBloqueado,
    required this.guardando,
    required this.textoBoton,
    required this.onGuardar,
    this.errorNumero,
    this.errorDireccion,
    this.errorResidente,
    this.alCambiarNumero,
    this.alCambiarDireccion,
    this.residentes,
    this.residenteId,
    this.onResidente,
    super.key,
  });

  final TextEditingController numero;
  final TextEditingController direccion;
  final TextEditingController residente;
  final bool numeroBloqueado;
  final bool guardando;
  final String textoBoton;
  final VoidCallback onGuardar;
  final String? errorNumero;
  final String? errorDireccion;
  final String? errorResidente;
  final VoidCallback? alCambiarNumero;
  final VoidCallback? alCambiarDireccion;
  final List<Usuario>? residentes;
  final String? residenteId;
  final ValueChanged<String?>? onResidente;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('campo-numero'),
          controller: numero,
          enabled: !numeroBloqueado,
          textInputAction: TextInputAction.next,
          onChanged: (_) => alCambiarNumero?.call(),
          decoration: InputDecoration(
            labelText: 'Número de vivienda *',
            errorText: errorNumero,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('campo-direccion'),
          controller: direccion,
          textInputAction: TextInputAction.done,
          onChanged: (_) => alCambiarDireccion?.call(),
          onSubmitted: (_) => onGuardar(),
          decoration: InputDecoration(
            labelText: 'Dirección o referencia *',
            errorText: errorDireccion,
          ),
        ),
        const SizedBox(height: 16),
        if (residentes == null)
          TextField(
            key: const Key('campo-residente'),
            controller: residente,
            enabled: false,
            decoration: const InputDecoration(
              labelText: 'Residente asignado',
              helperText:
                  'El residente se asigna al crear o editar el usuario.',
            ),
          )
        else
          KeyedSubtree(
            key: const Key('selector-residente'),
            child: DropdownButtonFormField<String>(
              key: ValueKey(
                'selector-residente-${residentes!.length}-${residenteId ?? ''}',
              ),
              initialValue:
                  residentes!.any((usuario) => usuario.id == residenteId)
                  ? residenteId
                  : '',
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Residente asignado',
                errorText: errorResidente,
              ),
              items: [
                const DropdownMenuItem(value: '', child: Text('Sin residente')),
                for (final usuario in residentes!)
                  DropdownMenuItem(
                    key: Key('residente-${usuario.id}'),
                    value: usuario.id,
                    child: Text(usuario.nombre),
                  ),
              ],
              onChanged: guardando
                  ? null
                  : (valor) => onResidente?.call(
                      valor == null || valor.isEmpty ? null : valor,
                    ),
            ),
          ),
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('boton-guardar-vivienda'),
          onPressed: guardando ? null : onGuardar,
          child: Text(textoBoton),
        ),
      ],
    );
  }
}

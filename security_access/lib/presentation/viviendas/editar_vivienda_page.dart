import 'package:flutter/material.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/domain/entities/vivienda.dart';
import 'package:security_access/presentation/viviendas/editar_vivienda_view_model.dart';
import 'package:security_access/presentation/viviendas/formulario_vivienda.dart';

class EditarViviendaPage extends StatefulWidget {
  const EditarViviendaPage({required this.vivienda, super.key});

  final Vivienda vivienda;

  static const mensajeExito = 'Vivienda actualizada correctamente';

  @override
  State<EditarViviendaPage> createState() => _EditarViviendaPageState();
}

class _EditarViviendaPageState extends State<EditarViviendaPage> {
  late final TextEditingController _numero = TextEditingController(
    text: widget.vivienda.numero,
  );
  late final TextEditingController _direccion = TextEditingController(
    text: widget.vivienda.direccion,
  );
  late final TextEditingController _residente = TextEditingController(
    text: widget.vivienda.residenteNombre ?? 'Sin residente',
  );
  EditarViviendaViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel != null) {
      return;
    }
    final dependencias = DependenciasApp.of(context);
    _viewModel = EditarViviendaViewModel(
      editar: dependencias.editarVivienda,
      consultarUsuarios: dependencias.consultarUsuarios,
      vivienda: widget.vivienda,
      responsable: dependencias.session.usuario,
    );
    _viewModel!.cargar();
  }

  @override
  void dispose() {
    _numero.dispose();
    _direccion.dispose();
    _residente.dispose();
    _viewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel!;
    return Scaffold(
      appBar: AppBar(title: const Text('Editar vivienda')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final estado = viewModel.state;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: FormularioVivienda(
                numero: _numero,
                direccion: _direccion,
                residente: _residente,
                numeroBloqueado: true,
                guardando: estado.guardando,
                textoBoton: 'Guardar cambios',
                errorDireccion: estado.errorDireccion,
                errorResidente: estado.errorResidente,
                alCambiarDireccion: viewModel.corregirDireccion,
                residentes: estado.cargado ? estado.residentes : null,
                residenteId: estado.residenteId,
                onResidente: viewModel.seleccionarResidente,
                onGuardar: _guardar,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final viewModel = _viewModel!;
    var confirmar = false;
    if (viewModel.cambiaResidente) {
      final acepta = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Confirmar cambio'),
            content: const Text(
              'La vivienda anterior del nuevo residente quedará Disponible y el residente anterior perderá el acceso a esta vivienda.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                key: const Key('confirmar-cambio-residente'),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Confirmar'),
              ),
            ],
          );
        },
      );
      if (acepta != true || !mounted) {
        return;
      }
      confirmar = true;
    }

    final actualizada = await viewModel.guardar(
      _direccion.text,
      confirmarCambioResidente: confirmar,
    );
    if (!actualizada || !mounted) {
      return;
    }
    Navigator.of(context).pop(EditarViviendaPage.mensajeExito);
  }
}

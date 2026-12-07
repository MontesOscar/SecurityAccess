import 'package:flutter/material.dart';
import 'package:security_access/presentation/comun/campos_fecha_hora.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/domain/entities/registro_auditoria.dart';
import 'package:security_access/presentation/comun/fecha_hora.dart';
import 'package:security_access/domain/falla_red.dart';
import 'package:security_access/presentation/comun/mensaje_falla_red.dart';
import 'package:security_access/presentation/comun/mostrar_aviso.dart';

class AuditoriaPage extends StatefulWidget {
  const AuditoriaPage({super.key});

  @override
  State<AuditoriaPage> createState() => _AuditoriaPageState();
}

class _AuditoriaPageState extends State<AuditoriaPage> {
  final _usuario = TextEditingController();
  final _operacion = TextEditingController();
  final _vivienda = TextEditingController();
  final _desde = TextEditingController();
  final _hasta = TextEditingController();
  String? _rol;
  var _inicio = false;
  var _registros = const <RegistroAuditoria>[];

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
    _usuario.dispose();
    _operacion.dispose();
    _vivienda.dispose();
    _desde.dispose();
    _hasta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('pagina-auditoria'),
      appBar: AppBar(title: const Text('Auditoría')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            key: const Key('campo-usuario-auditoria'),
            controller: _usuario,
            decoration: const InputDecoration(labelText: 'Usuario'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            key: ValueKey('rol-auditoria-${_rol ?? 'todos'}'),
            initialValue: _rol,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Rol'),
            items: const [
              DropdownMenuItem(value: null, child: Text('Todos')),
              DropdownMenuItem(
                value: 'Administrador',
                child: Text('Administrador'),
              ),
              DropdownMenuItem(value: 'Residente', child: Text('Residente')),
              DropdownMenuItem(value: 'Guardia', child: Text('Guardia')),
            ],
            onChanged: (valor) => setState(() => _rol = valor),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('campo-operacion-auditoria'),
            controller: _operacion,
            decoration: const InputDecoration(labelText: 'Operación'),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('campo-vivienda-auditoria'),
            controller: _vivienda,
            decoration: const InputDecoration(labelText: 'Vivienda'),
          ),
          const SizedBox(height: 12),
          CampoFecha(
            key: const Key('campo-desde-auditoria'),
            controller: _desde,
            etiqueta: 'Desde',
            borrable: true,
          ),
          const SizedBox(height: 12),
          CampoFecha(
            key: const Key('campo-hasta-auditoria'),
            controller: _hasta,
            etiqueta: 'Hasta',
            borrable: true,
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('boton-filtrar-auditoria'),
            onPressed: _cargar,
            child: const Text('Filtrar'),
          ),
          const SizedBox(height: 16),
          if (_registros.isEmpty)
            const Text('No hay registros de auditoría.')
          else
            for (final registro in _registros) _TarjetaAuditoria(registro),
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
    final solicitante = DependenciasApp.of(context).session.usuario;
    if (solicitante == null) {
      return;
    }
    final List<RegistroAuditoria> registros;
    try {
      registros = await DependenciasApp.of(context).consultarAuditoria(
        solicitante: solicitante,
        usuario: _usuario.text,
        rol: _rol ?? '',
        operacion: _operacion.text,
        vivienda: _vivienda.text,
        desde: desde,
        hasta: hasta,
      );
    } on FallaRed catch (falla) {
      // Antes el error se perdía y la pantalla solo decía que no había registros.
      if (mounted) {
        mostrarAviso(context, mensajePara(falla));
      }
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _registros = registros);
  }

  DateTime? _fecha(String texto) {
    if (texto.trim().isEmpty) {
      return null;
    }
    return leerFecha(texto);
  }
}

class _TarjetaAuditoria extends StatelessWidget {
  const _TarjetaAuditoria(this.registro);

  final RegistroAuditoria registro;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('fila-auditoria-${registro.id}'),
      child: ListTile(
        title: Text('${registro.operacion} · ${registro.resultado}'),
        subtitle: Text(
          '${registro.usuarioNombre.isEmpty ? 'Sin correo' : registro.usuarioNombre}'
          ' · ${registro.rol.isEmpty ? 'Usuario desconocido' : registro.rol}\n'
          '${formatearFecha(registro.fecha)} ${formatearHora(registro.fecha)}'
          '${registro.viviendaNumero.isEmpty ? '' : '\nVivienda ${registro.viviendaNumero}'}',
        ),
        isThreeLine: true,
      ),
    );
  }
}

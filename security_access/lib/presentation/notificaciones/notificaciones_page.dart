import 'package:flutter/material.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/domain/entities/notificacion.dart';
import 'package:security_access/domain/entities/tipo_notificacion.dart';
import 'package:security_access/presentation/comun/tema_app.dart';

class NotificacionesPage extends StatefulWidget {
  const NotificacionesPage({super.key});

  @override
  State<NotificacionesPage> createState() => _NotificacionesPageState();
}

class _NotificacionesPageState extends State<NotificacionesPage> {
  Future<List<Notificacion>>? _avisos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_avisos != null) {
      return;
    }
    final dependencias = DependenciasApp.of(context);
    final residente = dependencias.session.usuario;
    _avisos = residente == null
        ? Future.value(const <Notificacion>[])
        : dependencias.consultarNotificaciones(residente);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('pagina-notificaciones'),
      appBar: AppBar(title: const Text('Notificaciones')),
      body: FutureBuilder<List<Notificacion>>(
        future: _avisos ?? Future.value(const <Notificacion>[]),
        builder: (context, snapshot) {
          final avisos = snapshot.data ?? const <Notificacion>[];
          if (avisos.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Aún no hay notificaciones.'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              for (final aviso in avisos)
                Card(
                  key: Key('notificacion-${aviso.id}'),
                  child: ListTile(
                    leading: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fondoMarca,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(_icono(aviso.tipo), size: 20, color: marca),
                      ),
                    ),
                    title: Text(aviso.tipo.etiqueta),
                    subtitle: Text(aviso.texto),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

IconData _icono(TipoNotificacion tipo) {
  return switch (tipo) {
    TipoNotificacion.entrada => Icons.login_outlined,
    TipoNotificacion.salida => Icons.logout_outlined,
    TipoNotificacion.rechazo => Icons.block_outlined,
  };
}

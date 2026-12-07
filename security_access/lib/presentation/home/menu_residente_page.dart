import 'package:flutter/material.dart';
import 'package:security_access/presentation/home/menu_rol_page.dart';
import 'package:security_access/presentation/notificaciones/notificaciones_page.dart';
import 'package:security_access/presentation/invitaciones/historial_visitas_page.dart';
import 'package:security_access/presentation/invitaciones/invitaciones_page.dart';

class MenuResidentePage extends StatelessWidget {
  const MenuResidentePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuRolPage(
      key: const Key('menu-residente'),
      acciones: [
        MenuAccion(
          key: const Key('abrir-invitaciones'),
          etiqueta: 'Invitaciones',
          detalle: 'Crea y comparte el código QR',
          icono: Icons.qr_code_2_outlined,
          alPresionar: (context) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const InvitacionesPage(),
              ),
            );
          },
        ),
        MenuAccion(
          key: const Key('abrir-historial'),
          etiqueta: 'Historial de visitas',
          detalle: 'Accesos de tu vivienda',
          icono: Icons.history_outlined,
          alPresionar: (context) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const HistorialVisitasPage(),
              ),
            );
          },
        ),
        MenuAccion(
          key: const Key('abrir-notificaciones'),
          etiqueta: 'Notificaciones',
          detalle: 'Avisos de entrada y salida',
          icono: Icons.notifications_outlined,
          alPresionar: (context) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const NotificacionesPage(),
              ),
            );
          },
        ),
      ],
    );
  }
}

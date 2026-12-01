import 'package:flutter/material.dart';
import 'package:security_access/presentation/entrada/registrar_entrada_page.dart';
import 'package:security_access/presentation/home/menu_rol_page.dart';
import 'package:security_access/presentation/salida/registrar_salida_page.dart';
import 'package:security_access/presentation/salida/visitas_dentro_page.dart';

class MenuGuardiaPage extends StatelessWidget {
  const MenuGuardiaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuRolPage(
      key: const Key('menu-guardia'),
      acciones: [
        MenuAccion(
          key: const Key('abrir-registrar-entrada'),
          etiqueta: 'Registrar entrada',
          detalle: 'Lee el código del visitante',
          icono: Icons.login_outlined,
          alPresionar: (context) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const RegistrarEntradaPage(),
              ),
            );
          },
        ),
        MenuAccion(
          key: const Key('abrir-registrar-salida'),
          etiqueta: 'Registrar salida',
          detalle: 'Cierra la visita con el QR',
          icono: Icons.logout_outlined,
          alPresionar: (context) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const RegistrarSalidaPage(),
              ),
            );
          },
        ),
        MenuAccion(
          key: const Key('abrir-visitas-dentro'),
          etiqueta: 'Visitas dentro',
          detalle: 'Quienes aún no han salido',
          icono: Icons.groups_outlined,
          alPresionar: (context) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const VisitasDentroPage(),
              ),
            );
          },
        ),
      ],
    );
  }
}

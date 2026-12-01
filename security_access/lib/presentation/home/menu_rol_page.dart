import 'package:flutter/material.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/presentation/login/cambiar_contrasena_page.dart';

class MenuAccion {
  const MenuAccion({
    required this.etiqueta,
    required this.icono,
    required this.alPresionar,
    this.detalle = '',
    this.key,
  });

  final String etiqueta;
  final String detalle;
  final IconData icono;
  final void Function(BuildContext context) alPresionar;
  final Key? key;
}

class MenuRolPage extends StatelessWidget {
  const MenuRolPage({required this.acciones, super.key});

  final List<MenuAccion> acciones;

  @override
  Widget build(BuildContext context) {
    final dependencias = DependenciasApp.of(context);
    final usuario = dependencias.session.usuario;
    final tema = Theme.of(context);
    final nombre = usuario == null
        ? ''
        : usuario.nombre.trim().split(RegExp(r'\s+')).first;
    final saludo = nombre.isEmpty ? 'Hola' : 'Hola, $nombre';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF14364D),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0x1FFFFFFF),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.shield_outlined,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Security Access',
                          style: tema.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          key: const Key('menu-usuario'),
                          tooltip: 'Tu cuenta',
                          onPressed: () => _abrirCuenta(context, dependencias),
                          icon: const Icon(
                            Icons.person_outline,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            saludo,
                            key: const Key('mensaje-bienvenida'),
                            style: tema.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (usuario != null) ...[
                            const SizedBox(height: 8),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0x1AFFFFFF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                child: Text(
                                  '${usuario.rol.etiqueta} · ${usuario.correo}',
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFFD7E2EA),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (acciones.isNotEmpty) ...[
              const SizedBox(height: 20),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1414364D),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    for (
                      var indice = 0;
                      indice < acciones.length;
                      indice++
                    ) ...[
                      if (indice > 0)
                        const Divider(height: 1, thickness: 1, indent: 72),
                      _FilaMenu(accion: acciones[indice]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _abrirCuenta(
    BuildContext context,
    Dependencias dependencias,
  ) async {
    final tema = Theme.of(context);
    final opcion = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4E9EE),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const SizedBox(width: 36, height: 4),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Tu cuenta', style: tema.textTheme.titleMedium),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Cambiar contraseña'),
                  onTap: () => Navigator.of(context).pop('contrasena'),
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Cerrar sesión'),
                  onTap: () => Navigator.of(context).pop('cerrar'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!context.mounted || opcion == null) {
      return;
    }
    if (opcion == 'cerrar') {
      await _cerrarSesion(dependencias);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const CambiarContrasenaPage(),
      ),
    );
  }

  Future<void> _cerrarSesion(Dependencias dependencias) async {
    dependencias.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    await dependencias.session.cerrar(dependencias.cerrarSesion);
  }
}

class _FilaMenu extends StatelessWidget {
  const _FilaMenu({required this.accion});

  final MenuAccion accion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return InkWell(
      key: accion.key,
      onTap: () => accion.alPresionar(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9FB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE4E9EE)),
              ),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  accion.icono,
                  size: 20,
                  color: const Color(0xFF14364D),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(accion.etiqueta, style: tema.textTheme.titleMedium),
                  if (accion.detalle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(accion.detalle, style: tema.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFB7C0C8), size: 18),
          ],
        ),
      ),
    );
  }
}

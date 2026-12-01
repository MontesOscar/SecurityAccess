import 'package:flutter/material.dart';
import 'package:security_access/app/dependencias_app.dart';
import 'package:security_access/presentation/comun/tema_app.dart';
import 'package:security_access/presentation/login/login_view_model.dart';
import 'package:security_access/presentation/login/recuperar_contrasena_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _contrasenaFocus = FocusNode();
  LoginViewModel? _viewModel;
  var _ocultarContrasena = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel ??= LoginViewModel(
      iniciarSesion: DependenciasApp.of(context).iniciarSesion,
      alIngresar: DependenciasApp.of(context).session.iniciar,
    );
  }

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    _contrasenaFocus.dispose();
    _viewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel!;
    final cuentasDemo = DependenciasApp.of(context).cuentasDemo;
    final tema = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 56, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListenableBuilder(
                listenable: viewModel,
                builder: (context, _) {
                  final estado = viewModel.state;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: marca,
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                          ),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: Icon(
                              Icons.shield_outlined,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Security Access',
                        style: tema.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Control de accesos de la residencial',
                        style: tema.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 32),
                      TextField(
                        key: const Key('campo-correo'),
                        controller: _correo,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        onChanged: (_) => _viewModel?.corregirCorreo(),
                        decoration: InputDecoration(
                          labelText: 'Correo electrónico *',
                          errorText: estado.errorCorreo,
                          prefixIcon: const Icon(Icons.mail_outline),
                        ),
                      ),
                      const SizedBox(height: 16),
                      KeyedSubtree(
                        key: ValueKey(_ocultarContrasena),
                        child: TextField(
                          key: const Key('campo-contrasena'),
                          controller: _contrasena,
                          focusNode: _contrasenaFocus,
                          obscureText: _ocultarContrasena,
                          enableSuggestions: false,
                          autocorrect: false,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onChanged: (_) => _viewModel?.corregirContrasena(),
                          onSubmitted: (_) => _enviar(),
                          decoration: InputDecoration(
                            labelText: 'Contraseña *',
                            errorText: estado.errorContrasena,
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              key: const Key('boton-ver-contrasena'),
                              tooltip: _ocultarContrasena
                                  ? 'Mostrar contraseña'
                                  : 'Ocultar contraseña',
                              onPressed: _alternarContrasena,
                              icon: Icon(
                                _ocultarContrasena
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (estado.mensaje != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          estado.mensaje!,
                          key: const Key('mensaje-acceso'),
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const Key('boton-iniciar-sesion'),
                        onPressed: estado.cargando ? null : _enviar,
                        child: estado.cargando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Iniciar sesión'),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          key: const Key('enlace-recuperar-contrasena'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) =>
                                    const RecuperarContrasenaPage(),
                              ),
                            );
                          },
                          child: const Text('Recuperar contraseña'),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Cuentas de demostración',
                        style: tema.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: lineaSuave),
                        ),
                        child: Column(
                          children: [
                            for (
                              var indice = 0;
                              indice < cuentasDemo.length;
                              indice++
                            ) ...[
                              if (indice > 0)
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cuentasDemo[indice].nombre,
                                      style: tema.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${cuentasDemo[indice].detalle}\n'
                                      '${cuentasDemo[indice].correo} · '
                                      '${cuentasDemo[indice].contrasena}',
                                      style: tema.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _alternarContrasena() {
    final seleccion = _contrasena.selection;
    setState(() => _ocultarContrasena = !_ocultarContrasena);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _contrasenaFocus.requestFocus();
      _contrasena.selection = seleccion;
    });
  }

  void _enviar() {
    _viewModel?.enviar(correo: _correo.text, contrasena: _contrasena.text);
  }
}

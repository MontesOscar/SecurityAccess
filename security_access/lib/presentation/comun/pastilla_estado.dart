import 'package:flutter/material.dart';
import 'package:security_access/presentation/comun/tema_app.dart';

enum TonoEstado { positivo, marca, neutro, alerta }

class PastillaEstado extends StatelessWidget {
  const PastillaEstado({
    required this.texto,
    required this.tono,
    this.textoKey,
    super.key,
  });

  final String texto;
  final TonoEstado tono;
  final Key? textoKey;

  @override
  Widget build(BuildContext context) {
    final (fondo, color) = switch (tono) {
      TonoEstado.positivo => (fondoVerde, verdeEstado),
      TonoEstado.marca => (fondoMarca, marca),
      TonoEstado.neutro => (fondoNeutro, textoSecundario),
      TonoEstado.alerta => (fondoAmbar, ambarEstado),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          texto,
          key: textoKey,
          style: TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

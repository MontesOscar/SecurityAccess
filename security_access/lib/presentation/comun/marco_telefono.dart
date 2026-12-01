import 'package:flutter/material.dart';

class MarcoTelefono extends StatelessWidget {
  const MarcoTelefono({required this.child, super.key});

  final Widget child;

  static const ancho = 430.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < ancho + 80) {
          return child;
        }
        return ColoredBox(
          color: const Color(0xFFECECEE),
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFE1E1E4)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(27),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: ancho),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

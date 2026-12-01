class CodigoRecuperacionGuardado {
  const CodigoRecuperacionGuardado({required this.correo, required this.vence});

  final String correo;
  final DateTime vence;
}

abstract class CodigosRecuperacionRepository {
  Future<void> guardar({
    required String codigo,
    required String correo,
    required DateTime vence,
  });

  Future<CodigoRecuperacionGuardado?> buscar(String codigo);

  Future<void> consumir(String codigo);
}

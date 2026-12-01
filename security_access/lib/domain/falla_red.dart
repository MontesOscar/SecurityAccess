sealed class FallaRed {
  const FallaRed();
}

class SinConexion extends FallaRed {
  const SinConexion();
}

class TiempoAgotado extends FallaRed {
  const TiempoAgotado();
}

class ErrorDelServidor extends FallaRed {
  const ErrorDelServidor(this.codigo);

  final int codigo;
}

class PeticionRechazada extends FallaRed {
  const PeticionRechazada(this.codigo);

  final int codigo;
}

class RespuestaInvalida extends FallaRed {
  const RespuestaInvalida();
}

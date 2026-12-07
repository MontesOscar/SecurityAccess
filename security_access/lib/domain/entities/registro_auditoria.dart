class RegistroAuditoria {
  const RegistroAuditoria({
    required this.id,
    required this.fecha,
    required this.usuarioNombre,
    required this.rol,
    required this.operacion,
    required this.resultado,
    this.usuarioId = '',
    this.viviendaNumero = '',
  });

  final String id;
  final DateTime fecha;
  final String usuarioId;
  final String usuarioNombre;
  final String rol;
  final String operacion;
  final String viviendaNumero;
  final String resultado;
}

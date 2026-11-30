import 'package:security_access/domain/entities/registro_auditoria.dart';

abstract class AuditoriaRepository {
  Future<List<RegistroAuditoria>> listar();

  Future<void> agregar(RegistroAuditoria registro);

  Future<String> reservarId();
}

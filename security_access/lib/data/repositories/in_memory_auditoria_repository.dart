import 'package:security_access/domain/entities/registro_auditoria.dart';
import 'package:security_access/domain/repositories/auditoria_repository.dart';

class InMemoryAuditoriaRepository implements AuditoriaRepository {
  InMemoryAuditoriaRepository({List<RegistroAuditoria> registros = const []})
    : _registros = List<RegistroAuditoria>.of(registros);

  final List<RegistroAuditoria> _registros;
  var _secuencia = 0;

  @override
  Future<List<RegistroAuditoria>> listar() async {
    return List<RegistroAuditoria>.of(_registros);
  }

  @override
  Future<void> agregar(RegistroAuditoria registro) async {
    _registros.add(registro);
  }

  @override
  Future<String> reservarId() async {
    _secuencia += 1;
    return 'aud-$_secuencia';
  }
}

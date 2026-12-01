import 'package:mysql_client/mysql_client.dart';
import 'package:servidor/almacen_datos.dart';
import 'package:servidor/configuracion.dart';

class _Mysql {
  _Mysql(this.config);

  final Configuracion config;
  late MySQLConnection conexion;
  Future<void> _cola = Future<void>.value();

  Future<void> abrir() async {
    final inicial = await MySQLConnection.createConnection(
      host: config.host,
      port: config.puertoMysql,
      userName: config.usuario,
      password: config.contrasena,
      databaseName: 'mysql',
      secure: true,
    );
    await inicial.connect();
    await inicial.execute(
      'CREATE DATABASE IF NOT EXISTS ${config.base} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci',
    );
    await inicial.close();
    conexion = await MySQLConnection.createConnection(
      host: config.host,
      port: config.puertoMysql,
      userName: config.usuario,
      password: config.contrasena,
      databaseName: config.base,
      secure: true,
    );
    await conexion.connect();
  }

  Future<T> enFila<T>(Future<T> Function() accion) {
    final resultado = _cola.then((_) => accion());
    _cola = resultado.then((_) {}, onError: (_) {});
    return resultado;
  }

  Future<void> sql(String consulta, [Map<String, Object?>? params]) {
    return enFila(() async {
      await conexion.execute(consulta, params);
    });
  }

  Future<String> reservar(String nombre, String prefijo) {
    return enFila(() async {
      await conexion.execute(
        'INSERT IGNORE INTO secuencia (nombre, valor) VALUES (:nombre, 0)',
        {'nombre': nombre},
      );
      await conexion.execute(
        'UPDATE secuencia SET valor = LAST_INSERT_ID(valor + 1) WHERE nombre = :nombre',
        {'nombre': nombre},
      );
      final filas = await conexion.execute('SELECT LAST_INSERT_ID() AS valor');
      return '$prefijo-${filas.rows.first.assoc()['valor']}';
    });
  }

  Future<int> valorSecuencia(String nombre) {
    return enFila(() async {
      final filas = await conexion.execute(
        'SELECT valor FROM secuencia WHERE nombre = :nombre',
        {'nombre': nombre},
      );
      if (filas.rows.isEmpty) {
        return 0;
      }
      return int.parse(filas.rows.first.assoc()['valor'] ?? '0');
    });
  }
}

class AlmacenViviendasMysql implements AlmacenViviendas {
  AlmacenViviendasMysql(Configuracion config) : _mysql = _Mysql(config);

  final _Mysql _mysql;

  @override
  Future<void> preparar() {
    return _mysql.enFila(() async {
      await _mysql.abrir();
      await _mysql.conexion.execute('''
CREATE TABLE IF NOT EXISTS viviendas (
  id VARCHAR(64) PRIMARY KEY,
  numero VARCHAR(32) NOT NULL,
  direccion VARCHAR(180) NOT NULL,
  estado VARCHAR(16) NOT NULL,
  residente_id VARCHAR(64) NULL,
  residente_nombre VARCHAR(120) NULL,
  UNIQUE KEY numero_unico (numero)
)
''');
      await _mysql.conexion.execute('''
CREATE TABLE IF NOT EXISTS secuencia (
  nombre VARCHAR(32) PRIMARY KEY,
  valor INT NOT NULL
)
''');
      await _asegurarLlave(
        'fk_usuario_vivienda',
        'ALTER TABLE usuarios ADD CONSTRAINT fk_usuario_vivienda FOREIGN KEY (vivienda_id) REFERENCES viviendas (id)',
      );
    });
  }

  Future<void> _asegurarLlave(String nombre, String sql) async {
    final filas = await _mysql.conexion.execute(
      '''
SELECT CONSTRAINT_NAME AS nombre
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = :base AND CONSTRAINT_NAME = :nombre
''',
      {'base': _mysql.config.base, 'nombre': nombre},
    );
    if (filas.rows.isEmpty) {
      try {
        await _mysql.conexion.execute(sql);
      } on Object {
        // La relación se omite si ya hay usuarios apuntando a una vivienda
        // que todavía no existe. Los datos siguen guardándose.
      }
    }
  }

  @override
  Future<List<ViviendaRegistro>> listar() {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute(
        'SELECT * FROM viviendas ORDER BY numero',
      );
      return [for (final fila in filas.rows) _vivienda(fila.assoc())];
    });
  }

  @override
  Future<ViviendaRegistro?> buscarPorId(String id) {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute(
        'SELECT * FROM viviendas WHERE id = :id',
        {'id': id},
      );
      if (filas.rows.isEmpty) {
        return null;
      }
      return _vivienda(filas.rows.first.assoc());
    });
  }

  @override
  Future<ViviendaRegistro?> buscarPorNumero(String numero) {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute(
        'SELECT * FROM viviendas WHERE LOWER(numero) = :numero',
        {'numero': numero.trim().toLowerCase()},
      );
      if (filas.rows.isEmpty) {
        return null;
      }
      return _vivienda(filas.rows.first.assoc());
    });
  }

  @override
  Future<String> reservarId() => _mysql.reservar('vivienda', 'viv');

  @override
  Future<void> guardar(ViviendaRegistro vivienda) {
    return _mysql.enFila(() async {
      final existente = await _mysql.conexion.execute(
        'SELECT id FROM viviendas WHERE id = :id',
        {'id': vivienda.id},
      );
      if (existente.rows.isEmpty) {
        final repetido = await _mysql.conexion.execute(
          'SELECT id FROM viviendas WHERE LOWER(numero) = :numero',
          {'numero': vivienda.numero.trim().toLowerCase()},
        );
        if (repetido.rows.isNotEmpty) {
          throw const NumeroViviendaDuplicado();
        }
        await _mysql.conexion.execute('''
INSERT INTO viviendas (id, numero, direccion, estado, residente_id, residente_nombre)
VALUES (:id, :numero, :direccion, :estado, :residenteId, :residenteNombre)
''', _params(vivienda));
        return;
      }
      await _mysql.conexion.execute('''
UPDATE viviendas
SET direccion = :direccion,
    estado = :estado,
    residente_id = :residenteId,
    residente_nombre = :residenteNombre
WHERE id = :id
''', _params(vivienda));
    });
  }

  Map<String, Object?> _params(ViviendaRegistro vivienda) {
    return {
      'id': vivienda.id,
      'numero': vivienda.numero.trim(),
      'direccion': vivienda.direccion,
      'estado': vivienda.estado,
      'residenteId': vivienda.residenteId,
      'residenteNombre': vivienda.residenteNombre,
    };
  }

  ViviendaRegistro _vivienda(Map<String, String?> fila) {
    String? opcional(String columna) {
      final valor = fila[columna];
      if (valor == null || valor.isEmpty) {
        return null;
      }
      return valor;
    }

    return ViviendaRegistro(
      id: fila['id'] ?? '',
      numero: fila['numero'] ?? '',
      direccion: fila['direccion'] ?? '',
      estado: fila['estado'] ?? '',
      residenteId: opcional('residente_id'),
      residenteNombre: opcional('residente_nombre'),
    );
  }
}

class AlmacenAccesosMysql implements AlmacenAccesos {
  AlmacenAccesosMysql(Configuracion config) : _mysql = _Mysql(config);

  final _Mysql _mysql;

  @override
  Future<void> preparar() {
    return _mysql.enFila(() async {
      await _mysql.abrir();
      await _mysql.conexion.execute('''
CREATE TABLE IF NOT EXISTS invitaciones (
  id VARCHAR(64) PRIMARY KEY,
  vivienda_id VARCHAR(64) NOT NULL,
  vivienda_numero VARCHAR(32) NOT NULL,
  residente_id VARCHAR(64) NOT NULL,
  nombre_visitante VARCHAR(120) NOT NULL,
  entrada VARCHAR(40) NOT NULL,
  salida VARCHAR(40) NOT NULL,
  codigo_qr VARCHAR(64) NOT NULL,
  estado VARCHAR(16) NOT NULL,
  estado_visita VARCHAR(16) NOT NULL,
  UNIQUE KEY codigo_unico (codigo_qr),
  CONSTRAINT fk_invitacion_vivienda FOREIGN KEY (vivienda_id) REFERENCES viviendas (id)
)
''');
      await _mysql.conexion.execute('''
CREATE TABLE IF NOT EXISTS visitas (
  id VARCHAR(64) PRIMARY KEY,
  vivienda_id VARCHAR(64) NOT NULL,
  residente_id VARCHAR(64) NOT NULL,
  nombre_visitante VARCHAR(120) NOT NULL,
  vivienda_numero VARCHAR(32) NOT NULL DEFAULT '',
  fecha VARCHAR(40) NOT NULL,
  entrada VARCHAR(40) NULL,
  salida VARCHAR(40) NULL,
  estado VARCHAR(16) NOT NULL,
  guardia_id VARCHAR(64) NULL,
  tipo_identificacion VARCHAR(40) NULL,
  numero_identificacion VARCHAR(40) NULL,
  invitacion_id VARCHAR(64) NULL,
  guardia_salida_id VARCHAR(64) NULL,
  motivo_salida VARCHAR(180) NULL,
  CONSTRAINT fk_visita_vivienda FOREIGN KEY (vivienda_id) REFERENCES viviendas (id)
)
''');
      await _mysql.conexion.execute('''
CREATE TABLE IF NOT EXISTS rechazos (
  id VARCHAR(64) PRIMARY KEY,
  codigo_qr VARCHAR(64) NOT NULL,
  guardia_id VARCHAR(64) NOT NULL,
  fecha VARCHAR(40) NOT NULL,
  motivo VARCHAR(40) NOT NULL,
  vivienda_id VARCHAR(64) NULL,
  vivienda_numero VARCHAR(32) NULL,
  invitacion_id VARCHAR(64) NULL,
  descripcion VARCHAR(180) NULL,
  nombre_visitante VARCHAR(120) NULL
)
''');
      await _mysql.conexion.execute('''
CREATE TABLE IF NOT EXISTS notificaciones (
  id VARCHAR(64) PRIMARY KEY,
  residente_id VARCHAR(64) NOT NULL,
  vivienda_id VARCHAR(64) NOT NULL,
  nombre_visitante VARCHAR(120) NOT NULL,
  fecha VARCHAR(40) NOT NULL,
  tipo VARCHAR(16) NOT NULL,
  motivo VARCHAR(180) NULL,
  CONSTRAINT fk_notificacion_vivienda FOREIGN KEY (vivienda_id) REFERENCES viviendas (id)
)
''');
    });
  }

  @override
  Future<List<InvitacionRegistro>> listarInvitaciones() {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute('SELECT * FROM invitaciones');
      return [for (final fila in filas.rows) _invitacion(fila.assoc())];
    });
  }

  @override
  Future<InvitacionRegistro?> buscarInvitacionPorId(String id) {
    return _unaInvitacion('SELECT * FROM invitaciones WHERE id = :id', {
      'id': id,
    });
  }

  @override
  Future<InvitacionRegistro?> buscarInvitacionPorCodigo(String codigo) {
    return _unaInvitacion(
      'SELECT * FROM invitaciones WHERE codigo_qr = :codigo',
      {'codigo': codigo},
    );
  }

  Future<InvitacionRegistro?> _unaInvitacion(
    String sql,
    Map<String, Object?> params,
  ) {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute(sql, params);
      if (filas.rows.isEmpty) {
        return null;
      }
      return _invitacion(filas.rows.first.assoc());
    });
  }

  @override
  Future<String> reservarIdInvitacion() => _mysql.reservar('invitacion', 'inv');

  @override
  Future<String> reservarCodigo() async {
    final valor = await _mysql.valorSecuencia('invitacion');
    return 'SA-${valor.toString().padLeft(6, '0')}';
  }

  @override
  Future<void> guardarInvitacion(InvitacionRegistro invitacion) {
    return _mysql.enFila(() async {
      final existente = await _mysql.conexion.execute(
        'SELECT id FROM invitaciones WHERE id = :id',
        {'id': invitacion.id},
      );
      final params = {
        'id': invitacion.id,
        'viviendaId': invitacion.viviendaId,
        'viviendaNumero': invitacion.viviendaNumero,
        'residenteId': invitacion.residenteId,
        'nombreVisitante': invitacion.nombreVisitante,
        'entrada': invitacion.entrada,
        'salida': invitacion.salida,
        'codigoQr': invitacion.codigoQr,
        'estado': invitacion.estado,
        'estadoVisita': invitacion.estadoVisita,
      };
      if (existente.rows.isNotEmpty) {
        await _mysql.conexion.execute('''
UPDATE invitaciones
SET estado = :estado, estado_visita = :estadoVisita
WHERE id = :id
''', params);
        return;
      }
      final repetido = await _mysql.conexion.execute(
        'SELECT id FROM invitaciones WHERE codigo_qr = :codigoQr',
        params,
      );
      if (repetido.rows.isNotEmpty) {
        throw const CodigoQrDuplicado();
      }
      await _mysql.conexion.execute('''
INSERT INTO invitaciones (
  id, vivienda_id, vivienda_numero, residente_id, nombre_visitante,
  entrada, salida, codigo_qr, estado, estado_visita
) VALUES (
  :id, :viviendaId, :viviendaNumero, :residenteId, :nombreVisitante,
  :entrada, :salida, :codigoQr, :estado, :estadoVisita
)
''', params);
    });
  }

  @override
  Future<List<VisitaRegistro>> listarVisitas() {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute('SELECT * FROM visitas');
      return [for (final fila in filas.rows) _visita(fila.assoc())];
    });
  }

  @override
  Future<void> guardarVisita(VisitaRegistro visita) {
    return _mysql.enFila(() async {
      final params = {
        'id': visita.id,
        'viviendaId': visita.viviendaId,
        'residenteId': visita.residenteId,
        'nombreVisitante': visita.nombreVisitante,
        'viviendaNumero': visita.viviendaNumero,
        'fecha': visita.fecha,
        'entrada': visita.entrada,
        'salida': visita.salida,
        'estado': visita.estado,
        'guardiaId': visita.guardiaId,
        'tipoIdentificacion': visita.tipoIdentificacion,
        'numeroIdentificacion': visita.numeroIdentificacion,
        'invitacionId': visita.invitacionId,
        'guardiaSalidaId': visita.guardiaSalidaId,
        'motivoSalida': visita.motivoSalida,
      };
      final existente = await _mysql.conexion.execute(
        'SELECT id FROM visitas WHERE id = :id',
        params,
      );
      if (existente.rows.isNotEmpty) {
        await _mysql.conexion.execute('''
UPDATE visitas
SET salida = :salida,
    estado = :estado,
    guardia_salida_id = :guardiaSalidaId,
    motivo_salida = :motivoSalida
WHERE id = :id
''', params);
        return;
      }
      await _mysql.conexion.execute('''
INSERT INTO visitas (
  id, vivienda_id, residente_id, nombre_visitante, vivienda_numero, fecha,
  entrada, salida, estado, guardia_id, tipo_identificacion, numero_identificacion,
  invitacion_id, guardia_salida_id, motivo_salida
) VALUES (
  :id, :viviendaId, :residenteId, :nombreVisitante, :viviendaNumero, :fecha,
  :entrada, :salida, :estado, :guardiaId, :tipoIdentificacion, :numeroIdentificacion,
  :invitacionId, :guardiaSalidaId, :motivoSalida
)
''', params);
    });
  }

  @override
  Future<String> reservarIdVisita() => _mysql.reservar('visita', 'vis');

  @override
  Future<List<RechazoRegistro>> listarRechazos() {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute('SELECT * FROM rechazos');
      return [for (final fila in filas.rows) _rechazo(fila.assoc())];
    });
  }

  @override
  Future<void> guardarRechazo(RechazoRegistro rechazo) {
    return _mysql.enFila(() async {
      await _mysql.conexion.execute(
        '''
INSERT INTO rechazos (
  id, codigo_qr, guardia_id, fecha, motivo, vivienda_id, vivienda_numero,
  invitacion_id, descripcion, nombre_visitante
) VALUES (
  :id, :codigoQr, :guardiaId, :fecha, :motivo, :viviendaId, :viviendaNumero,
  :invitacionId, :descripcion, :nombreVisitante
)
''',
        {
          'id': rechazo.id,
          'codigoQr': rechazo.codigoQr,
          'guardiaId': rechazo.guardiaId,
          'fecha': rechazo.fecha,
          'motivo': rechazo.motivo,
          'viviendaId': rechazo.viviendaId,
          'viviendaNumero': rechazo.viviendaNumero,
          'invitacionId': rechazo.invitacionId,
          'descripcion': rechazo.descripcion,
          'nombreVisitante': rechazo.nombreVisitante,
        },
      );
    });
  }

  @override
  Future<String> reservarIdRechazo() => _mysql.reservar('rechazo', 'rec');

  @override
  Future<List<NotificacionRegistro>> listarNotificaciones() {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute(
        'SELECT * FROM notificaciones',
      );
      return [for (final fila in filas.rows) _notificacion(fila.assoc())];
    });
  }

  @override
  Future<void> guardarNotificacion(NotificacionRegistro notificacion) {
    return _mysql.enFila(() async {
      await _mysql.conexion.execute(
        '''
INSERT INTO notificaciones (
  id, residente_id, vivienda_id, nombre_visitante, fecha, tipo, motivo
) VALUES (
  :id, :residenteId, :viviendaId, :nombreVisitante, :fecha, :tipo, :motivo
)
''',
        {
          'id': notificacion.id,
          'residenteId': notificacion.residenteId,
          'viviendaId': notificacion.viviendaId,
          'nombreVisitante': notificacion.nombreVisitante,
          'fecha': notificacion.fecha,
          'tipo': notificacion.tipo,
          'motivo': notificacion.motivo,
        },
      );
    });
  }

  @override
  Future<String> reservarIdNotificacion() =>
      _mysql.reservar('notificacion', 'not');

  InvitacionRegistro _invitacion(Map<String, String?> fila) {
    return InvitacionRegistro(
      id: fila['id'] ?? '',
      viviendaId: fila['vivienda_id'] ?? '',
      viviendaNumero: fila['vivienda_numero'] ?? '',
      residenteId: fila['residente_id'] ?? '',
      nombreVisitante: fila['nombre_visitante'] ?? '',
      entrada: fila['entrada'] ?? '',
      salida: fila['salida'] ?? '',
      codigoQr: fila['codigo_qr'] ?? '',
      estado: fila['estado'] ?? '',
      estadoVisita: fila['estado_visita'] ?? '',
    );
  }

  VisitaRegistro _visita(Map<String, String?> fila) {
    return VisitaRegistro(
      id: fila['id'] ?? '',
      viviendaId: fila['vivienda_id'] ?? '',
      residenteId: fila['residente_id'] ?? '',
      nombreVisitante: fila['nombre_visitante'] ?? '',
      viviendaNumero: fila['vivienda_numero'] ?? '',
      fecha: fila['fecha'] ?? '',
      entrada: _opcional(fila, 'entrada'),
      salida: _opcional(fila, 'salida'),
      estado: fila['estado'] ?? '',
      guardiaId: _opcional(fila, 'guardia_id'),
      tipoIdentificacion: _opcional(fila, 'tipo_identificacion'),
      numeroIdentificacion: _opcional(fila, 'numero_identificacion'),
      invitacionId: _opcional(fila, 'invitacion_id'),
      guardiaSalidaId: _opcional(fila, 'guardia_salida_id'),
      motivoSalida: _opcional(fila, 'motivo_salida'),
    );
  }

  RechazoRegistro _rechazo(Map<String, String?> fila) {
    return RechazoRegistro(
      id: fila['id'] ?? '',
      codigoQr: fila['codigo_qr'] ?? '',
      guardiaId: fila['guardia_id'] ?? '',
      fecha: fila['fecha'] ?? '',
      motivo: fila['motivo'] ?? '',
      viviendaId: _opcional(fila, 'vivienda_id'),
      viviendaNumero: _opcional(fila, 'vivienda_numero'),
      invitacionId: _opcional(fila, 'invitacion_id'),
      descripcion: _opcional(fila, 'descripcion'),
      nombreVisitante: _opcional(fila, 'nombre_visitante'),
    );
  }

  NotificacionRegistro _notificacion(Map<String, String?> fila) {
    return NotificacionRegistro(
      id: fila['id'] ?? '',
      residenteId: fila['residente_id'] ?? '',
      viviendaId: fila['vivienda_id'] ?? '',
      nombreVisitante: fila['nombre_visitante'] ?? '',
      fecha: fila['fecha'] ?? '',
      tipo: fila['tipo'] ?? '',
      motivo: _opcional(fila, 'motivo'),
    );
  }

  String? _opcional(Map<String, String?> fila, String columna) {
    final valor = fila[columna];
    if (valor == null || valor.isEmpty) {
      return null;
    }
    return valor;
  }
}

class AlmacenAuditoriaMysql implements AlmacenAuditoria {
  AlmacenAuditoriaMysql(Configuracion config) : _mysql = _Mysql(config);

  final _Mysql _mysql;

  @override
  Future<void> preparar() {
    return _mysql.enFila(() async {
      await _mysql.abrir();
      await _mysql.conexion.execute('''
CREATE TABLE IF NOT EXISTS auditoria (
  id VARCHAR(64) PRIMARY KEY,
  fecha VARCHAR(40) NOT NULL,
  usuario_id VARCHAR(64) NOT NULL DEFAULT '',
  usuario_nombre VARCHAR(120) NOT NULL,
  rol VARCHAR(32) NOT NULL,
  operacion VARCHAR(80) NOT NULL,
  vivienda_numero VARCHAR(32) NOT NULL DEFAULT '',
  resultado VARCHAR(180) NOT NULL
)
''');
    });
  }

  @override
  Future<List<AuditoriaRegistro>> listar() {
    return _mysql.enFila(() async {
      final filas = await _mysql.conexion.execute(
        'SELECT * FROM auditoria ORDER BY fecha',
      );
      return [for (final fila in filas.rows) _registro(fila.assoc())];
    });
  }

  @override
  Future<void> agregar(AuditoriaRegistro registro) {
    return _mysql.enFila(() async {
      await _mysql.conexion.execute(
        '''
INSERT INTO auditoria (
  id, fecha, usuario_id, usuario_nombre, rol, operacion, vivienda_numero, resultado
) VALUES (
  :id, :fecha, :usuarioId, :usuarioNombre, :rol, :operacion, :viviendaNumero, :resultado
)
''',
        {
          'id': registro.id,
          'fecha': registro.fecha,
          'usuarioId': registro.usuarioId,
          'usuarioNombre': registro.usuarioNombre,
          'rol': registro.rol,
          'operacion': registro.operacion,
          'viviendaNumero': registro.viviendaNumero,
          'resultado': registro.resultado,
        },
      );
    });
  }

  @override
  Future<String> reservarId() => _mysql.reservar('auditoria', 'aud');

  AuditoriaRegistro _registro(Map<String, String?> fila) {
    return AuditoriaRegistro(
      id: fila['id'] ?? '',
      fecha: fila['fecha'] ?? '',
      usuarioId: fila['usuario_id'] ?? '',
      usuarioNombre: fila['usuario_nombre'] ?? '',
      rol: fila['rol'] ?? '',
      operacion: fila['operacion'] ?? '',
      viviendaNumero: fila['vivienda_numero'] ?? '',
      resultado: fila['resultado'] ?? '',
    );
  }
}

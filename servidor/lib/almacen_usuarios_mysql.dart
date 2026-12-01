import 'package:mysql_client/mysql_client.dart';
import 'package:servidor/almacen_usuarios.dart';
import 'package:servidor/configuracion.dart';
import 'package:servidor/cuentas_iniciales.dart';
import 'package:servidor/hash_contrasena.dart';

class AlmacenUsuariosMysql implements AlmacenUsuarios {
  AlmacenUsuariosMysql(this._config);

  final Configuracion _config;
  late MySQLConnection _conexion;
  Future<void> _cola = Future<void>.value();

  @override
  Future<void> preparar() {
    return _enFila(() async {
      final inicial = await MySQLConnection.createConnection(
        host: _config.host,
        port: _config.puertoMysql,
        userName: _config.usuario,
        password: _config.contrasena,
        databaseName: 'mysql',
        secure: true,
      );
      await inicial.connect();
      await inicial.execute(
        'CREATE DATABASE IF NOT EXISTS ${_config.base} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci',
      );
      await inicial.close();

      _conexion = await MySQLConnection.createConnection(
        host: _config.host,
        port: _config.puertoMysql,
        userName: _config.usuario,
        password: _config.contrasena,
        databaseName: _config.base,
        secure: true,
      );
      await _conexion.connect();
      await _conexion.execute('''
CREATE TABLE IF NOT EXISTS usuarios (
  id VARCHAR(64) PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  correo VARCHAR(180) NOT NULL,
  contrasena_hash CHAR(64) NOT NULL,
  telefono VARCHAR(40) NOT NULL DEFAULT '',
  rol VARCHAR(32) NOT NULL,
  estado VARCHAR(16) NOT NULL,
  vivienda_id VARCHAR(64) NULL,
  vivienda_numero VARCHAR(32) NULL,
  UNIQUE KEY correo_unico (correo)
)
''');
      await _conexion.execute('''
CREATE TABLE IF NOT EXISTS secuencia_usuario (
  nombre VARCHAR(32) PRIMARY KEY,
  valor INT NOT NULL
)
''');
      await _conexion.execute(
        "INSERT IGNORE INTO secuencia_usuario (nombre, valor) VALUES ('usuario', 0)",
      );
      await _conexion.execute('''
CREATE TABLE IF NOT EXISTS codigos_recuperacion (
  codigo_hash CHAR(64) PRIMARY KEY,
  correo VARCHAR(180) NOT NULL,
  vence VARCHAR(40) NOT NULL
)
''');
      for (final cuenta in cuentasIniciales) {
        await _conexion.execute(
          '''
INSERT INTO usuarios (
  id, nombre, correo, contrasena_hash, telefono, rol, estado
)
SELECT :id, :nombre, :correo, :hash, '', :rol, :estado
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE correo = :correo)
''',
          {
            'id': cuenta.id,
            'nombre': cuenta.nombre,
            'correo': cuenta.correo,
            'hash': hashContrasena(cuenta.contrasena),
            'rol': cuenta.rol,
            'estado': cuenta.estado,
          },
        );
      }
    });
  }

  @override
  Future<List<UsuarioRegistro>> listar() {
    return _enFila(() async {
      final resultado = await _conexion.execute(
        'SELECT * FROM usuarios ORDER BY nombre',
      );
      return [for (final fila in resultado.rows) _fila(fila.assoc())];
    });
  }

  @override
  Future<UsuarioRegistro?> buscarPorId(String id) {
    return _enFila(() async {
      final resultado = await _conexion.execute(
        'SELECT * FROM usuarios WHERE id = :id',
        {'id': id},
      );
      if (resultado.rows.isEmpty) {
        return null;
      }
      return _fila(resultado.rows.first.assoc());
    });
  }

  @override
  Future<UsuarioRegistro?> buscarPorCorreo(String correo) {
    return _enFila(() async {
      final resultado = await _conexion.execute(
        'SELECT * FROM usuarios WHERE correo = :correo',
        {'correo': correo.trim().toLowerCase()},
      );
      if (resultado.rows.isEmpty) {
        return null;
      }
      return _fila(resultado.rows.first.assoc());
    });
  }

  @override
  Future<bool> contrasenaCoincide({
    required String correo,
    required String contrasena,
  }) {
    return _enFila(() async {
      final resultado = await _conexion.execute(
        'SELECT contrasena_hash FROM usuarios WHERE correo = :correo',
        {'correo': correo.trim().toLowerCase()},
      );
      if (resultado.rows.isEmpty) {
        return false;
      }
      return resultado.rows.first.assoc()['contrasena_hash'] ==
          hashContrasena(contrasena);
    });
  }

  @override
  Future<String> reservarId() {
    return _enFila(() async {
      await _conexion.execute(
        "UPDATE secuencia_usuario SET valor = LAST_INSERT_ID(valor + 1) WHERE nombre = 'usuario'",
      );
      final resultado = await _conexion.execute(
        'SELECT LAST_INSERT_ID() AS valor',
      );
      final valor = resultado.rows.first.assoc()['valor'];
      return 'usr-$valor';
    });
  }

  @override
  Future<void> registrar(
    UsuarioRegistro usuario, {
    required String contrasena,
  }) {
    return _enFila(() async {
      final existente = await _conexion.execute(
        'SELECT id FROM usuarios WHERE correo = :correo',
        {'correo': usuario.correo.trim().toLowerCase()},
      );
      if (existente.rows.isNotEmpty) {
        throw const CorreoDuplicado();
      }
      await _conexion.execute(
        '''
INSERT INTO usuarios (
  id, nombre, correo, contrasena_hash, telefono, rol, estado, vivienda_id, vivienda_numero
) VALUES (
  :id, :nombre, :correo, :hash, :telefono, :rol, :estado, :viviendaId, :viviendaNumero
)
''',
        {
          'id': usuario.id,
          'nombre': usuario.nombre,
          'correo': usuario.correo.trim().toLowerCase(),
          'hash': hashContrasena(contrasena),
          'telefono': usuario.telefono,
          'rol': usuario.rol,
          'estado': usuario.estado,
          'viviendaId': usuario.viviendaId,
          'viviendaNumero': usuario.viviendaNumero,
        },
      );
    });
  }

  @override
  Future<void> actualizar(UsuarioRegistro usuario) {
    return _enFila(() async {
      await _conexion.execute(
        '''
UPDATE usuarios
SET nombre = :nombre,
    telefono = :telefono,
    rol = :rol,
    estado = :estado,
    vivienda_id = :viviendaId,
    vivienda_numero = :viviendaNumero
WHERE id = :id
''',
        {
          'id': usuario.id,
          'nombre': usuario.nombre,
          'telefono': usuario.telefono,
          'rol': usuario.rol,
          'estado': usuario.estado,
          'viviendaId': usuario.viviendaId,
          'viviendaNumero': usuario.viviendaNumero,
        },
      );
    });
  }

  @override
  Future<void> cambiarContrasena({
    required String correo,
    required String contrasena,
  }) {
    return _enFila(() async {
      await _conexion.execute(
        '''
UPDATE usuarios
SET contrasena_hash = :hash
WHERE correo = :correo
''',
        {
          'correo': correo.trim().toLowerCase(),
          'hash': hashContrasena(contrasena),
        },
      );
    });
  }

  @override
  Future<void> guardarCodigoRecuperacion({
    required String codigo,
    required String correo,
    required String vence,
  }) {
    return _enFila(() async {
      await _conexion.execute(
        '''
INSERT INTO codigos_recuperacion (codigo_hash, correo, vence)
VALUES (:hash, :correo, :vence)
ON DUPLICATE KEY UPDATE correo = :correo, vence = :vence
''',
        {
          'hash': hashContrasena(codigo),
          'correo': correo.trim().toLowerCase(),
          'vence': vence,
        },
      );
    });
  }

  @override
  Future<CodigoRecuperacionRegistro?> buscarCodigoRecuperacion(String codigo) {
    return _enFila(() async {
      final resultado = await _conexion.execute(
        '''
SELECT correo, vence FROM codigos_recuperacion WHERE codigo_hash = :hash
''',
        {'hash': hashContrasena(codigo)},
      );
      if (resultado.rows.isEmpty) {
        return null;
      }
      final fila = resultado.rows.first.assoc();
      return CodigoRecuperacionRegistro(
        correo: fila['correo'] ?? '',
        vence: fila['vence'] ?? '',
      );
    });
  }

  @override
  Future<void> consumirCodigoRecuperacion(String codigo) {
    return _enFila(() async {
      await _conexion.execute(
        'DELETE FROM codigos_recuperacion WHERE codigo_hash = :hash',
        {'hash': hashContrasena(codigo)},
      );
    });
  }

  Future<T> _enFila<T>(Future<T> Function() accion) {
    final resultado = _cola.then((_) => accion());
    _cola = resultado.then((_) {}, onError: (_) {});
    return resultado;
  }

  UsuarioRegistro _fila(Map<String, String?> fila) {
    String texto(String columna) => fila[columna] ?? '';
    String? opcional(String columna) {
      final valor = fila[columna];
      if (valor == null || valor.isEmpty) {
        return null;
      }
      return valor;
    }

    return UsuarioRegistro(
      id: texto('id'),
      nombre: texto('nombre'),
      correo: texto('correo'),
      telefono: texto('telefono'),
      rol: texto('rol'),
      estado: texto('estado'),
      viviendaId: opcional('vivienda_id'),
      viviendaNumero: opcional('vivienda_numero'),
    );
  }
}

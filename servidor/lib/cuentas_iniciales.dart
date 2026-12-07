class CuentaInicial {
  const CuentaInicial({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.contrasena,
    required this.rol,
    required this.estado,
  });

  final String id;
  final String nombre;
  final String correo;
  final String contrasena;
  final String rol;
  final String estado;
}

const cuentasIniciales = <CuentaInicial>[
  CuentaInicial(
    id: 'usr-admin',
    nombre: 'Ana Administradora',
    correo: 'admin@securityaccess.com',
    contrasena: 'Admin1234',
    rol: 'administrador',
    estado: 'activo',
  ),
  CuentaInicial(
    id: 'usr-residente',
    nombre: 'Luis Residente',
    correo: 'residente@securityaccess.com',
    contrasena: 'Residente1',
    rol: 'residente',
    estado: 'activo',
  ),
  CuentaInicial(
    id: 'usr-guardia',
    nombre: 'Marta Guardia',
    correo: 'guardia@securityaccess.com',
    contrasena: 'Guardia1234',
    rol: 'guardia',
    estado: 'activo',
  ),
  CuentaInicial(
    id: 'usr-inactivo',
    nombre: 'Pedro Inactivo',
    correo: 'inactivo@securityaccess.com',
    contrasena: 'Inactivo1',
    rol: 'residente',
    estado: 'inactivo',
  ),
];

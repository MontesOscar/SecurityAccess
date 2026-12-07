import 'package:flutter_test/flutter_test.dart';
import 'package:security_access/data/red/datos_json.dart';

void main() {
  test('un inicio de sesión fallido sin rol se puede leer', () {
    // Así llega de MySQL cuando alguien escribe un correo que no existe.
    final registro = auditoriaDesdeJson({
      'id': 'aud-25',
      'fecha': '2026-12-07T13:04:25.734898',
      'usuarioId': '',
      'usuarioNombre': 'admin@securtyaccess.com',
      'rol': '',
      'operacion': 'Iniciar sesión',
      'viviendaNumero': '',
      'resultado': 'Credenciales inválidas',
    });

    expect(registro.rol, isEmpty);
    expect(registro.usuarioNombre, 'admin@securtyaccess.com');
    expect(registro.resultado, 'Credenciales inválidas');
  });
}

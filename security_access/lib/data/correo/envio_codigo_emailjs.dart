import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:security_access/domain/services/envio_codigo_recuperacion.dart';

class EnvioCodigoEmailJs implements EnvioCodigoRecuperacion {
  const EnvioCodigoEmailJs();

  static const _servicio = 'service_rl8fkxd';
  static const _plantilla = 'template_fv0dqo5';
  static const _clavePublica = 'lG7PUn57LxZI9Q9c_';

  @override
  Future<void> enviar({required String correo, required String codigo}) async {
    try {
      final respuesta = await http.post(
        Uri.https('api.emailjs.com', 'api/v1.0/email/send'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': _clavePublica,
          'service_id': _servicio,
          'template_id': _plantilla,
          'template_params': {'to_email': correo, 'codigo': codigo},
        }),
      );
      if (respuesta.statusCode != 200) {
        log('EmailJS ${respuesta.statusCode}: ${respuesta.body}');
      }
    } catch (error) {
      log('EmailJS no respondió: $error');
    }
  }
}

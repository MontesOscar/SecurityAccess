import 'dart:convert';

import 'package:crypto/crypto.dart';

String hashContrasena(String contrasena) {
  return sha256.convert(utf8.encode(contrasena)).toString();
}

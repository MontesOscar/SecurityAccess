import 'dart:convert';

import 'package:servidor/almacen_datos_memoria.dart';
import 'package:servidor/rutas_datos.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late Handler handler;

  setUp(() async {
    final viviendas = AlmacenViviendasMemoria();
    final accesos = AlmacenAccesosMemoria();
    final auditoria = AlmacenAuditoriaMemoria();
    await viviendas.preparar();
    await accesos.preparar();
    await auditoria.preparar();
    handler = rutasDatos(
      viviendas: viviendas,
      accesos: accesos,
      auditoria: auditoria,
    );
  });

  test('una vivienda se guarda, se busca y no se duplica', () async {
    final id = jsonDecode(
      await (await _enviar(
        handler,
        'POST',
        '/viviendas/reservar',
        {},
      )).readAsString(),
    )['id'];
    final alta = await _enviar(handler, 'PUT', '/viviendas', {
      'id': id,
      'numero': '12',
      'direccion': 'Calle Norte',
      'estado': 'disponible',
    });
    final repetida = await _enviar(handler, 'PUT', '/viviendas', {
      'id': 'viv-otra',
      'numero': '12',
      'direccion': 'Otra',
      'estado': 'disponible',
    });
    final porNumero = await _enviar(
      handler,
      'GET',
      '/viviendas?numero=12',
      null,
    );
    final lista = jsonDecode(
      await (await _enviar(handler, 'GET', '/viviendas', null)).readAsString(),
    ) as List<Object?>;

    expect(alta.statusCode, 200);
    expect(repetida.statusCode, 409);
    expect(porNumero.statusCode, 200);
    expect(
      jsonDecode(await porNumero.readAsString())['direccion'],
      'Calle Norte',
    );
    expect(lista, hasLength(1));
  });

  test('invitación, visita, rechazo y notificación vuelven iguales', () async {
    await _enviar(handler, 'PUT', '/viviendas', {
      'id': 'viv-1',
      'numero': '1',
      'direccion': 'Calle',
      'estado': 'asignada',
    });
    final reservada = jsonDecode(
      await (await _enviar(
        handler,
        'POST',
        '/invitaciones/reservar',
        {},
      )).readAsString(),
    );
    final codigo = jsonDecode(
      await (await _enviar(
        handler,
        'POST',
        '/invitaciones/codigo',
        {},
      )).readAsString(),
    );
    expect(codigo['codigo'], 'SA-000001');

    final alta = await _enviar(handler, 'PUT', '/invitaciones', {
      'id': reservada['id'],
      'viviendaId': 'viv-1',
      'viviendaNumero': '1',
      'residenteId': 'usr-1',
      'nombreVisitante': 'Ana Visitante',
      'entrada': '2026-12-01T10:00:00.000',
      'salida': '2026-12-01T18:00:00.000',
      'codigoQr': codigo['codigo'],
      'estado': 'activa',
      'estadoVisita': 'sinEntrada',
    });
    final visitaId = jsonDecode(
      await (await _enviar(
        handler,
        'POST',
        '/visitas/reservar',
        {},
      )).readAsString(),
    )['id'];
    await _enviar(handler, 'PUT', '/visitas', {
      'id': visitaId,
      'viviendaId': 'viv-1',
      'residenteId': 'usr-1',
      'nombreVisitante': 'Ana Visitante',
      'viviendaNumero': '1',
      'fecha': '2026-12-01T10:05:00.000',
      'entrada': '2026-12-01T10:05:00.000',
      'estado': 'dentro',
      'invitacionId': reservada['id'],
    });
    final rechazoId = jsonDecode(
      await (await _enviar(
        handler,
        'POST',
        '/rechazos/reservar',
        {},
      )).readAsString(),
    )['id'];
    await _enviar(handler, 'PUT', '/rechazos', {
      'id': rechazoId,
      'codigoQr': 'SA-000001',
      'guardiaId': 'usr-guardia',
      'fecha': '2026-12-01T10:06:00.000',
      'motivo': 'otro',
      'nombreVisitante': 'Ana Visitante',
    });
    final avisoId = jsonDecode(
      await (await _enviar(
        handler,
        'POST',
        '/notificaciones/reservar',
        {},
      )).readAsString(),
    )['id'];
    await _enviar(handler, 'PUT', '/notificaciones', {
      'id': avisoId,
      'residenteId': 'usr-1',
      'viviendaId': 'viv-1',
      'nombreVisitante': 'Ana Visitante',
      'fecha': '2026-12-01T10:05:00.000',
      'tipo': 'entrada',
    });

    final invitacion = jsonDecode(
      await (await _enviar(
        handler,
        'GET',
        '/invitaciones?codigo=SA-000001',
        null,
      )).readAsString(),
    );
    final visitas = jsonDecode(
      await (await _enviar(handler, 'GET', '/visitas', null)).readAsString(),
    ) as List<Object?>;
    final rechazos = jsonDecode(
      await (await _enviar(handler, 'GET', '/rechazos', null)).readAsString(),
    ) as List<Object?>;
    final avisos = jsonDecode(
      await (await _enviar(
        handler,
        'GET',
        '/notificaciones',
        null,
      )).readAsString(),
    ) as List<Object?>;

    expect(alta.statusCode, 200);
    expect(invitacion['nombreVisitante'], 'Ana Visitante');
    expect(visitas.single, containsPair('estado', 'dentro'));
    expect(rechazos.single, containsPair('motivo', 'otro'));
    expect(avisos.single, containsPair('tipo', 'entrada'));
  });

  test('la auditoría solo agrega registros', () async {
    final id = jsonDecode(
      await (await _enviar(
        handler,
        'POST',
        '/auditoria/reservar',
        {},
      )).readAsString(),
    )['id'];
    final alta = await _enviar(handler, 'POST', '/auditoria', {
      'id': id,
      'fecha': '2026-12-01T10:00:00.000',
      'usuarioNombre': 'Ana',
      'rol': 'Administrador',
      'operacion': 'Crear vivienda',
      'resultado': 'Correcto',
      'viviendaNumero': '12',
    });
    final lista = jsonDecode(
      await (await _enviar(handler, 'GET', '/auditoria', null)).readAsString(),
    ) as List<Object?>;

    expect(alta.statusCode, 201);
    expect(lista.single, containsPair('resultado', 'Correcto'));
  });
}

Future<Response> _enviar(
  Handler handler,
  String metodo,
  String ruta,
  Map<String, Object?>? cuerpo,
) {
  return handler(
    Request(
      metodo,
      Uri.parse('http://localhost$ruta'),
      body: cuerpo == null ? null : jsonEncode(cuerpo),
      headers: cuerpo == null ? null : {'content-type': 'application/json'},
    ),
  ) as Future<Response>;
}

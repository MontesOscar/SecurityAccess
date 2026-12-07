import 'package:security_access/domain/entities/estado_invitacion.dart';
import 'package:security_access/domain/entities/estado_visita.dart';
import 'package:security_access/domain/entities/rol_usuario.dart';
import 'package:security_access/domain/entities/tipo_identificacion.dart';
import 'package:security_access/domain/entities/usuario.dart';
import 'package:security_access/domain/entities/visita.dart';
import 'package:security_access/domain/repositories/invitacion_repository.dart';
import 'package:security_access/domain/usecases/leer_qr.dart';
import 'package:security_access/domain/usecases/notificar_evento_visita.dart';
import 'package:security_access/domain/usecases/registrar_auditoria.dart';
import 'package:security_access/domain/usecases/resultado_registrar_entrada.dart';

class RegistrarEntrada {
  RegistrarEntrada(
    this._invitaciones,
    this._leer, {
    DateTime Function()? ahora,
    NotificarEventoVisita? notificar,
    this.auditoria,
  }) : _ahora = ahora ?? DateTime.now,
       _notificar = notificar;

  final InvitacionRepository _invitaciones;
  final LeerQr _leer;
  final DateTime Function() _ahora;
  final NotificarEventoVisita? _notificar;
  final RegistrarAuditoria? auditoria;

  static const mensajeIdentidad =
      'Si la identidad no coincide, no se puede autorizar la entrada';
  static const mensajeDatos =
      'El tipo y el número de identificación son obligatorios';

  Future<ResultadoRegistrarEntrada> call({
    required Usuario guardia,
    required String codigo,
    required TipoIdentificacion? tipo,
    required String numero,
    required bool identidadCoincide,
  }) async {
    if (guardia.rol != RolUsuario.guardia) {
      return const EntradaNoAutorizada(
        'Solo un guardia puede registrar la entrada',
      );
    }
    if (!identidadCoincide) {
      return const EntradaNoAutorizada(mensajeIdentidad);
    }
    final folio = numero.trim();
    if (tipo == null || folio.isEmpty) {
      return const EntradaNoAutorizada(mensajeDatos);
    }
    final lectura = await _leer(codigo);
    if (!lectura.esValida || lectura.invitacion == null) {
      await auditoria?.anotar(
        usuario: guardia,
        operacion: 'Registrar entrada',
        resultado: lectura.mensaje,
      );
      return EntradaNoAutorizada(lectura.mensaje);
    }
    final invitacion = lectura.invitacion!;
    final momento = _ahora();
    final visita = Visita(
      id: await _invitaciones.reservarIdVisita(),
      viviendaId: invitacion.viviendaId,
      residenteId: invitacion.residenteId,
      nombreVisitante: invitacion.nombreVisitante,
      viviendaNumero: invitacion.viviendaNumero,
      fecha: momento,
      entrada: momento,
      estado: EstadoVisita.dentro,
      guardiaId: guardia.id,
      tipoIdentificacion: tipo.etiqueta,
      numeroIdentificacion: folio,
      invitacionId: invitacion.id,
    );
    await _invitaciones.guardarVisita(visita);
    await _invitaciones.guardar(
      invitacion.copyWith(
        estado: EstadoInvitacion.usada,
        estadoVisita: EstadoVisita.dentro,
      ),
    );
    await _notificar?.entrada(visita);
    await auditoria?.anotar(
      usuario: guardia,
      operacion: 'Registrar entrada',
      vivienda: visita.viviendaNumero,
      resultado: RegistrarAuditoria.correcto,
    );
    return EntradaRegistrada(visita);
  }
}

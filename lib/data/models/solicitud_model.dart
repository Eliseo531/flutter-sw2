// Archivo: lib/data/models/solicitud_model.dart

import '../../domain/entities/solicitud.dart';

class SolicitudModel extends Solicitud {
  SolicitudModel({
    required super.id,
    required super.pacienteId,
    required super.medicoSolicitante,
    required super.tipoExamen,
    required super.fechaSolicitud,
    required super.estado,
    required super.imageUrl,
  });

  // Mapear de JSON a SolicitudModel
  factory SolicitudModel.fromJson(Map<String, dynamic> json) {
    // 💡 IMPORTANTE: Las claves deben coincidir con la respuesta del servidor Node.js/OCR
    return SolicitudModel(
      id: json['id']?.toString() ?? '0',
      pacienteId: json['paciente_id']?.toString() ?? '0',
      medicoSolicitante:
          (json['medico_solicitante'] as String?) ?? 'No Reconocido',
      tipoExamen: (json['tipo_examen'] as String?) ?? 'Pendiente de definir',
      fechaSolicitud:
          (json['fecha_solicitud'] as String?) ??
          DateTime.now().toIso8601String(),
      estado: (json['estado'] as String?) ?? 'PROCESANDO OCR',
      imageUrl: (json['image_url'] as String?) ?? '',
    );
  }

  // Mapear de SolicitudModel a JSON (para enviar confirmación al servidor)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'paciente_id': pacienteId,
      'medico_solicitante': medicoSolicitante,
      'tipo_examen': tipoExamen,
      'fecha_solicitud': fechaSolicitud,
      'estado': estado,
      'image_url': imageUrl,
    };
  }
}

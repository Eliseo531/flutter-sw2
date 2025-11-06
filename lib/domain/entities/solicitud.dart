// Archivo: lib/domain/entities/solicitud.dart

class Solicitud {
  final String id;
  final String pacienteId;
  final String medicoSolicitante;
  final String tipoExamen;
  final String fechaSolicitud;
  final String estado; // Ej: 'Pendiente de revisión', 'Procesando OCR'
  final String imageUrl; // URL donde se guarda la orden médica

  Solicitud({
    required this.id,
    required this.pacienteId,
    required this.medicoSolicitante,
    required this.tipoExamen,
    required this.fechaSolicitud,
    required this.estado,
    required this.imageUrl,
  });
}

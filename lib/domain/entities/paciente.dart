// Archivo: lib/domain/entities/paciente.dart

class Paciente {
  final String id;
  final String nombreCompleto;
  final String apellido;
  final String documentoIdentidad;
  final String telefono;
  final String? mensajeRespuesta; // Campo opcional para el mensaje del servidor

  Paciente({
    required this.id,
    required this.nombreCompleto,
    required this.apellido,
    required this.documentoIdentidad,
    required this.telefono,
    this.mensajeRespuesta,
  });

  // Método para convertir de Model a Entidad (si es necesario)
  // Opcional, pero útil para la consistencia
  Paciente copyWith({
    String? id,
    String? nombreCompleto,
    String? apellido,
    String? documentoIdentidad,
    String? telefono,
    String? mensajeRespuesta,
  }) {
    return Paciente(
      id: id ?? this.id,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      apellido: apellido ?? this.apellido,
      documentoIdentidad: documentoIdentidad ?? this.documentoIdentidad,
      telefono: telefono ?? this.telefono,
      mensajeRespuesta: mensajeRespuesta ?? this.mensajeRespuesta,
    );
  }
}

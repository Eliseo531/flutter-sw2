// Archivo: lib/data/models/paciente_model.dart

import '../../domain/entities/paciente.dart';

class PacienteModel extends Paciente {
  // Usamos el constructor de la Entidad Paciente
  PacienteModel({
    required String id,
    required String nombreCompleto,
    required String apellido,
    required String documentoIdentidad,
    required String telefono,
    String? mensajeRespuesta,
  }) : super(
         id: id,
         nombreCompleto: nombreCompleto,
         apellido: apellido,
         documentoIdentidad: documentoIdentidad,
         telefono: telefono,
         mensajeRespuesta: mensajeRespuesta,
       );

  // 💡 FACTORY CONSTRUCTOR: Mapeo seguro desde JSON
  factory PacienteModel.fromJson(Map<String, dynamic> json) {
    // ⚠️ SOLUCIÓN CLAVE: Usamos el operador de coalescencia (??)
    // para asignar un String vacío si el valor del JSON es null.
    // Usamos las claves que devuelve el servidor (snake_case/camelCase).

    // Asumiendo que el servidor devuelve: paciente_id, nombre_completo, documento_identidad, telefono
    return PacienteModel(
      id:
          (json['paciente_id'] as String?) ??
          '0', // ID generado por el servidor
      nombreCompleto: (json['nombre'] as String?) ?? 'Sin Nombre',
      apellido: (json['apellido'] as String?) ?? 'Sin Apellido',
      documentoIdentidad:
          (json['documento_identidad'] as String?) ??
          'Sin Documento', // ¡Aquí estaba el error!
      telefono:
          (json['telefono'] as String?) ?? '000', // ¡Aquí estaba el error!
      mensajeRespuesta: json['mensaje'] as String?, // Nullable, no requiere ??
    );
  }

  // Método para convertir el Modelo de vuelta a un Mapa (ej. para guardarlo localmente)
  Map<String, dynamic> toJson() {
    return {
      'paciente_id': id,
      'nombre_completo': nombreCompleto,
      'apellido': apellido,
      'documento_identidad': documentoIdentidad,
      'telefono': telefono,
    };
  }
}

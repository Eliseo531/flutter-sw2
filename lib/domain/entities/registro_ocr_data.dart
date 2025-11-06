// Archivo: lib/domain/entities/registro_ocr_data.dart

import 'package:equatable/equatable.dart';

class RegistroOcrData extends Equatable {
  // Campos internos tal como vienen del OCR/API
  final String nroDocumento;
  final String nombreOcr;
  final String apellidoOcr;
  final String textoOcrCompleto;

  // Campo 'telefono' añadido
  final String? telefono;

  const RegistroOcrData({
    required this.nroDocumento,
    required this.nombreOcr,
    required this.apellidoOcr,
    required this.textoOcrCompleto,
    this.telefono,
  });

  // =======================================================
  // 🛑 GETTERS AÑADIDOS/CORREGIDOS PARA COMPATIBILIDAD CON UI
  // =======================================================

  // Getters para la página de confirmación (si la usas)
  String get nombre => nombreOcr;
  String get apellido => apellidoOcr;
  String get documento => nroDocumento;

  // ✅ Getters que tu registro_page.dart está esperando (nombre_ocr)
  String get nombre_ocr => nombreOcr;
  String get apellido_ocr => apellidoOcr;
  String get nro_documento => nroDocumento;

  // =======================================================

  factory RegistroOcrData.fromJson(Map<String, dynamic> json) {
    return RegistroOcrData(
      nroDocumento: json['nro_documento'] as String,
      nombreOcr: json['nombre_ocr'] as String,
      apellidoOcr: json['apellido_ocr'] as String,
      textoOcrCompleto: json.containsKey('texto_ocr_completo')
          ? json['texto_ocr_completo'] as String
          : '',
      telefono: json.containsKey('telefono')
          ? json['telefono'] as String?
          : null,
    );
  }

  // Para comparación en BloC
  @override
  List<Object?> get props => [
    nroDocumento,
    nombreOcr,
    apellidoOcr,
    textoOcrCompleto,
    telefono,
  ];
}

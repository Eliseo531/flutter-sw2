// Archivo: lib/domain/repositories/solicitud_repository.dart

import '../entities/solicitud.dart';

abstract class SolicitudRepository {
  // 💡 Este método manejará la subida de la imagen y la recepción de datos extraídos por OCR.
  Future<Solicitud> enviarSolicitudConImagen({
    required String pacienteId,
    required String imagePath, // Ruta local de la imagen
  });

  // 💡 Necesitas otro para confirmar los datos finales
  Future<Solicitud> confirmarSolicitud(Solicitud datosConfirmados);
}

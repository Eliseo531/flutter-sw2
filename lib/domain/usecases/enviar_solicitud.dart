// Archivo: lib/domain/usecases/enviar_solicitud.dart

import '../entities/solicitud.dart';
import '../repositories/solicitud_repository.dart';

class EnviarSolicitud {
  final SolicitudRepository repository;

  EnviarSolicitud(this.repository);

  // 1. Procesa la imagen, la sube al servidor, y devuelve la solicitud con datos OCR
  Future<Solicitud> procesarOCR({
    required String pacienteId,
    required String imagePath,
  }) async {
    return await repository.enviarSolicitudConImagen(
      pacienteId: pacienteId,
      imagePath: imagePath,
    );
  }

  // 2. Confirma la solicitud final después de que el paciente edita/confirma los datos
  Future<Solicitud> confirmar(Solicitud datosConfirmados) async {
    return await repository.confirmarSolicitud(datosConfirmados);
  }
}

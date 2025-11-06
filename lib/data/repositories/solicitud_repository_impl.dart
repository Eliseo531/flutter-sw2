// Archivo: lib/data/repositories/solicitud_repository_impl.dart

import '../../domain/entities/solicitud.dart';
import '../../domain/repositories/solicitud_repository.dart';
import '../datasources/solicitud_remote_datasource.dart';
import '../models/solicitud_model.dart';
// Asumimos que SolicitudModel extiende Solicitud

class SolicitudRepositoryImpl implements SolicitudRepository {
  final SolicitudRemoteDataSource remoteDataSource;

  SolicitudRepositoryImpl({required this.remoteDataSource});

  // 1. Maneja la subida de la imagen y el procesamiento OCR
  @override
  Future<Solicitud> enviarSolicitudConImagen({
    required String pacienteId,
    required String imagePath,
  }) async {
    try {
      // Llama al Data Source que usa Dio para subir el archivo.
      final solicitudModel = await remoteDataSource.procesarOrden(
        pacienteId: pacienteId,
        imagePath: imagePath,
      );
      // Retorna la SolicitudModel (que es una Solicitud Entity)
      return solicitudModel;
    } catch (e) {
      // Traducir cualquier excepción HTTP o de red a una excepción de Dominio, si es necesario.
      throw Exception('Fallo en la Solicitud de Examen (OCR): $e');
    }
  }

  // 2. Confirma la solicitud final después de la edición del paciente
  @override
  Future<Solicitud> confirmarSolicitud(Solicitud datosConfirmados) async {
    try {
      // Necesitamos convertir la Entity de entrada a Model para usar el método toJson()
      final solicitudModel = datosConfirmados as SolicitudModel;

      // Llama al Data Source para enviar la confirmación final
      final respuestaModel = await remoteDataSource.confirmarSolicitud(
        solicitudModel,
      );
      return respuestaModel;
    } catch (e) {
      throw Exception('Fallo al confirmar la Solicitud de Examen: $e');
    }
  }
}

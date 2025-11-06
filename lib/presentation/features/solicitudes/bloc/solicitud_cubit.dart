// Archivo: lib/presentation/features/solicitudes/bloc/solicitud_cubit.dart

import 'package:bloc/bloc.dart';
import '../../../../domain/entities/solicitud.dart';
import '../../../../domain/usecases/enviar_solicitud.dart';

// --- Estados ---
abstract class SolicitudState {}

class SolicitudInitial extends SolicitudState {}

class SolicitudError extends SolicitudState {
  final String error;
  SolicitudError(this.error);
}

class SolicitudImageSelected extends SolicitudState {
  final String imagePath;
  SolicitudImageSelected(this.imagePath);
}

class SolicitudProcessingOCR extends SolicitudState {}

class SolicitudDataReady extends SolicitudState {
  final Solicitud solicitud;
  SolicitudDataReady(this.solicitud);
}

class SolicitudConfirmed extends SolicitudState {
  final String mensaje;
  SolicitudConfirmed(this.mensaje);
}

// --- Cubit ---
class SolicitudCubit extends Cubit<SolicitudState> {
  final EnviarSolicitud enviarSolicitudUseCase;

  SolicitudCubit(this.enviarSolicitudUseCase) : super(SolicitudInitial());

  // 💡 Lógica para enviar imagen y recibir datos OCR
  Future<void> procesarImagen(String pacienteId, String imagePath) async {
    emit(SolicitudProcessingOCR());
    try {
      final solicitudConOCR = await enviarSolicitudUseCase.procesarOCR(
        pacienteId: pacienteId,
        imagePath: imagePath,
      );
      emit(SolicitudDataReady(solicitudConOCR));
    } catch (e) {
      emit(SolicitudError(e.toString()));
    }
  }

  // 💡 Lógica para confirmar los datos editados/revisados
  Future<void> confirmarDatos(Solicitud datos) async {
    try {
      await enviarSolicitudUseCase.confirmar(datos);
      emit(SolicitudConfirmed('Solicitud registrada correctamente.'));
    } catch (e) {
      emit(SolicitudError(e.toString()));
    }
  }
}

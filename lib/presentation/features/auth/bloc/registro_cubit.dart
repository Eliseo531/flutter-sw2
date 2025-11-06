// Archivo: lib/presentation/features/auth/bloc/registro_cubit.dart

// 1. DIRECTIVAS IMPORT
import 'package:bloc/bloc.dart';
import '../../../../domain/usecases/registrar_paciente.dart';

// 💡 NECESITAS ESTA IMPORTACIÓN: Trae la clase RegistroState y todos los demás estados.
import 'registro_state.dart';
// Si decidiste dejar los estados aquí, ¡esta línea debe eliminarse!
// Pero si la dejas, debes quitar las clases de estado de abajo.

// -------------------------------------------------------------------
// 🛑 ELIMINACIÓN DE DECLARACIONES DE ESTADO (Causa el error 'ambiguous_import')
// -------------------------------------------------------------------

/*
// 🛑 ESTO DEBE SER ELIMINADO de este archivo y colocado SOLAMENTE en registro_state.dart

// import 'package:equatable/equatable.dart'; 
// import '../../../../domain/entities/registro_ocr_data.dart'; 

// abstract class RegistroState extends Equatable { ... } 
// class RegistroInitial extends RegistroState {}
// class RegistroLoading extends RegistroState {}
// class RegistroSuccess extends RegistroState { ... }
// class RegistroFailure extends RegistroState { ... }
// class RegistroProcessingOCR extends RegistroState {}
// class RegistroDataReady extends RegistroState { ... }
// class RegistroError extends RegistroState { ... }

// 🛑 FIN DE LA SECCIÓN ELIMINADA 🛑
*/

// =======================================================
// 3. CREACIÓN DEL CUBIT
class RegistroCubit extends Cubit<RegistroState> {
  final RegistrarPaciente registrarPacienteUseCase;

  // Usa RegistroInitial importado de registro_state.dart
  RegistroCubit(this.registrarPacienteUseCase) : super(RegistroInitial());

  // Método para registro manual (CU1)
  Future<void> registrarManual(
    String nombre,
    String apellido,
    String documento,
    String telefono,
  ) async {
    // Usa RegistroLoading, RegistroSuccess, RegistroFailure importados
    emit(RegistroLoading());
    try {
      final datos = {
        'nombre': nombre,
        'apellido': apellido,
        'documento': documento,
        'telefono': telefono,
      };

      await registrarPacienteUseCase.callManual(datos);

      emit(
        RegistroSuccess(
          'Registro exitoso! Recibirás tu credencial por WhatsApp.',
        ),
      );
    } catch (e) {
      emit(RegistroFailure(e.toString()));
    }
  }

  // Método para registro por foto (CU1 avanzado: requiere image_picker)

  // 💡 MÉTODO PARA INICIAR EL FLUJO OCR
  Future<void> procesarDocumento(String pathDocumento) async {
    try {
      // Usa RegistroProcessingOCR importado
      emit(RegistroProcessingOCR());

      final ocrData = await registrarPacienteUseCase.procesarDocumentoOcr(
        pathDocumento,
      );

      // Usa RegistroDataReady importado
      emit(RegistroDataReady(ocrData: ocrData));
    } catch (e) {
      // Usa RegistroError importado
      emit(RegistroError(error: e.toString()));
    }
  }
}

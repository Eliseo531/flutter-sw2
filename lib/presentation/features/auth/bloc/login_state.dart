// Archivo: lib/presentation/features/auth/bloc/login_state.dart

import '../../../../domain/entities/paciente.dart'; // Importa la entidad Paciente
import '../../../../domain/entities/registro_ocr_data.dart';

// Clase abstracta base
abstract class LoginState {}

// Estados concretos
class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  // 💡 Asegúrate de que este estado lleva el objeto Paciente para la WelcomePage
  final Paciente paciente;
  LoginSuccess(this.paciente);
}

class LoginError extends LoginState {
  final String error;
  LoginError(this.error);
}

class RegistroProcessingOCR extends LoginState {}

class RegistroDataReady extends LoginState {
  final RegistroOcrData ocrData;

  RegistroDataReady({required this.ocrData});

  @override
  List<Object> get props => [ocrData];
}

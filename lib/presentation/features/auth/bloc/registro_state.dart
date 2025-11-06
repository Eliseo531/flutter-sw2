// Archivo: lib/presentation/features/auth/bloc/registro_state.dart

import 'package:equatable/equatable.dart';
import '../../../../domain/entities/registro_ocr_data.dart';

// 💡 CLASE BASE: Todos los estados del Cubit deben heredar de esta clase
abstract class RegistroState extends Equatable {
  const RegistroState();

  @override
  List<Object> get props => [];
}

// ESTADOS INICIALES/MANUALES
class RegistroInitial extends RegistroState {}

class RegistroLoading extends RegistroState {}

// 💡 ESTADO FALTANTE AÑADIDO
class RegistroSuccess extends RegistroState {
  final String mensaje;
  RegistroSuccess(this.mensaje);

  @override
  List<Object> get props => [mensaje];
}

// 💡 ESTADO FALTANTE AÑADIDO
class RegistroFailure extends RegistroState {
  final String error;
  RegistroFailure(this.error);

  @override
  List<Object> get props => [error];
}

// ESTADOS OCR (CU1)
class RegistroProcessingOCR extends RegistroState {}

class RegistroDataReady extends RegistroState {
  final RegistroOcrData ocrData;

  RegistroDataReady({required this.ocrData});

  @override
  List<Object> get props => [ocrData];
}

class RegistroError extends RegistroState {
  final String error;
  // 🛑 CORRECCIÓN: Eliminamos 'const' para evitar el error const_constructor_with_non_const_super
  RegistroError({required this.error});
  @override
  List<Object> get props => [error];
}

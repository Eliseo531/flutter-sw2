// Archivo: lib/domain/repositories/auth_repository.dart

import '../entities/paciente.dart';

import '../entities/registro_ocr_data.dart';

abstract class AuthRepository {
  // Para el Registro (CU1)
  Future<Paciente> registrarPacienteManual(Map<String, dynamic> datosRegistro);

  Future<RegistroOcrData> procesarDocumentoOcr(String pathDocumento);

  // 💡 Para el Login (CU2)
  Future<Paciente> login(Map<String, String> datosLogin);
}

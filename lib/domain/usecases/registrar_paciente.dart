import '../entities/paciente.dart';
import '../repositories/auth_repository.dart';
import 'package:app_laboratorio/domain/entities/registro_ocr_data.dart'; // Importación necesaria

class RegistrarPaciente {
  // 💡 ÚNICO CAMPO: Usamos la convención privada (_repository) para el campo final inyectado
  final AuthRepository _repository;

  // 💡 CONSTRUCTOR CORREGIDO: Inicializa correctamente el campo final
  RegistrarPaciente(this._repository);

  // Método para registro manual (CU1: Usamos la variable privada)
  Future<Paciente> callManual(Map<String, dynamic> datos) async {
    // Asegúrate de que el repositorio tiene este método
    return await _repository.registrarPacienteManual(datos);
  }

  // Método para registro por foto (CU1: Usamos la variable privada)

  // Método OCR (CU1: Usamos la variable privada)
  Future<RegistroOcrData> procesarDocumentoOcr(String pathDocumento) {
    // El Use Case simplemente pasa la llamada al Repositorio
    return _repository.procesarDocumentoOcr(pathDocumento);
  }
}

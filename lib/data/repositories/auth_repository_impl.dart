// Archivo: lib/data/repositories/auth_repository_impl.dart

import '../../domain/entities/paciente.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/paciente_remote_datasource.dart'; // Mantener esta importación
import '../models/paciente_model.dart';

import '../../domain/entities/registro_ocr_data.dart';
// import '../../domain/repositories/auth_repository.dart'; // Ya importado arriba
// import '../datasources/paciente_remote_datasource.dart'; // Ya importado arriba

class AuthRepositoryImpl implements AuthRepository {
  // 💡 CAMBIO CLAVE 1: Usar una dependencia para Auth y otra para Paciente/Registro
  final AuthRemoteDataSource authDataSource;
  final PacienteRemoteDatasource pacienteDataSource;

  // 💡 CAMBIO CLAVE 2: Modificar el constructor para recibirlos ambos
  AuthRepositoryImpl({
    required this.authDataSource,
    required this.pacienteDataSource,
  });

  @override
  Future<Paciente> registrarPacienteManual(Map<String, dynamic> datosRegistro) {
    // Delegar al Paciente Data Source (donde está la lógica de registro)
    return pacienteDataSource
        .postRegistroManual(datosRegistro)
        .then((json) => PacienteModel.fromJson(json));
  }

  // Asumiendo que postRegistroPorFoto está en PacienteRemoteDataSource

  // 💡 SOLUCIÓN DEL ERROR: Usar la dependencia PacienteRemoteDataSource
  @override
  Future<RegistroOcrData> procesarDocumentoOcr(String pathDocumento) {
    return pacienteDataSource.procesarDocumentoOcr(
      pathDocumento,
    ); // ✅ CORREGIDO
  }

  Future<Paciente> login(Map<String, String> datosLogin) {
    // 💡 CORRECCIÓN: Si el Data Source ya devuelve la Entidad/Modelo,
    // simplemente devuelve el resultado de la llamada:

    // Suponiendo que authDataSource.login() devuelve Future<Paciente> o Future<PacienteModel>
    return authDataSource.login(datosLogin);

    // Si la llamada falla, es porque el Data Source devuelve Future<Map<String, dynamic>>,
    // pero el tipo del parámetro en .then() no es un Map. Revisa el tipo de retorno de:
    // authDataSource.login(datosLogin)
  }
}

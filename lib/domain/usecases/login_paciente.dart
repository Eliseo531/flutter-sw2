// Archivo: lib/domain/usecases/login_paciente.dart

import '../entities/paciente.dart';
import '../repositories/auth_repository.dart';

class LoginPaciente {
  final AuthRepository repository;

  LoginPaciente(this.repository);

  // El Map recibe {'documento': '...', 'contrasena': '...'}
  Future<Paciente> call(Map<String, String> datosLogin) async {
    return await repository.login(datosLogin);
  }
}

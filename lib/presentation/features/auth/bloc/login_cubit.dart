// Archivo: lib/presentation/features/auth/bloc/login_cubit.dart

import 'package:bloc/bloc.dart';
import 'login_state.dart'; // 💡 1. IMPORTAR LOS ESTADOS DESDE SU ARCHIVO SEPARADO
import '../../../../domain/entities/paciente.dart';
import '../../../../domain/usecases/login_paciente.dart';

// --- Cubit ---
class LoginCubit extends Cubit<LoginState> {
  final LoginPaciente loginPacienteUseCase;

  LoginCubit(this.loginPacienteUseCase) : super(LoginInitial());

  Future<void> login(String documento, String contrasena) async {
    emit(LoginLoading());
    try {
      final datos = {'documento': documento, 'contrasena': contrasena};

      final paciente = await loginPacienteUseCase.call(datos);

      // NOTA: Aquí podrías guardar el token en SharedPreferences
      emit(LoginSuccess(paciente));
    } catch (e) {
      // 💡 2. USAR EL NOMBRE DE ESTADO DEFINIDO EN login_state.dart
      // Asumiendo que definiste 'LoginError' en lugar de 'LoginFailure'
      emit(LoginError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}

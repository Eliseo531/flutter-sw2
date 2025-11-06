// Archivo: lib/injection.dart

import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';

// Importar todos los componentes de AUTH
import 'data/datasources/auth_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';

// 💡 IMPORTS AÑADIDOS PARA EL REGISTRO POR FOTO (Paciente Data Source)
import 'data/datasources/paciente_remote_datasource.dart'; // 💡 NUEVA IMPORTACIÓN

// Use Cases
import 'domain/usecases/registrar_paciente.dart';
import 'domain/usecases/login_paciente.dart';

// Cubits
import 'presentation/features/auth/bloc/registro_cubit.dart';
import 'presentation/features/auth/bloc/login_cubit.dart';

// 💡 Imports para SOLICITUDES (CU3)
import 'data/datasources/solicitud_remote_datasource.dart';
import 'data/repositories/solicitud_repository_impl.dart';
import 'domain/repositories/solicitud_repository.dart';
import 'domain/usecases/enviar_solicitud.dart';
import 'presentation/features/solicitudes/bloc/solicitud_cubit.dart';

// =======================================================
// 2. INICIALIZACIÓN DE DEPENDENCIAS CORE (HTTP Client)
// =======================================================
final http.Client httpClient = http.Client();

// 💡 CORRECCIÓN CRÍTICA: Inicializar Dio con BaseOptions para:
// 1. Aumentar el Timeout (por el OCR).
// 2. Asegurar la IP para el emulador (10.0.2.2).
final Dio dioClient = Dio(
  BaseOptions(
    // Usar 10.0.2.2 para el emulador de Android (si es tu caso)
    baseUrl: 'http://192.168.0.7:3000/api/v1',

    // Aumentar el tiempo de espera a 30 segundos (30000 ms) para operaciones lentas (OCR)
    connectTimeout: const Duration(milliseconds: 30000),
    receiveTimeout: const Duration(milliseconds: 30000),
  ),
);
// =======================================================
// 3. INYECCIÓN DE DEPENDENCIAS DEL MÓDULO DE AUTENTICACIÓN (AUTH)
// =======================================================

// --- 3.1: Componentes compartidos y de Registro (CU1) ---

// Datasource de Autenticación (Login, quizás registro manual)
final AuthRemoteDataSource authRemoteDatasource = AuthRemoteDataSourceImpl(
  client: httpClient,
);

// 💡 NUEVO DATASOURCE: PacienteRemoteDataSource (Necesario para el método OCR)
final PacienteRemoteDatasource pacienteRemoteDatasource =
    PacienteRemoteDatasourceImpl(
      dioClient, // Usa el cliente Dio, como definimos para el OCR
    );

// Repository
// 💡 CAMBIO CLAVE AQUÍ: El AuthRepositoryImpl ahora recibe ambos Data Sources
final AuthRepository authRepository = AuthRepositoryImpl(
  authDataSource: authRemoteDatasource,
  pacienteDataSource:
      pacienteRemoteDatasource, // 💡 INYECCIÓN CORRECTA DEL DATASOURCE DE OCR
);

// Use Case de Registro
final RegistrarPaciente registrarPacienteUseCase = RegistrarPaciente(
  authRepository,
);

// Cubit de Registro
// ⚠️ NOTA: Asumo que RegistroCubit utiliza el RegistrarPaciente Use Case.
// Si usa el AuthRepository directo, ajusta el constructor aquí.

final RegistroCubit registroCubit = RegistroCubit(registrarPacienteUseCase);

// --- 3.2: Componentes de Login (CU2) ---

// Use Case de Login
final LoginPaciente loginPacienteUseCase = LoginPaciente(authRepository);

// Cubit de Login
final LoginCubit loginCubit = LoginCubit(loginPacienteUseCase);

// =======================================================
// INYECCIÓN DE DEPENDENCIAS DEL MÓDULO DE SOLICITUDES (CU3)
// =======================================================

// Data Source
final SolicitudRemoteDataSource solicitudRemoteDatasource =
    SolicitudRemoteDataSourceImpl(dio: dioClient);

// Repository
final SolicitudRepository solicitudRepository = SolicitudRepositoryImpl(
  remoteDataSource: solicitudRemoteDatasource,
);

// Use Case
final EnviarSolicitud enviarSolicitudUseCase = EnviarSolicitud(
  solicitudRepository,
);

// Cubit
final SolicitudCubit solicitudCubit = SolicitudCubit(enviarSolicitudUseCase);

// =======================================================
// 4. MÁS ADELANTE: Otras dependencias...
// =======================================================

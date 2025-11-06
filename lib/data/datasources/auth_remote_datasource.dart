// Archivo: lib/data/datasources/auth_remote_datasource.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/paciente.dart';
import '../models/paciente_model.dart'; // Importa tu modelo
import 'package:dio/dio.dart';

abstract class AuthRemoteDataSource {
  Future<PacienteModel> registrarPacienteManual(
    Map<String, dynamic> datosRegistro,
  );

  Future<PacienteModel> registrarPacientePorFoto(String pathFotoCarnet);

  Future<PacienteModel> login(
    Map<String, String> datosLogin,
  ); // 💡 Método para Login
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;
  final String baseUrl = 'http://192.168.0.7:3000/api/v1';

  AuthRemoteDataSourceImpl({required this.client});

  // ... (Tu implementación de registrarPacienteManual)

  @override
  Future<PacienteModel> registrarPacienteManual(
    Map<String, dynamic> datosRegistro,
  ) async {
    final response = await client.post(
      Uri.parse('$baseUrl/registro/paciente/manual'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(datosRegistro),
    );

    if (response.statusCode == 201) {
      // Mapear la respuesta de éxito
      return PacienteModel.fromJson(json.decode(response.body));
    } else {
      // Manejar errores como 400 (duplicidad, etc.)
      throw Exception(
        json.decode(response.body)['mensaje'] ?? 'Fallo al registrar paciente.',
      );
    }
  }

  // 2. IMPLEMENTACIÓN CONCRETA DEL MÉTODO FALTANTE
  // ESTA ES LA SECCIÓN QUE RESUELVE EL ERROR DE COMPILACIÓN
  @override
  Future<PacienteModel> registrarPacientePorFoto(String pathFotoCarnet) async {
    // Implementación temporal, ya que el CU avanzado aún no tiene lógica de red.
    // Esto es NECESARIO para que la clase concrete (AuthRemoteDataSourceImpl) compile.
    return Future.error(
      Exception(
        'El registro por foto aún no está implementado en el Data Source.',
      ),
    );
  }

  @override
  Future<PacienteModel> login(Map<String, String> datosLogin) async {
    final response = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(datosLogin),
    );

    if (response.statusCode == 200) {
      return PacienteModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      throw Exception(
        json.decode(response.body)['mensaje'] ?? 'Credenciales incorrectas.',
      );
    } else {
      throw Exception(
        'Fallo al iniciar sesión. Código: ${response.statusCode}',
      );
    }
  }
}

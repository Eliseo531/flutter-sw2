// Archivo: lib/data/datasources/paciente_remote_datasource.dart

import 'package:dio/dio.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/registro_ocr_data.dart';

abstract class PacienteRemoteDatasource {
  Future<Map<String, dynamic>> postRegistroManual(Map<String, dynamic> datos);
  // 🛑 ELIMINADO: Se elimina el método postRegistroPorFoto obsoleto/incorrecto.
  Future<RegistroOcrData> procesarDocumentoOcr(String pathDocumento);
}

class PacienteRemoteDatasourceImpl implements PacienteRemoteDatasource {
  final Dio dio;

  PacienteRemoteDatasourceImpl(this.dio);

  @override
  Future<Map<String, dynamic>> postRegistroManual(
    Map<String, dynamic> datos,
  ) async {
    try {
      final response = await dio.post('/registro/paciente/manual', data: datos);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        final errorMessage =
            response.data['mensaje'] ?? 'Error desconocido en la API.';
        throw Exception(
          'Error en el registro: $errorMessage (Status: ${response.statusCode})',
        );
      }
    } on DioError catch (e) {
      throw Exception(
        'Fallo de conexión o servidor no disponible. Detalle: ${e.message}',
      );
    }
  }

  // 🛑 ELIMINADO el método postRegistroPorFoto aquí ya que era redundante.

  @override
  Future<RegistroOcrData> procesarDocumentoOcr(String pathDocumento) async {
    try {
      // 💡 ADAPTACIÓN PARA USAR DIO
      String fileName = pathDocumento.split('/').last;
      FormData formData = FormData.fromMap({
        // ✅ Nombre del campo clave para Node.js (Multer)
        "documento_identidad": await MultipartFile.fromFile(
          pathDocumento,
          filename: fileName,
        ),
      });

      // ✅ CORRECCIÓN FINAL: Usamos la ruta real de Node.js
      final response = await dio.post(
        '/registro/procesar-documento', // Endpoint real en server.js
        data: formData,
      );

      if (response.statusCode == 200) {
        final jsonResponse = response.data;
        return RegistroOcrData.fromJson(jsonResponse);
      } else {
        // Manejo del error 404 que se convierte en excepción en Dio
        final errorMessage =
            response.data['mensaje'] ?? 'Error desconocido en la API.';
        throw Exception(
          'Fallo en el OCR del documento: $errorMessage (Status: ${response.statusCode})',
        );
      }
    } on DioError catch (e) {
      // ⚠️ Capturamos el 404 de la excepción de Dio
      if (e.response?.statusCode == 404) {
        throw Exception(
          'Fallo de conexión al subir la foto (404 Not Found). Revise la URL o el servidor.',
        );
      }
      throw Exception(
        'Fallo de conexión o servidor no disponible. Detalle: ${e.message}',
      );
    }
  }
}

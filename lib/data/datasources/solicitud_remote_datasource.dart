// Archivo: lib/data/datasources/solicitud_remote_datasource.dart

import 'dart:io';
import 'package:dio/dio.dart'; // 💡 Usaremos Dio para la subida de archivos
import '../models/solicitud_model.dart';
import 'package:flutter/foundation.dart';
// ... (Necesitarás el SolicitudModel, créalo mapeando la Entidad)

abstract class SolicitudRemoteDataSource {
  Future<SolicitudModel> procesarOrden({
    required String pacienteId,
    required String imagePath,
  });
  Future<SolicitudModel> confirmarSolicitud(SolicitudModel solicitud);
}

class SolicitudRemoteDataSourceImpl implements SolicitudRemoteDataSource {
  final Dio dio;
  final String baseUrl = 'http://192.168.0.7:3000/api/v1';

  SolicitudRemoteDataSourceImpl({required this.dio});

  // 1. Envía el archivo para ser procesado por OCR (Endpoint: /solicitudes/procesar-orden)
  @override
  Future<SolicitudModel> procesarOrden({
    required String pacienteId,
    required String imagePath, // Ruta local de la imagen
  }) async {
    try {
      String fileName = imagePath.split('/').last;

      // 💡 Crear el cuerpo de la solicitud (Multipart Form Data)
      FormData formData = FormData.fromMap({
        "paciente_id": pacienteId,
        // 'orden_medica' es el nombre del campo que tu backend debe esperar.
        "orden_medica": await MultipartFile.fromFile(
          imagePath,
          filename: fileName,
        ),
      });

      // Enviar la solicitud POST
      final response = await dio.post(
        '$baseUrl/solicitudes/procesar-orden',
        data: formData,
      );

      if (response.statusCode == 200) {
        // Asumimos que el backend devuelve los datos extraídos por OCR
        return SolicitudModel.fromJson(response.data);
      } else {
        // Manejo de errores HTTP no 200
        throw Exception('Fallo al procesar OCR: ${response.data}');
      }
    } on DioException catch (e) {
      // Manejo de errores de red o del lado del cliente Dio
      String message = 'Error de red: ${e.message}';
      if (e.response != null) {
        message =
            'Error en el servidor: ${e.response!.statusCode} - ${e.response!.data}';
      }
      throw Exception(message);
    } catch (e) {
      // Manejo de otros errores (ej: archivo no encontrado)
      throw Exception('Error desconocido al procesar la imagen: $e');
    }
  }

  // 2. Confirma la solicitud final (JSON, no archivo)
  // 2. Implementación de la confirmación (JSON)
  @override
  Future<SolicitudModel> confirmarSolicitud(SolicitudModel solicitud) async {
    // 💡 Envía el JSON final al servidor después de que el paciente confirma/edita
    final response = await dio.post(
      '$baseUrl/solicitudes/confirmar',
      data: solicitud.toJson(),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return SolicitudModel.fromJson(response.data);
    } else {
      throw Exception('Fallo al confirmar la solicitud: ${response.data}');
    }
  }
}

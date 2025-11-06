// Archivo: lib/presentation/features/auth/pages/registro_documento_page.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../injection.dart';
import '../bloc/registro_cubit.dart';
import '../bloc/registro_state.dart'; // Asegúrate de que este archivo contiene RegistroState

// Importa la página de confirmación que crearás después
import 'confirmar_registro_page.dart';

class RegistroDocumentoPage extends StatelessWidget {
  static const routeName = '/registro-documento';

  const RegistroDocumentoPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos BlocProvider.value para obtener la instancia Singleton del Cubit
    return BlocProvider.value(
      value: registroCubit, // Obtenido desde lib/injection.dart
      child: const _RegistroDocumentoView(),
    );
  }
}

class _RegistroDocumentoView extends StatelessWidget {
  const _RegistroDocumentoView();

  // 1. Lógica para seleccionar la imagen y llamar al OCR
  Future<void> _processImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      final pathDocumento = pickedFile.path;
      // Llamar al Cubit para iniciar el proceso de OCR
      // El Cubit manejará la navegación o el estado de error
      context.read<RegistroCubit>().procesarDocumento(pathDocumento);
    }
  }

  // 2. Manejador de estados
  void _stateListener(BuildContext context, RegistroState state) {
    if (state is RegistroDataReady) {
      // Navegar a la pantalla de confirmación, pasando los datos del OCR
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ConfirmarRegistroPage(ocrData: state.ocrData),
        ),
      );
    } else if (state is RegistroError || state is RegistroFailure) {
      final String errorMessage = state is RegistroError
          ? state.error
          : (state as RegistroFailure).error;

      // Mostrar un diálogo o SnackBar con el error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error en el OCR: $errorMessage'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro Automático por Documento')),
      // BlocListener para manejar la navegación o errores fuera del build
      body: BlocListener<RegistroCubit, RegistroState>(
        listener: _stateListener,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Toma una foto clara de tu DNI o Cédula para el registro automático.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),

              // BlocBuilder para mostrar el estado de carga
              BlocBuilder<RegistroCubit, RegistroState>(
                builder: (context, state) {
                  if (state is RegistroProcessingOCR ||
                      state is RegistroLoading) {
                    return const Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 10),
                          Text('Procesando documento (OCR)...'),
                        ],
                      ),
                    );
                  }

                  // Botones para seleccionar o tomar foto
                  return Column(
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Tomar Foto'),
                        onPressed: () =>
                            _processImage(context, ImageSource.camera),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton.icon(
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Seleccionar de Galería'),
                        onPressed: () =>
                            _processImage(context, ImageSource.gallery),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Archivo: lib/presentation/features/solicitudes/pages/solicitud_examen_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../bloc/solicitud_cubit.dart';
import '../../../../domain/entities/paciente.dart';
import 'confirmar_datos_solicitud_page.dart';

class SolicitudExamenPage extends StatefulWidget {
  final Paciente paciente; // Recibimos el paciente del WelcomePage
  const SolicitudExamenPage({super.key, required this.paciente});

  @override
  State<SolicitudExamenPage> createState() => _SolicitudExamenPageState();
}

class _SolicitudExamenPageState extends State<SolicitudExamenPage> {
  final ImagePicker _picker = ImagePicker();
  String? _imagePath;

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
      // 💡 Paso 5: Llamar al Cubit para procesar la imagen (OCR)
      context.read<SolicitudCubit>().procesarImagen(
        widget.paciente.id,
        _imagePath!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitar Examen')),
      body: BlocConsumer<SolicitudCubit, SolicitudState>(
        listener: (context, state) {
          if (state is SolicitudError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
          }
          if (state is SolicitudDataReady) {
            // 💡 CORRECCIÓN CLAVE: Obtener el Cubit antes de construir la nueva ruta.
            // Este 'context' (el del listener) sí tiene acceso al Cubit.
            final solicitudCubitInstance = context.read<SolicitudCubit>();

            // NAVEGACIÓN A LA PANTALLA DE CONFIRMACIÓN
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => BlocProvider<SolicitudCubit>.value(
                  // Usamos el .value() para pasar la instancia EXISTENTE.
                  value: solicitudCubitInstance,
                  child: ConfirmarDatosSolicitudPage(
                    solicitudInicial: state.solicitud,
                  ),
                ),
              ),
            );
          }
        },

        builder: (context, state) {
          if (state is SolicitudProcessingOCR) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 10),
                  Text('Procesando OCR, subiendo imagen...'),
                ],
              ),
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text('Proporcione la orden médica:'),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Tomar Foto de la Orden'),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Subir Imagen desde Galería'),
                ),
                if (_imagePath != null && state is! SolicitudProcessingOCR)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Imagen seleccionada: ${_imagePath!.split('/').last}',
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Archivo: lib/presentation/features/auth/pages/registro_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart'; // NECESARIO para la cámara
import '../bloc/registro_cubit.dart';
import '../bloc/registro_state.dart'; // Importa todos los estados

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  // Controladores y formulario
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _apellidoController = TextEditingController();
  final TextEditingController _documentoController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();

  // Instancia de ImagePicker
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _documentoController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  // 1. CONEXIÓN AL CUBIT (Registro Manual)
  void _registrarManual() {
    if (_formKey.currentState!.validate()) {
      context.read<RegistroCubit>().registrarManual(
        _nombreController.text,
        _apellidoController.text,
        _documentoController.text,
        _telefonoController.text,
      );
    }
  }

  // 2. FUNCIÓN DE CÁMARA (Registro por Foto) - Llama al Cubit
  Future<void> _tomarFotoYRegistrar() async {
    // Abre la cámara para tomar una foto
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      // Llama al Cubit con la ruta del archivo para iniciar el proceso OCR
      context.read<RegistroCubit>().procesarDocumento(photo.path);
    } else {
      // El usuario canceló la selección
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Operación de cámara cancelada.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Paciente'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      // 3. MANEJO DE ESTADO CON BlocConsumer
      body: BlocConsumer<RegistroCubit, RegistroState>(
        listener: (context, state) {
          // --- MANEJO DE REGISTRO MANUAL ---
          if (state is RegistroSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.mensaje),
                backgroundColor: Colors.green,
              ),
            );
            // Aquí debes añadir la lógica de navegación
          } else if (state is RegistroFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.error}'),
                backgroundColor: Colors.red,
              ),
            );
          }
          // 🛑 NUEVO: MANEJO DE DATOS OCR LISTOS (RegistroDataReady)
          else if (state is RegistroDataReady) {
            // Rellenar los controladores con los datos extraídos
            _nombreController.text = state.ocrData.nombre_ocr ?? '';
            _apellidoController.text = state.ocrData.apellido_ocr ?? '';
            _documentoController.text = state.ocrData.nro_documento ?? '';

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Datos del carnet cargados con éxito. ¡Revise y complete!',
                ),
                backgroundColor: Colors.blue,
              ),
            );
          }
          // 🛑 NUEVO: MANEJO DE ERROR OCR
          else if (state is RegistroError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error en el OCR: ${state.error}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          // 🛑 AJUSTE DE ESTADOS DE CARGA
          final isLoadingManual = state is RegistroLoading;
          final isProcessingOcr = state is RegistroProcessingOCR;

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // --- Opción 1: Registro por Foto de Carnet (OCR) ---
                    const Text(
                      'Opción Rápida: Usar foto de carnet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      // Deshabilitar si está cargando (manual O OCR)
                      onPressed: isLoadingManual || isProcessingOcr
                          ? null
                          : _tomarFotoYRegistrar,
                      icon: isProcessingOcr
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.camera_alt),
                      label: Text(
                        isProcessingOcr
                            ? 'Procesando Documento...'
                            : 'Tomar Foto de Carnet (Registro Automático)',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isLoadingManual || isProcessingOcr
                            ? Colors.grey
                            : Colors.blueAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 5,
                      ),
                    ),
                    const Divider(
                      height: 50,
                      thickness: 2,
                      color: Colors.black26,
                    ),

                    // --- Opción 2: Registro Manual ---
                    const Text(
                      'O ingrese sus datos manualmente:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _buildTextFormField(
                            _nombreController,
                            'Nombre Completo',
                            Icons.person,
                          ),

                          _buildTextFormField(
                            _apellidoController,
                            'Apellido',
                            Icons.person,
                          ),
                          _buildTextFormField(
                            _documentoController,
                            'Nro. Documento',
                            Icons.credit_card,
                            TextInputType.number,
                          ),
                          _buildTextFormField(
                            _telefonoController,
                            'Teléfono / WhatsApp',
                            Icons.phone,
                            TextInputType.phone,
                          ),

                          const SizedBox(height: 30),
                          ElevatedButton(
                            // Deshabilitar si está cargando (manual O OCR)
                            onPressed: isLoadingManual || isProcessingOcr
                                ? null
                                : _registrarManual,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isLoadingManual || isProcessingOcr
                                  ? Colors.grey
                                  : Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 5,
                            ),
                            child: const Text(
                              'Registrar',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Indicador de Carga (Overlay para Registro Manual)
              if (isLoadingManual)
                Container(
                  color: Colors.black45, // Oscurece el fondo mientras carga
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // Widget auxiliar para los campos de texto
  Widget _buildTextFormField(
    TextEditingController controller,
    String label,
    IconData icon, [
    TextInputType keyboardType = TextInputType.text,
  ]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueGrey),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.blueGrey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
          ),
        ),
        validator: (value) =>
            value!.isEmpty ? 'El campo $label es requerido' : null,
      ),
    );
  }
}

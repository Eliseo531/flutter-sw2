// Archivo: lib/presentation/features/auth/pages/confirmar_registro_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/registro_ocr_data.dart'; // Importa la Entidad
import '../bloc/registro_cubit.dart';
import '../bloc/registro_state.dart'; // Importa los Estados
import 'package:app_laboratorio/injection.dart';

// 💡 CORRECCIÓN: Importar la página de Login (o la que uses para iniciar sesión)
// Ajusta la ruta a la ubicación real de tu LoginPage.
import 'login_page.dart'; // Asumiendo que LoginPage está en la misma carpeta

class ConfirmarRegistroPage extends StatelessWidget {
  static const routeName = '/confirmar-registro';

  final RegistroOcrData ocrData;

  const ConfirmarRegistroPage({super.key, required this.ocrData});

  @override
  Widget build(BuildContext context) {
    // Usamos BlocProvider.value para obtener la instancia Singleton del Cubit
    return BlocProvider.value(
      value: registroCubit, // Instancia obtenida de lib/injection.dart
      child: _ConfirmarRegistroView(ocrData: ocrData),
    );
  }
}

class _ConfirmarRegistroView extends StatefulWidget {
  final RegistroOcrData ocrData;

  const _ConfirmarRegistroView({required this.ocrData});

  @override
  State<_ConfirmarRegistroView> createState() => _ConfirmarRegistroViewState();
}

class _ConfirmarRegistroViewState extends State<_ConfirmarRegistroView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nombreController;
  late TextEditingController _apellidoController;
  late TextEditingController _documentoController;
  late TextEditingController _telefonoController;

  @override
  void initState() {
    super.initState();
    // 💡 CORRECCIÓN: Usar los getters limpios (nombre, apellido, documento)
    // definidos en la entidad (si los implementaste como sugerí).
    // Si no implementaste los getters, usa los nombres originales: ocrData.nombreOcr, etc.
    _nombreController = TextEditingController(text: widget.ocrData.nombre);
    _apellidoController = TextEditingController(text: widget.ocrData.apellido);
    _documentoController = TextEditingController(
      text: widget.ocrData.documento,
    );

    // Inicializar el teléfono con el valor de la entidad (que puede ser null)
    _telefonoController = TextEditingController(
      text: widget.ocrData.telefono ?? '',
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _documentoController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  void _confirmarRegistro() {
    if (_formKey.currentState!.validate()) {
      // Llamamos al método manual temporalmente:
      context.read<RegistroCubit>().registrarManual(
        _nombreController.text,
        _apellidoController.text,
        _documentoController.text,
        _telefonoController.text,
      );
    }
  }

  // 3. Manejador de estados para la navegación final
  void _stateListener(BuildContext context, RegistroState state) {
    if (state is RegistroSuccess) {
      // Registro final exitoso: Navegar al Login (CORREGIDO)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.mensaje)));

      // 💡 CORRECCIÓN: Navegar a la página de Login
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ), // Navega a LoginPage
        (Route<dynamic> route) => false,
      );
    } else if (state is RegistroFailure) {
      // Error final: Mostrar mensaje
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fallo en el registro final: ${state.error}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar Datos (OCR)')),
      body: BlocListener<RegistroCubit, RegistroState>(
        listener: _stateListener,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Revisa y edita los datos extraídos por el OCR si es necesario. Estos serán los datos de tu paciente.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 30),

                // ... (TextFormFields se mantienen igual)
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (value) =>
                      value!.isEmpty ? 'El nombre es obligatorio' : null,
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _apellidoController,
                  decoration: const InputDecoration(labelText: 'Apellido'),
                  validator: (value) =>
                      value!.isEmpty ? 'El apellido es obligatorio' : null,
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _documentoController,
                  decoration: const InputDecoration(
                    labelText: 'Nro. Documento',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value!.isEmpty ? 'El documento es obligatorio' : null,
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _telefonoController,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  keyboardType: TextInputType.phone,
                  validator: (value) =>
                      value!.isEmpty ? 'El teléfono es obligatorio' : null,
                ),
                const SizedBox(height: 40),

                // Botón de Confirmación
                BlocBuilder<RegistroCubit, RegistroState>(
                  builder: (context, state) {
                    final isLoading = state is RegistroLoading;
                    return ElevatedButton(
                      onPressed: isLoading ? null : _confirmarRegistro,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Confirmar Registro',
                              style: TextStyle(fontSize: 18),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

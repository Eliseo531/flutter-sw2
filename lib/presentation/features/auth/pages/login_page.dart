// Archivo: lib/presentation/features/auth/pages/login_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/login_cubit.dart';

// Importa las dependencias necesarias
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/login_cubit.dart'; // Tu cubit
import '../bloc/login_state.dart'; // Tus estados (asumo que tienes un archivo state)

import '../../welcome/pages/welcome_page.dart'; // 💡 IMPORTAR LA NUEVA VISTA

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _documentoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();

  @override
  void dispose() {
    _documentoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  void _iniciarSesion() {
    if (_formKey.currentState!.validate()) {
      context.read<LoginCubit>().login(
        _documentoController.text,
        _contrasenaController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio de Sesión'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => WelcomePage(paciente: state.paciente),
              ),
            );
            // 💡 Navegación: Redirigir a la pantalla principal de la app
            // Navigator.of(context).pushReplacementNamed('/home');
          } else if (state is LoginError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Fallo al iniciar sesión: ${state.error}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is LoginLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(30.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Icon(
                    Icons.medical_services_outlined,
                    size: 80,
                    color: Colors.blueAccent,
                  ),
                  const SizedBox(height: 20),

                  // Campo Documento
                  _buildTextFormField(
                    _documentoController,
                    'Nro. Documento (Usuario)',
                    Icons.person,
                    keyboardType: TextInputType.number,
                  ),

                  // Campo Contraseña
                  _buildTextFormField(
                    _contrasenaController,
                    'Contraseña (Temporal: 1234)',
                    Icons.lock,
                    keyboardType: TextInputType.text,
                    isPassword: true,
                  ),

                  const SizedBox(height: 30),

                  // Botón Login
                  ElevatedButton(
                    onPressed: isLoading ? null : _iniciarSesion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isLoading
                          ? Colors.grey
                          : Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Iniciar Sesión',
                            style: TextStyle(fontSize: 18),
                          ),
                  ),

                  const SizedBox(height: 20),

                  // Enlace a Registro
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            // Usa la ruta nombrada, sin importar la clase RegistroPage
                            Navigator.of(context).pushNamed('/registro_page');
                          },
                    child: const Text('¿No tienes cuenta? Regístrate aquí'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Widget auxiliar para los campos de texto
  Widget _buildTextFormField(
    TextEditingController controller,
    String label,
    IconData icon, {
    // 💡 CAMBIO CLAVE: Usamos {} para parámetros nombrados opcionales.
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: isPassword, // Ocultar texto si es contraseña
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueGrey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'El campo $label es requerido';
          }
          if (keyboardType == TextInputType.number &&
              !RegExp(r'^[0-9]+$').hasMatch(value)) {
            return 'Solo se permiten dígitos.';
          }
          return null;
        },
      ),
    );
  }
}

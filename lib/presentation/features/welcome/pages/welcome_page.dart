// Archivo: lib/presentation/features/welcome/pages/welcome_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Para BlocProvider
import '../../../../domain/entities/paciente.dart';

// ⚠️ Usaremos el nombre del paquete para la inyección para evitar errores de ruta (como el de 'image_408899.png')
import 'package:app_laboratorio/injection.dart';
import '../../solicitudes/bloc/solicitud_cubit.dart';
import '../../solicitudes/pages/solicitud_examen_page.dart';

class WelcomePage extends StatelessWidget {
  // Recibimos los datos del Paciente como argumento
  final Paciente paciente;

  const WelcomePage({super.key, required this.paciente});

  @override
  Widget build(BuildContext context) {
    // Concatenamos Nombre y Apellido de forma segura, usando cadena vacía si el apellido es null.
    // Esto resuelve el error de "Sin Nombre" si el campo nombre está bien mapeado.
    final String nombreCompletoSeguro =
        '${paciente.nombreCompleto} ${paciente.apellido ?? ''}'.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bienvenido'),
        // Botón de Logout (opcional)
        // actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () { /* Lógica de logout */ })],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.health_and_safety, size: 80, color: Colors.blue),
              const SizedBox(height: 20),

              // 1. Muestra el nombre corregido. Usamos un valor por defecto si todo falla.
              Text(
                '¡Hola, ${nombreCompletoSeguro.isEmpty ? 'Paciente' : nombreCompletoSeguro}!',
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Nro. Documento: ${paciente.documentoIdentidad}',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // --- Botones de Funcionalidad ---

              // Botón para ver resultados (CU4 futuro)
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Navegar a Consulta de Resultados (CU4)'),
                    ),
                  );
                },
                icon: const Icon(Icons.list_alt),
                label: const Text('Ver Mis Resultados'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),

              const SizedBox(height: 15),

              // 2. Botón para Solicitar Examen (CU3)
              ElevatedButton.icon(
                onPressed: () {
                  // Navegamos inyectando el SolicitudCubit para el CU3
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BlocProvider<SolicitudCubit>.value(
                        // Usamos la instancia singleton creada en injection.dart
                        value: solicitudCubit,
                        // Pasamos el objeto paciente
                        child: SolicitudExamenPage(paciente: paciente),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.description),
                label: const Text('Solicitar Examen'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.lightBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

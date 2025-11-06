// Archivo: lib/presentation/features/solicitudes/pages/confirmar_datos_solicitud_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/entities/solicitud.dart';
import '../bloc/solicitud_cubit.dart';

class ConfirmarDatosSolicitudPage extends StatefulWidget {
  final Solicitud solicitudInicial; // Datos pre-rellenados por OCR

  const ConfirmarDatosSolicitudPage({
    super.key,
    required this.solicitudInicial,
  });

  @override
  State<ConfirmarDatosSolicitudPage> createState() =>
      _ConfirmarDatosSolicitudPageState();
}

class _ConfirmarDatosSolicitudPageState
    extends State<ConfirmarDatosSolicitudPage> {
  // Controladores para los campos de texto editables
  late TextEditingController _medicoController;
  late TextEditingController _tipoExamenController;
  late TextEditingController _fechaController;
  late TextEditingController
  _observacionesController; // Si manejas observaciones

  @override
  void initState() {
    super.initState();
    // Inicializar los controladores con los datos recibidos del OCR
    _medicoController = TextEditingController(
      text: widget.solicitudInicial.medicoSolicitante,
    );
    _tipoExamenController = TextEditingController(
      text: widget.solicitudInicial.tipoExamen,
    );
    _fechaController = TextEditingController(
      text: widget.solicitudInicial.fechaSolicitud,
    );
    // Asumiendo que "observaciones" podría ser parte de Solicitud o TipoExamen
    _observacionesController = TextEditingController(
      text: '',
    ); // Ajusta si tienes campo de observaciones en Solicitud
  }

  @override
  void dispose() {
    _medicoController.dispose();
    _tipoExamenController.dispose();
    _fechaController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  // Método para construir la solicitud final con los datos editados
  Solicitud _buildFinalSolicitud() {
    return Solicitud(
      id: widget.solicitudInicial.id,
      pacienteId: widget.solicitudInicial.pacienteId,
      medicoSolicitante: _medicoController.text,
      tipoExamen: _tipoExamenController.text,
      fechaSolicitud: _fechaController.text,
      estado:
          'PENDIENTE DE REVISION', // Estado final después de la confirmación
      imageUrl: widget.solicitudInicial.imageUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar Solicitud')),
      body: BlocListener<SolicitudCubit, SolicitudState>(
        listener: (context, state) {
          if (state is SolicitudError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error al confirmar: ${state.error}')),
            );
          } else if (state is SolicitudConfirmed) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.mensaje)));
            // 💡 Navegar de vuelta a WelcomePage o a un resumen de solicitudes
            Navigator.of(context).popUntil(
              (route) => route.isFirst,
            ); // Vuelve a la primera pantalla (Welcome)
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Revisa los datos extraídos y edita si es necesario:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _medicoController,
                decoration: const InputDecoration(
                  labelText: 'Médico Solicitante',
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _tipoExamenController,
                decoration: const InputDecoration(labelText: 'Tipo de Examen'),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _fechaController,
                decoration: const InputDecoration(
                  labelText: 'Fecha de Solicitud',
                ),
                onTap: () async {
                  // Opcional: Selector de fecha
                  FocusScope.of(
                    context,
                  ).requestFocus(new FocusNode()); // Ocultar teclado
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate:
                        DateTime.tryParse(_fechaController.text) ??
                        DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate != null) {
                    _fechaController.text = pickedDate.toIso8601String().split(
                      'T',
                    )[0]; // Formato YYYY-MM-DD
                  }
                },
              ),
              const SizedBox(height: 15),
              // Opcional: Campo para observaciones
              TextFormField(
                controller: _observacionesController,
                decoration: const InputDecoration(
                  labelText: 'Observaciones (opcional)',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 30),

              Center(
                child: BlocBuilder<SolicitudCubit, SolicitudState>(
                  builder: (context, state) {
                    return ElevatedButton.icon(
                      onPressed: state is! SolicitudProcessingOCR
                          ? () {
                              // Llamar al Cubit para confirmar la solicitud
                              context.read<SolicitudCubit>().confirmarDatos(
                                _buildFinalSolicitud(),
                              );
                            }
                          : null, // Deshabilitar si está procesando
                      icon: state is SolicitudProcessingOCR
                          ? const CircularProgressIndicator.adaptive(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            )
                          : const Icon(Icons.check),
                      label: Text(
                        state is SolicitudProcessingOCR
                            ? 'Confirmando...'
                            : 'Confirmar Solicitud',
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

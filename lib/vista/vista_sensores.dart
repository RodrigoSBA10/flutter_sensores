import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sensores/vista/view_model/sensores_viewmodel.dart';
import 'package:provider/provider.dart';

class SensorsView extends StatefulWidget {
  const SensorsView({super.key});

  @override
  State<SensorsView> createState() => _SensorsViewState();
}

// Clase para el estado del widget SensorsView que contiene el mapa de datos
class _SensorsViewState extends State<SensorsView> {
  // Mapa para almacenar los datos actuales de cada sensor
  final Map<String, String> _sensorData = {
    'Acelerómetro': 'Esperando datos...',
    'Giroscopio': 'Esperando datos...',
    'Magnetómetro': 'Esperando datos...',
    'Barómetro': 'Esperando datos...',
  };

  @override
  void initState() {
    super.initState();
    // Ejecuta el escaneo inmediatamente al cargar la pantall
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SensorsViewModel>().checkSensors();
    });
  }

  // Función para mostrar datos del sensor en un diálogo
  void _showSensorData(String sensorName, String data) {
    // Mostrar diálogo
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(sensorName),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'Datos del sensor:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(data),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  // Función para iniciar la lectura de un sensor específico
  void _startSensorReading(String sensorName, Stream stream) {
    final viewModel = context.read<SensorsViewModel>();

    // Verificar si el sensor está disponible
    if (!viewModel.availableSensors[sensorName]!) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$sensorName no está disponible en este dispositivo'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Mostrar loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Leyendo $sensorName...'),
            ],
          ),
        );
      },
    );

    // Suscribirse al stream del sensor por 2 segundos
    StreamSubscription? subscription;
    subscription = stream.listen(
          (event) {
        // Formatear los datos según el tipo de sensor
        String formattedData;
        if (sensorName == 'Barómetro') {
          formattedData = 'Presión: ${event.pressure.toStringAsFixed(2)} hPa';
        } else {
          formattedData = 'X: ${event.x.toStringAsFixed(3)}\nY: ${event.y.toStringAsFixed(3)}\nZ: ${event.z.toStringAsFixed(3)}';
        }

        // Actualizar el mapa de datos
        setState(() {
          _sensorData[sensorName] = formattedData;
        });

        // Cerrar el diálogo de loading
        Navigator.pop(context);

        // Mostrar los datos
        _showSensorData(sensorName, formattedData);

        // Cancelar la suscripción después de obtener los datos
        subscription?.cancel();
      },
      onError: (error) {
        Navigator.pop(context); // Cerrar loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al leer $sensorName: $error'),
            backgroundColor: Colors.red,
          ),
        );
        subscription?.cancel();
      },
      cancelOnError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SensorsViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Escaner de Sensores (MVVM)')),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        children: viewModel.availableSensors.entries.map((entry) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    entry.value ? Icons.check_circle : Icons.cancel,
                    color: entry.value ? Colors.green : Colors.red,
                  ),
                  title: Text(entry.key),
                  subtitle: Text(
                    entry.value ? 'Hardware compatible' : 'No soportado',
                  ),
                  trailing: entry.value
                      ? ElevatedButton.icon(
                    onPressed: () {
                      // Obtener el stream según el sensor
                      Stream stream;
                      switch (entry.key) {
                        case 'Acelerómetro':
                          stream = viewModel.getAccelerometerStream();
                          break;
                        case 'Giroscopio':
                          stream = viewModel.getGyroscopeStream();
                          break;
                        case 'Magnetómetro':
                          stream = viewModel.getMagnetometerStream();
                          break;
                        case 'Barómetro':
                          stream = viewModel.getBarometerStream();
                          break;
                        default:
                          return;
                      }
                      _startSensorReading(entry.key, stream);
                    },
                    label: const Text('Leer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  )
                      : null,
                ),
                // Mostrar el último dato leído del sensor
                if (entry.value)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Última lectura:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _sensorData[entry.key]!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _sensorData.updateAll((key, value) => 'Esperando datos...');
          });
          viewModel.checkSensors();
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
import 'package:flutter_sensores/modelo/datos_giroscopio.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../modelo/datos_acelerometro.dart';
import '../modelo/datos_barometro.dart';
import '../modelo/datos_magnetometro.dart';
import 'sensores_servicio.dart';

class SensorsPlusService implements ISensorsService {
  @override
  Stream<AcelerometroData> getAccelerometerStream() {
    return accelerometerEventStream().map((event) =>
        AcelerometroData(x: event.x,
            y:event.y,
            z:event.z)
    );
  }

  @override
  Stream<GiroscopioData> getGyroscopeStream() {
    return gyroscopeEventStream().map((event) =>
        GiroscopioData(x: event.x,
            y:event.y,
            z:event.z)
    );
  }

  @override
  Stream<MagnetometroData> getMagnetometerStream(){
    return magnetometerEventStream().map((event) =>
        MagnetometroData(x: event.x,
            y:event.y,
            z:event.z)
    );
  }

  @override
  Stream<BarometroData> getBarometerStream() {
    return barometerEventStream().map((event) =>
        BarometroData(pressure: event.pressure)
    );
  }
}
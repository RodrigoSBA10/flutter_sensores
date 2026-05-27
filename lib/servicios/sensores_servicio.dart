import '../modelo/datos_acelerometro.dart';

abstract class ISensorsService {
  Stream<AcelerometroData> getAccelerometerStream();
  Stream<dynamic> getGyroscopeStream();
  Stream<dynamic> getMagnetometerStream();
  Stream<dynamic> getBarometerStream();
}
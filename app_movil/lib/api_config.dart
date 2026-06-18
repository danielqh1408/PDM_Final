// lib/api_config.dart
import 'dart:io' show Platform;

class ApiConfig {
  // Recuerda que expusimos la API en el puerto 8050 en Docker
  static String get baseUrl {
    if (Platform.isAndroid) {
      // El emulador de Android ve a tu máquina host (localhost) a través de esta IP mágica
      return 'http://10.0.2.2:8050/api';
    } else if (Platform.isIOS) {
      // El simulador de iOS corre directamente en el host, por lo que localhost funciona
      return 'http://127.0.0.1:8050/api';
    } else {
      // Por si acaso corres en web o desktop durante las pruebas
      return 'http://localhost:8050/api'; 
    }
  }
}
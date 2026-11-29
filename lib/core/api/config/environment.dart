import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class Environment {
  static String get apiBaseUrl => dotenv.get('API_BASE_URL', fallback: '');

  static String get appEnvironment =>
      dotenv.get('APP_ENV', fallback: 'development');

  static bool get enableNetworkLogs =>
      _parseBool(dotenv.get('ENABLE_NETWORK_LOGS', fallback: 'false'));

  static Duration get connectTimeout => Duration(
    milliseconds: _parseInt(
      dotenv.get('API_CONNECT_TIMEOUT_MS', fallback: '15000'),
      defaultValue: 15000,
    ),
  );

  static Duration get receiveTimeout => Duration(
    milliseconds: _parseInt(
      dotenv.get('API_RECEIVE_TIMEOUT_MS', fallback: '30000'),
      defaultValue: 30000,
    ),
  );

  static Duration get sendTimeout => Duration(
    milliseconds: _parseInt(
      dotenv.get('API_SEND_TIMEOUT_MS', fallback: '30000'),
      defaultValue: 30000,
    ),
  );

  static String get applicationCode =>
      dotenv.get('APPLICATION_CODE', fallback: 'rw.umo.bars.portal');

  static String get defaultPassword =>
      dotenv.get('DEFAULT_PASSWORD', fallback: '');

  static String get secretKey => dotenv.get('SECRET_KEY', fallback: '');

  static String get iremboPayPublicKey =>
      dotenv.get('IREMBOPAY_PUBLIC_KEY', fallback: '');

  static bool _parseBool(String value) {
    return value.trim().toLowerCase() == 'true';
  }

  static int _parseInt(String value, {required int defaultValue}) {
    return int.tryParse(value.trim()) ?? defaultValue;
  }
}

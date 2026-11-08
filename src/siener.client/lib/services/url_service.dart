import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:siener.client/services/settings_service.dart';

class UrlService {
  final SettingsService _settingsService = SettingsService();
  
  String _serverEnvKey(String server) {
    return 'SERVER_URL_${server.toUpperCase().replaceAll('-', '_')}';
  }
  
  String getServerUrlFromEnv(String server) {
    final envKey = _serverEnvKey(server);
    if (dotenv.env.containsKey(envKey)) {
      return dotenv.get(envKey);
    }
    return 'https://$server';
  }

  Future<String> getApiBaseUrl() async {
    final server = await _settingsService.getServer();
    final serverUrl = getServerUrlFromEnv(server);
    final port = dotenv.get('API_BASE_PORT');
    return '$serverUrl:$port';
  }

  Future<String> getWhepBaseUrl() async {
    final server = await _settingsService.getServer();
    final serverUrl = getServerUrlFromEnv(server);
    final port = dotenv.get('WEB_RTC_PORT');
    return '$serverUrl:$port';
  }
}
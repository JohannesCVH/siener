import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _serverKey = 'server';
  static const String _serverUrlPrefix = 'SERVER_URL_';

  List<String> getAvailableServers() {
    final servers = <String>[];
    for (final key in dotenv.env.keys) {
      if (key.startsWith(_serverUrlPrefix)) {
        final server = key
            .substring(_serverUrlPrefix.length)
            .toLowerCase()
            .replaceAll('_', '-');
        if (server.isNotEmpty && !servers.contains(server)) {
          servers.add(server);
        }
      }
    }
    if (servers.isEmpty) {
      throw StateError(
        'No servers configured. Add SERVER_URL_* entries to .env.',
      );
    }
    return servers;
  }

  Future<String> getServer() async {
    final prefs = await SharedPreferences.getInstance();
    final servers = getAvailableServers();
    final savedServer = prefs.getString(_serverKey);
    if (savedServer != null && servers.contains(savedServer)) {
      return savedServer;
    }
    return servers.first;
  }

  Future<void> setServer(String server) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverKey, server);
  }

  String _serverEnvKey(String server) {
    return '$_serverUrlPrefix${server.toUpperCase().replaceAll('-', '_')}';
  }

  String getServerUrlFromEnv(String server) {
    final envKey = _serverEnvKey(server);
    if (dotenv.env.containsKey(envKey)) {
      return dotenv.get(envKey);
    }
    return 'https://$server';
  }

  Future<String> getApiBaseUrl() async {
    final server = await getServer();
    final serverUrl = getServerUrlFromEnv(server);
    final port = dotenv.get('API_BASE_PORT');
    return '$serverUrl:$port';
  }

  Future<String> getWhepBaseUrl() async {
    final server = await getServer();
    final serverUrl = getServerUrlFromEnv(server);
    final port = dotenv.get('WEB_RTC_PORT');
    return '$serverUrl:$port';
  }
}

import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:siener.client/http_client.dart';
import 'package:siener.client/logger.dart';
import 'package:siener.client/services/url_service.dart';

class FcmService {
  final UrlService _urlService = UrlService();

  Future<void> registerToken() async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token == null) {
        logError(FcmService, 'registerToken', 'FCM token is null.');
        return;
      }

      logMessage(FcmService, 'registerToken', 'Retrieved FCM Token: $token');

      final client = await getHttpClientWithCert();
      final baseUrl = await _urlService.getApiBaseUrl();
      final response = await client.post(
        Uri.parse('$baseUrl/api/Notification/RegisterToken'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        logMessage(FcmService, 'registerToken', 'Successfully registered FCM token with API.');
      } else {
        logError(FcmService, 'registerToken', 'Failed to register token. Status: ${response.statusCode}');
      }
    } catch (e) {
      logError(FcmService, 'registerToken', 'Exception while registering FCM token: $e');
    }
  }
}
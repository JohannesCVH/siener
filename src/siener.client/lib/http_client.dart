import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:siener.client/services/settings_service.dart';

Future<http.Client> getHttpClientWithCert() async {
  final settingsService = SettingsService();
  final server = await settingsService.getServer();
  final certPath = './assets/certs/${server}_rootCA.pem';
  final certData = await rootBundle.load(certPath);

  final secContext = SecurityContext(withTrustedRoots: false);
  secContext.setTrustedCertificatesBytes(certData.buffer.asUint8List());

  final httpClient = HttpClient(context: secContext);
  return IOClient(httpClient);
}
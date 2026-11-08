import 'dart:convert';
import 'dart:typed_data';

import 'package:siener.client/http_client.dart';
import 'package:siener.client/logger.dart';
import 'package:siener.client/models/camera.dart';
import 'package:siener.client/services/url_service.dart';

class CameraService {
  final UrlService _urlService = UrlService();

  Future<List<Camera>?> fetchCameras() async {
    final client = await getHttpClientWithCert();

    try {
      final baseUrl = await _urlService.getApiBaseUrl();
      final response = await client.get(Uri.parse('$baseUrl/api/Camera/Streams'));

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => Camera.fromJson(item)).toList();
      }
    } catch (e) {
      logError(CameraService, 'fetchCameras', 'Failed to load cameras: $e');
    }

    return null;
  }

  Future<String> getThumbnailUrl(String cameraName) async {
    final baseUrl = await _urlService.getApiBaseUrl();
    final url = '$baseUrl/api/Camera/GetThumbnail/$cameraName';
    logMessage(CameraService, 'getThumbnailUrl', 'Generated thumbnail URL: $url');
    return url;
  }

  Future<Uint8List?> getThumbnailBytes(String cameraName) async {
    final client = await getHttpClientWithCert();
    try {
      final thumbnailUrl = await getThumbnailUrl(cameraName.split('_').first);
      final response = await client.get(Uri.parse(thumbnailUrl));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
    } catch (e) {
      logError(CameraService, 'getThumbnailBytes', 'Failed: $e');
    }
    return null;
  }
}
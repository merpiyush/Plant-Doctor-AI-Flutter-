import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/scan_history_model.dart';
import 'api_client.dart';

/// Scan history for the logged-in user, stored in MySQL (plant_scans table)
/// with the photo saved on the server. Each user only sees their own scans.
class ScanHistoryService {
  static final ValueNotifier<int> historyVersion = ValueNotifier<int>(0);

  // Images are downloaded once per URL and kept in memory.
  static final Map<String, Uint8List> _imageCache = {};

  static String _dateText(String? iso) {
    final dt = DateTime.tryParse(iso ?? '')?.toLocal();
    if (dt == null) return '';
    final now = DateTime.now();
    final time = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today, $time';
    if (diff == 1) return 'Yesterday, $time';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]}, $time';
  }

  static Future<ScanHistoryModel> _fromJson(Map<String, dynamic> m) async {
    final status = (m['status'] as String?) ?? 'Healthy';
    final url = (m['imageUrl'] as String?) ?? '';

    Uint8List? bytes = _imageCache[url];
    if (bytes == null && url.isNotEmpty) {
      final downloaded = await ApiClient.downloadBytes(url);
      if (downloaded != null) {
        bytes = Uint8List.fromList(downloaded);
        _imageCache[url] = bytes;
      }
    }

    return ScanHistoryModel(
      id: (m['id'] as String?) ?? '',
      plantName: (m['plantName'] as String?) ?? 'Plant',
      scientificName: (m['scientificName'] as String?) ?? '',
      dateText: _dateText(m['scannedAt'] as String?),
      status: status,
      diseaseName: (m['diseaseName'] as String?) ?? '',
      confidence: (m['confidence'] as num?)?.toInt() ?? 0,
      description: (m['description'] as String?) ?? '',
      treatments: ((m['treatments'] as List?) ?? const []).map((e) => e.toString()).toList(),
      watering: (m['watering'] as String?) ?? '',
      sunlight: (m['sunlight'] as String?) ?? '',
      temperature: (m['temperature'] as String?) ?? '',
      humidity: (m['humidity'] as String?) ?? '',
      icon: status == 'Healthy'
          ? Icons.eco
          : (status == 'Warning' ? Icons.warning_amber_rounded : Icons.bug_report),
      imageBase64: bytes != null ? base64Encode(bytes) : '',
    );
  }

  /// Loads the current user's scans (newest first). Returns [] if not reachable.
  static Future<List<ScanHistoryModel>> getHistory() async {
    try {
      final data = await ApiClient.get('/scans');
      final list = (data['scans'] as List?) ?? const [];
      return await Future.wait(list.map((e) => _fromJson(e as Map<String, dynamic>)));
    } on ApiException {
      return [];
    }
  }

  /// Uploads the photo + AI result to the server (saved in MySQL).
  /// Throws [ApiException] if saving fails.
  static Future<void> addScan({
    required String plantName,
    required String scientificName,
    required bool isHealthy,
    required String diseaseName,
    required int confidence,
    required String description,
    required List<String> treatments,
    required String watering,
    required String sunlight,
    required String temperature,
    required String humidity,
    String selectedPlant = '',
    String source = '',
    Uint8List? imageBytes,
  }) async {
    if (imageBytes == null) {
      throw const ApiException('No image to save.');
    }
    await ApiClient.postMultipart(
      '/scans',
      fileField: 'image',
      fileName: 'scan_${DateTime.now().millisecondsSinceEpoch}.jpg',
      fileBytes: imageBytes,
      fields: {
        'plantName': plantName,
        'scientificName': scientificName,
        'isHealthy': isHealthy.toString(),
        'diseaseName': diseaseName,
        'confidence': confidence.toString(),
        'description': description,
        'treatments': jsonEncode(treatments),
        'watering': watering,
        'sunlight': sunlight,
        'temperature': temperature,
        'humidity': humidity,
        'selectedPlant': selectedPlant,
        'source': source,
      },
    );
    historyVersion.value++;
  }
}

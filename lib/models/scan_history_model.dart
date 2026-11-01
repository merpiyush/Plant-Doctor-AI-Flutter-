import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Model representing a persisted Scan History entry (per user)
class ScanHistoryModel {
  final String id;
  final String plantName;
  final String scientificName;
  final String dateText;
  final String status; // 'Healthy', 'Warning', 'Disease'
  final String diseaseName;
  final int confidence;
  final String description;
  final List<String> treatments;
  final String watering;
  final String sunlight;
  final String temperature;
  final String humidity;
  final IconData icon;
  final String image; // Optional asset path
  final String imageBase64; // Captured/picked image stored as base64

  const ScanHistoryModel({
    required this.id,
    required this.plantName,
    this.scientificName = '',
    required this.dateText,
    required this.status,
    this.diseaseName = '',
    this.confidence = 95,
    this.description = '',
    this.treatments = const [],
    this.watering = 'Every 2-3 Days',
    this.sunlight = '4-6 Hours',
    this.temperature = '18-26°C',
    this.humidity = '50-60%',
    this.icon = Icons.eco,
    this.image = '',
    this.imageBase64 = '',
  });

  Uint8List? get imageBytes {
    if (imageBase64.isEmpty) return null;
    try {
      return base64Decode(imageBase64);
    } catch (_) {
      return null;
    }
  }
}

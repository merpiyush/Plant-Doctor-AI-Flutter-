import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Displays a real online photo for a plant (fetched via Wikipedia REST API
/// by scientific/common name and cached in memory), falling back to local asset or icon.
class PlantNetworkImage extends StatefulWidget {
  final String plantName;
  final String scientificName;
  final String assetFallback;
  final IconData iconFallback;
  final Color iconColor;
  final double iconSize;
  final BoxFit fit;

  const PlantNetworkImage({
    super.key,
    required this.plantName,
    required this.scientificName,
    this.assetFallback = '',
    this.iconFallback = Icons.local_florist,
    this.iconColor = Colors.green,
    this.iconSize = 28,
    this.fit = BoxFit.cover,
  });

  @override
  State<PlantNetworkImage> createState() => _PlantNetworkImageState();
}

class _PlantNetworkImageState extends State<PlantNetworkImage> {
  static final Map<String, String?> _urlCache = {};
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _loadImageUrl();
  }

  @override
  void didUpdateWidget(covariant PlantNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scientificName != widget.scientificName ||
        oldWidget.plantName != widget.plantName) {
      _loadImageUrl();
    }
  }

  Future<void> _loadImageUrl() async {
    final query = widget.scientificName.isNotEmpty
        ? widget.scientificName
        : widget.plantName;
    if (query.isEmpty) return;

    if (_urlCache.containsKey(query)) {
      if (mounted) setState(() => _imageUrl = _urlCache[query]);
      return;
    }

    try {
      final slug = Uri.encodeComponent(query.replaceAll(' ', '_'));
      final uri = Uri.parse('https://en.wikipedia.org/api/rest_v1/page/summary/$slug');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final thumb = json['thumbnail']?['source'] as String?;
        _urlCache[query] = thumb;
        if (mounted && thumb != null) {
          setState(() => _imageUrl = thumb);
          return;
        }
      }
      _urlCache[query] = null;
    } catch (_) {
      _urlCache[query] = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_imageUrl != null && _imageUrl!.isNotEmpty) {
      return Image.network(
        _imageUrl!,
        fit: widget.fit,
        errorBuilder: (context, error, stackTrace) => _buildAssetOrIcon(),
      );
    }
    return _buildAssetOrIcon();
  }

  Widget _buildAssetOrIcon() {
    if (widget.assetFallback.isNotEmpty) {
      return Image.asset(
        widget.assetFallback,
        fit: widget.fit,
        errorBuilder: (context, error, stackTrace) => Icon(
          widget.iconFallback,
          size: widget.iconSize,
          color: widget.iconColor,
        ),
      );
    }
    return Icon(
      widget.iconFallback,
      size: widget.iconSize,
      color: widget.iconColor,
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DocScreen extends StatelessWidget {
  final String url;
  const DocScreen({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InteractiveViewer(
        minScale: 0.1,
        maxScale: 5,
        child: CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

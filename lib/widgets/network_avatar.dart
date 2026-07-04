import 'package:flutter/material.dart';

class NetworkAvatar extends StatelessWidget {
  final String url;
  final double radius;
  final String fallbackText;

  const NetworkAvatar({
    super.key,
    required this.url,
    this.radius = 24,
    this.fallbackText = '?',
  });

  @override
  Widget build(BuildContext context) {
    final letter =
        fallbackText.isNotEmpty ? fallbackText[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE2E8F0),
      backgroundImage: url.isNotEmpty ? NetworkImage(url) : null,
      child: url.isEmpty
          ? Text(letter,
              style: TextStyle(
                  fontSize: radius * 0.8,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF64748B)))
          : null,
    );
  }
}

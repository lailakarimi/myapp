
import 'package:flutter/material.dart';

class WeatherIcon extends StatelessWidget {
  final String assetPath;
  final double size;

  const WeatherIcon({
    super.key,
    required this.assetPath,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) {
        // This builder is called when the image fails to load.
        return Icon(
          Icons.error_outline,
          color: Colors.red,
          size: size,
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Camera Aperture Logo Container
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFF6600), width: 2.5),
            color: Colors.black.withValues(alpha: 0.3),
          ),
          child: Icon(
            Icons.camera_alt_outlined,
            color: const Color(0xFFFF6600),
            size: size * 0.55,
          ),
        ),
        const SizedBox(height: 8),
        // App Title: Lens Bazar
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Lens ',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              TextSpan(
                text: 'Bazar',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6600),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Capture More. Pay Less.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

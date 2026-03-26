import 'dart:ui';
import 'package:flutter/material.dart';

class HeroIconCard extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final double height;

  const HeroIconCard({
    super.key,
    required this.icon,
    this.iconSize = 80,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.9;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF1A2E22), // surface-dark
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF13EC5B).withOpacity(0.20),
                    Colors.transparent,
                    const Color(0xFF13EC5B).withOpacity(0.05),
                  ],
                ),
              ),
            ),
          ),

          // Center icon
          Center(
            child: Icon(
              icon,
              size: iconSize,
              color: const Color(0xFF13EC5B).withOpacity(0.8),
            ),
          ),

          // Decorative blurred circle (top right)
          Positioned(
            top: -40,
            right: -40,
            child: _BlurCircle(),
          ),

          // Decorative blurred circle (bottom left)
          Positioned(
            bottom: -40,
            left: -40,
            child: _BlurCircle(),
          ),
        ],
      ),
    );
  }
}

class _BlurCircle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: const Color(0xFF13EC5B).withOpacity(0.12),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

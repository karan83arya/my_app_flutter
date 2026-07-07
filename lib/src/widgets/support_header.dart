import 'package:flutter/material.dart';

class SupportHeader extends StatelessWidget {
  final String topLabel;
  final String title;
  final String subtitle;
  final String imagePath;
  final List<Color> gradientColors;

  // NEW
  final double imageHeight;
  final double? imageWidth;
  final double imageRight;
  final double imageBottom;

const SupportHeader({
  super.key,
  required this.topLabel,
  required this.title,
  required this.subtitle,
  required this.imagePath,
  required this.gradientColors,

  this.imageHeight = 250,
  this.imageWidth,
  this.imageRight = -5,
  this.imageBottom = -90,
});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: SizedBox(
        height: 115,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings,
                      color: Colors.white70,
                      size: 16,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      topLabel,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: 210,
                  child: Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),

            Positioned(
              right: imageRight,
              bottom: imageBottom,
              child: Image.asset(
                imagePath,
                height: imageHeight,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
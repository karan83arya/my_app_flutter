import 'package:flutter/material.dart';

class AvatarUtils {

  static final List<Color> avatarBgColors = [

    const Color(0xFFE3F2FD), // light blue
    const Color(0xFFF3E5F5), // light purple
    const Color(0xFFE8F5E9), // light green
    const Color(0xFFFFF3E0), // light orange
    const Color(0xFFFFEBEE), // light red
    const Color(0xFFE0F7FA), // light cyan
    const Color(0xFFF1F8E9), // lime
    const Color(0xFFFFF8E1), // yellow
    const Color(0xFFFCE4EC), // pink
    const Color(0xFFEDE7F6), // indigo
  ];

  static final List<Color> avatarTextColors = [

    const Color(0xFF1976D2),
    const Color(0xFF8E24AA),
    const Color(0xFF43A047),
    const Color(0xFFFB8C00),
    const Color(0xFFE53935),
    const Color(0xFF00ACC1),
    const Color(0xFF7CB342),
    const Color(0xFFF9A825),
    const Color(0xFFD81B60),
    const Color(0xFF5E35B1),
  ];

  static String getInitial(String name) {

    if (name.trim().isEmpty) {
      return "?";
    }

    return name.trim()[0].toUpperCase();
  }

  static Color getAvatarColor(String name) {

    final index =
        name.hashCode % avatarBgColors.length;

    return avatarBgColors[index.abs()];
  }

  static Color getTextColor(String name) {

    final index =
        name.hashCode % avatarTextColors.length;

    return avatarTextColors[index.abs()];
  }
}
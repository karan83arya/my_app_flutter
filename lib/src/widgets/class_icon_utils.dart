import 'package:flutter/material.dart';

class ClassIconUtils {

  static IconData getClassIcon(
    String className,
  ) {

    final name =
        className.toLowerCase();

    if (name.contains("playgroup")) {
      return Icons.toys_outlined;
    }

    if (name.contains("nursery")) {
      return Icons.eco_outlined;
    }

    if (name.contains("lkg")) {
      return Icons.abc_outlined;
    }

    if (name.contains("ukg")) {
      return Icons.school_outlined;
    }

    if (name.contains("class 1")) {
      return Icons.menu_book_outlined;
    }

    if (name.contains("class 2")) {
      return Icons.backpack_outlined;
    }

    if (name.contains("class 3")) {
      return Icons.edit_outlined;
    }

    if (name.contains("class 4")) {
      return Icons.straighten_outlined;
    }

    if (name.contains("class 5")) {
      return Icons.public_outlined;
    }

    return Icons.class_outlined;
  }
}
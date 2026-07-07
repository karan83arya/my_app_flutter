import 'package:flutter/material.dart';

class CustomFloatingButton
    extends StatelessWidget {

  final String label;
  final VoidCallback onPressed;

  final IconData icon;

  const CustomFloatingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
  });

  @override
  Widget build(BuildContext context) {

    return FloatingActionButton.extended(

      backgroundColor:
          const Color(0xFFFF7A00),

      elevation: 10,

      icon: Icon(
        icon,
        color: Colors.white,
      ),

      label: Text(
        label,

        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),

      onPressed: onPressed,
    );
  }
}
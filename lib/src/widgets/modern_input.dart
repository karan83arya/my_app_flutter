import 'package:flutter/material.dart';

const primaryColor = Color(0xFF6A35FF);

class ModernInput extends StatelessWidget {

  final String label;

  final TextEditingController? controller;

  final bool isDropdown;

  final bool isRequired;

  final bool readOnly;

  final bool isMultiline;

  final dynamic value;

  final List<DropdownMenuItem>? items;

  final Function(dynamic)? onChanged;

  final VoidCallback? onTap;

  final TextInputType keyboardType;

  final int maxLines;

  final IconData? suffixIcon;

  const ModernInput({
    super.key,

    required this.label,

    this.controller,

    this.isDropdown = false,

    this.isRequired = false,

    this.readOnly = false,

    this.isMultiline = false,

    this.value,

    this.items,

    this.onChanged,

    this.onTap,

    this.keyboardType = TextInputType.text,

    this.maxLines = 5,

    this.suffixIcon,
  });

  InputDecoration decoration() {

    return InputDecoration(

      filled: true,

      fillColor: const Color(0xFFF8FAFC),

      label: RichText(

        text: TextSpan(

          text: label,

          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),

          children: [

            if (isRequired)
              const TextSpan(

                text: " *",

                style: TextStyle(
                  color: Colors.red,
                ),
              ),
          ],
        ),
      ),

      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),

      suffixIcon: suffixIcon != null
          ? Icon(
              suffixIcon,
              size: 20,
              color: Colors.grey.shade600,
            )
          : null,

      border: OutlineInputBorder(

        borderRadius:
            BorderRadius.circular(18),

        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),

      enabledBorder: OutlineInputBorder(

        borderRadius:
            BorderRadius.circular(18),

        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),

      focusedBorder: OutlineInputBorder(

        borderRadius:
            BorderRadius.circular(18),

        borderSide: const BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    /// DROPDOWN
    if (isDropdown) {

      return DropdownButtonFormField(

        initialValue: value,

        isExpanded: true,

        decoration: decoration(),

        items: items,

        onChanged: onChanged,
      );
    }

    /// TEXT FIELD
    return TextFormField(

      controller: controller,

      readOnly: readOnly,

      onTap: onTap,

      keyboardType: keyboardType,

      maxLines:
          isMultiline
              ? maxLines
              : 1,

      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),

      decoration: decoration(),
    );
  }
}
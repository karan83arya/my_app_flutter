import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';

const primaryColor = Color(0xFF5B2EFF);

class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? errorText;
  final bool obscure;
  final bool enabled;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool isRequired;
  final bool readOnly;
  final int maxLines;
  final int? maxLength;
  final String? hintText;

  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
    this.obscure = false,
    this.enabled = true,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.validator,
    this.isRequired = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    bool isFieldEnabled = enabled && !readOnly;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        onChanged: onChanged,
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        obscureText: obscure,
        enabled: enabled,
        readOnly: readOnly,             
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
          style: TextStyle(
            color: isFieldEnabled ? Colors.black : Colors.black54,
          ),
        decoration: InputDecoration(
          label: RichText(

  text: TextSpan(

    text: label,

    style: TextStyle(

      color: Colors.grey[700],

      fontSize: 16,
    ),

    children: isRequired

        ? const [

            TextSpan(

              text: " *",

              style: TextStyle(
                color: Colors.red,
              ),
            ),
          ]

        : [],
  ),
),

floatingLabelBehavior:
    FloatingLabelBehavior.auto,
          filled: true,
          fillColor: isFieldEnabled
              ? Colors.grey.shade100
              : Colors.grey.shade200.withOpacity(0.7),

          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: maxLines > 1 ? 18 : 16,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: errorText != null ? Colors.red : primaryColor,
              width: 1.5,
            ),
          ),

          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red),
          ),

          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),

          errorText: errorText,
        ),
      ),
    );
  }
}
class AppDropdown extends StatelessWidget {
  final String label;
  final int? value;
  final List items;
  final Function(int?)? onChanged;
  final String? errorText;
  final bool enabled;
  final bool isRequired;

  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<int>(
        isExpanded: true,

        initialValue: items.any((e) => e['id'] == value) ? value : null,
        onChanged: enabled ? onChanged : null,

        decoration: InputDecoration(
          label: RichText(
            text: TextSpan(
              text: label,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
              ),
              children: isRequired
                  ? const [
                      TextSpan(
                        text: " *",
                        style: TextStyle(color: Colors.red),
                      ),
                    ]
                  : [],
            ),
          ),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          filled: true,
          fillColor: enabled
              ? Colors.grey.shade100
              : Colors.grey.shade200,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 16,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: errorText != null ? Colors.red : primaryColor,
              width: 1.5,
            ),
          ),

          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red),
          ),

          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),

          errorText: errorText,
        ),

        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[700]),

        items: items.map<DropdownMenuItem<int>>((item) {
          return DropdownMenuItem(
            value: item['id'],
            child: Text(
              item['name'],
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
      )
    );
  }
}

class AppSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const AppSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class ProfileImagePicker extends StatelessWidget {
  final File? imageFile;
  final String? imageUrl;
  final bool enabled;
  final VoidCallback onPick;

  const ProfileImagePicker({
    super.key,
    this.imageFile,
    this.imageUrl,
    required this.enabled,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: primaryColor.withOpacity(0.2),
            child: ClipOval(
              child: SizedBox(
                width: 100,
                height: 100,
                child: imageFile != null
                    ? Image.file(imageFile!, fit: BoxFit.cover)
                    : imageUrl != null
                        ? Image.network(imageUrl!, fit: BoxFit.cover)
                        : const Icon(Icons.person, size: 40),
              ),
            ),
          ),

          if (enabled)
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: onPick,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt,
                      size: 18, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
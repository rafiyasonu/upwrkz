import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OnboardingTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  // 🔴 NEW
  final bool isError;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const OnboardingTextField({
    super.key,
    required this.controller,
    required this.label,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,

    // 🔴 NEW
    this.isError = false,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          cursorColor: Colors.grey,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.transparent,
            labelText: label,
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600),
            suffixIcon: suffixIcon != null
                ? Icon(suffixIcon, color: Colors.grey, size: 19)
                : null,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),

            // 🔴 ERROR BORDER
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(
                color: isError ? Colors.red : Colors.black12,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(
                color: isError ? Colors.red : Colors.black12,
                width: 1,
              ),
            ),
          ),
        ),

        // 🔴 ERROR TEXT BELOW FIELD
        if (isError && errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              errorText!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

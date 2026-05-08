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
          textCapitalization: TextCapitalization.sentences,
          magnifierConfiguration: TextMagnifierConfiguration.disabled,
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          cursorColor: Colors.grey,
          cursorHeight: 18,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.transparent,
            labelText: label,
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: TextStyle(
              color: Colors.black54,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            suffixIcon: suffixIcon != null
                ? Icon(
                    suffixIcon,
                    color: isError ? Colors.red : Colors.grey,
                    size: 19,
                  ) // Change icon color based on error
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),

            // 🔴 ERROR BORDER - only show red border, no error text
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
            // Don't show error text in the InputDecoration
            errorText: null,
          ),
        ),
        // REMOVED the error text section below the field
      ],
    );
  }
}

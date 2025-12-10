import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class MyTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final Function(String)? onChanged;

  const MyTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      cursorColor: Colors.grey,

      // 🔥 FIX: call the callback here!
      onChanged: onChanged,

      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,

        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),

        prefixIcon: Icon(prefixIcon, color: Colors.grey, size: 18),

        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, color: Colors.grey, size: 19)
            : null,

        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.black12, width: 1),
          borderRadius: BorderRadius.circular(30),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.black12, width: 1),
          borderRadius: BorderRadius.circular(30),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    );
  }
}

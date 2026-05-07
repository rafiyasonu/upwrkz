import 'package:flutter/material.dart';

class PillTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool readOnly;
  final TextCapitalization textCapitalization;
  final VoidCallback? onTap;

  const PillTextField({
    Key? key,
    required this.controller,
    required this.hintText,
    this.readOnly = false,
    this.textCapitalization = TextCapitalization.none,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: Colors.black12,
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        textCapitalization: textCapitalization,
        onTap: onTap,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          border: InputBorder.none,
        ),
        style: const TextStyle(color: Colors.black87, fontSize: 15),
      ),
    );
  }
}

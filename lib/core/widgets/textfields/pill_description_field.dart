import 'package:flutter/material.dart';

class PillDescriptionField extends StatelessWidget {
  final TextEditingController controller;
  final int maxLines;
  final String? hintText;

  const PillDescriptionField({
    Key? key,
    required this.controller,
    this.maxLines = 5,
    this.hintText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.2,
        ),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey.shade400),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          border: InputBorder.none,
        ),
        style: const TextStyle(
          fontSize: 15,
          color: Colors.black87,
          height: 1.4,
        ),
      ),
    );
  }
}

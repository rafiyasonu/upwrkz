import 'package:flutter/material.dart';

class PillDescriptionField extends StatelessWidget {
  final TextEditingController controller;
  final int maxLines;
  final String? hintText;

  const PillDescriptionField({
    Key? key,
    required this.controller,
    this.maxLines = 4,
    this.hintText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12, width: 1),
      ),
      child: TextField(
        textCapitalization: TextCapitalization.sentences,
        controller: controller,
        maxLines: maxLines,
        magnifierConfiguration: TextMagnifierConfiguration.disabled,
        cursorHeight: 18,
        cursorColor: Colors.grey,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.black54,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          border: InputBorder.none,
        ),
        style: const TextStyle(
          fontSize: 14,
          color: Colors.black87,
          height: 1.4,
        ),
      ),
    );
  }
}

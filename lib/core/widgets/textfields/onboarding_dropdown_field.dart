import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class OnboardingDropdownField extends StatelessWidget {
  final String? value;
  final String hintText;
  final List<String> items;
  final Function(String?) onChanged;
  final bool isError; // NEW

  const OnboardingDropdownField({
    super.key,
    required this.value,
    required this.hintText,
    required this.items,
    required this.onChanged,
    this.isError = false, // NEW with default
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        isExpanded: true,
        value: value,

        hint: Text(
          hintText,
          style: TextStyle(
              color: isError ? Colors.red : Colors.black54, // Change hint color based on error
              fontSize: 13,
              fontWeight: FontWeight.w600
          ),
        ),

        dropdownStyleData: DropdownStyleData(
          maxHeight: 250,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          offset: const Offset(0, -5),
        ),

        buttonStyleData: ButtonStyleData(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isError ? Colors.red : Colors.black12, // Change border color based on error
              width: 1,
            ),
          ),
        ),

        items: items
            .map((e) => DropdownMenuItem(
          value: e,
          child: Text(
            e,
            style: const TextStyle(color: Colors.black87),
          ),
        ))
            .toList(),

        onChanged: onChanged,

        iconStyleData: IconStyleData(
          icon: Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: Icon(
              Icons.arrow_drop_down,
              color: isError ? Colors.red : Colors.grey, // Change icon color based on error
            ),
          ),
        ),
      ),
    );
  }
}
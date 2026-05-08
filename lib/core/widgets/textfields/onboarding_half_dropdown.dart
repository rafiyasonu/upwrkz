import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class OnboardingHalfDropdown extends StatelessWidget {
  final String? value;
  final List<String> items;
  final Function(String?) onChanged;
  final bool isError; // NEW

  final double height;
  final double borderRadius;
  final Color borderColor;
  final Color iconColor;

  const OnboardingHalfDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isError = false, // NEW with default
    this.height = 48,
    this.borderRadius = 13,
    this.borderColor = Colors.black12,
    this.iconColor = Colors.grey,
    this.hintText = "Select",
  });

  final String hintText;

  @override
  Widget build(BuildContext context) {
    final bool isLoading = items.isEmpty;

    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        isExpanded: true,

        // ✅ value must be null if list is empty
        value: isLoading ? null : value,

        // ✅ safe hint with error color
        hint: Text(
          isLoading ? "Loading..." : hintText,
          style: TextStyle(
            color: isError ? Colors.red : Colors.grey, // Change hint color based on error
            fontSize: 14,
          ),
        ),

        // ✅ safe items
        items: isLoading
            ? []
            : items
            .map(
              (e) => DropdownMenuItem<String>(
            value: e,
            child: Text(
              e,
              style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        )
            .toList(),

        // ✅ disable dropdown while loading
        onChanged: isLoading ? null : onChanged,

        // Icon with error color
        iconStyleData: IconStyleData(
          icon: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 8, 0),
            child: Icon(
              Icons.arrow_drop_down,
              color: isError ? Colors.red : iconColor, // Change icon color based on error
              size: 22,
            ),
          ),
        ),

        // Button Style - with error border support
        buttonStyleData: ButtonStyleData(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: isError ? Colors.red : borderColor, // Change border color based on error
              width: 1,
            ),
          ),
        ),

        // Dropdown Style
        dropdownStyleData: DropdownStyleData(
          maxHeight: 190,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          scrollbarTheme: ScrollbarThemeData(
            radius: const Radius.circular(8),
            thickness: MaterialStateProperty.all(4),
            thumbColor: MaterialStateProperty.all(Colors.grey.shade400),
          ),
        ),

        menuItemStyleData: const MenuItemStyleData(
          height: 42,
        ),
      ),
    );
  }
}
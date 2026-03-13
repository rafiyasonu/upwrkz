import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

class PillHalfTextField extends StatelessWidget {
  final String? value;
  final String hintText;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const PillHalfTextField({
    super.key,
    required this.value,
    required this.hintText,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.black12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          isExpanded: true,
          value: value,

          hint: Text(
            hintText,
            style: TextStyle(
                color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600
            ),
          ),

          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
            );
          }).toList(),

          onChanged: onChanged,

          iconStyleData: const IconStyleData(
            icon: Icon(Icons.arrow_drop_down),
            iconSize: 24,
            iconEnabledColor: Colors.black45,
          ),

          dropdownStyleData: DropdownStyleData(
            maxHeight: 200,
            offset: const Offset(0, 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 8,
          ),

          menuItemStyleData: const MenuItemStyleData(
            overlayColor: WidgetStatePropertyAll(Colors.transparent),
          ),

          // ⭐ THIS FIXES THE RANDOM POSITION ISSUE
          dropdownSearchData: null,
        ),
      ),
    );
  }
}
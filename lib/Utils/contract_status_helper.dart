import 'package:flutter/material.dart';

class ContractStatusUI {
  final String label;
  final Color bg;
  final Color text;

  ContractStatusUI({
    required this.label,
    required this.bg,
    required this.text,
  });
}

ContractStatusUI getContractProgressStatus(String? isContractEnded) {
  final completed = isContractEnded == "1";

  return ContractStatusUI(
    label: completed ? "Completed" : "In Process",
    bg: completed
        ? const Color(0xFFBDE9F8)
        : const Color(0xFFD7EECE),
    text: completed
        ? const Color(0xFF02A9E5)
        : const Color(0xFF64BE43),
  );
}
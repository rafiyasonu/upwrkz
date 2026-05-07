import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// class AppTheme {
//   static ThemeData get lightTheme {
//     return ThemeData(textTheme: GoogleFonts.archivoTextTheme());
//   }
// }

import 'package:upwrkz/core/constants/colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      textTheme: GoogleFonts.urbanistTextTheme(),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: Color(0xFFC8E6C9), // Light green selection
        selectionHandleColor: AppColors.primary,
      ),
    );
  }
}

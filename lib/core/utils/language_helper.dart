import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

TextStyle getFontForLanguage(String language, {double? fontSize, FontWeight? fontWeight, Color? color}) {
  switch (language) {
    case 'telugu':
      return GoogleFonts.notoSansTelugu(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );
    case 'hindi':
      return GoogleFonts.notoSansDevanagari(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );
    default:
      return GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );
  }
}

String getLanguageLabel(String language) {
  switch (language) {
    case 'telugu':
      return 'Telugu';
    case 'hindi':
      return 'Hindi';
    default:
      return 'English';
  }
}

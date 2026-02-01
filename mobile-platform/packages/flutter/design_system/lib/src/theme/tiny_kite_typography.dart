import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TinyKiteTypography {
  final TextTheme textTheme;

  TinyKiteTypography({TextTheme? textTheme}) 
      : textTheme = textTheme ?? GoogleFonts.interTextTheme();
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PixelText extends StatelessWidget {
  const PixelText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.labelLarge;
    return Text(
      data,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: GoogleFonts.pressStart2p(
        textStyle: base?.copyWith(
          letterSpacing: 0.4,
          height: 1.0,
        ),
      ).merge(style),
    );
  }
}


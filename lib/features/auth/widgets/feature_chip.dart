import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FeatureChip extends StatelessWidget {
  const FeatureChip({
    required this.icon,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    this.scale = 1,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10 * scale,
        vertical: 7 * scale,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(11 * scale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14 * scale, color: foregroundColor),
          SizedBox(width: 5 * scale),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 11 * scale,
              fontWeight: FontWeight.w700,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}

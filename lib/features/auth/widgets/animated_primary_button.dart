import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AnimatedPrimaryButton extends StatefulWidget {
  const AnimatedPrimaryButton({
    required this.label,
    required this.onPressed,
    required this.gradient,
    this.scale = 1,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final List<Color> gradient;
  final double scale;

  @override
  State<AnimatedPrimaryButton> createState() => _AnimatedPrimaryButtonState();
}

class _AnimatedPrimaryButtonState extends State<AnimatedPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 130),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 56 * widget.scale,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.gradient,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: widget.gradient.last.withValues(alpha: _pressed ? 0.18 : 0.32),
                blurRadius: _pressed ? 14 : 24,
                offset: Offset(0, _pressed ? 6 : 12),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(999),
              splashColor: Colors.white.withValues(alpha: 0.16),
              highlightColor: Colors.white.withValues(alpha: 0.06),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 22 * widget.scale),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      widget.label,
                      style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontSize: 22 * widget.scale,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    SizedBox(width: 10 * widget.scale),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 24 * widget.scale,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

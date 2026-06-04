import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'feature_chip.dart';

class RoleSelectionCard extends StatefulWidget {
  const RoleSelectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.gradient,
    required this.glowColor,
    required this.iconBackground,
    required this.iconColor,
    required this.chips,
    this.scale = 1,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final List<Color> gradient;
  final Color glowColor;
  final Color iconBackground;
  final Color iconColor;
  final List<FeatureChipConfig> chips;
  final double scale;

  @override
  State<RoleSelectionCard> createState() => _RoleSelectionCardState();
}

class _RoleSelectionCardState extends State<RoleSelectionCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final double scale = _pressed
        ? 0.98
        : widget.selected
        ? 1.01
        : 1.0;
    final double ui = widget.scale;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.selected
                    ? widget.gradient
                    : <Color>[Colors.white, const Color(0xFFFDFEFF)],
              ),
              borderRadius: BorderRadius.circular(24 * ui),
              border: Border.all(
                color: widget.selected
                    ? widget.glowColor.withValues(alpha: 0.65)
                    : const Color(0xFFDCE3F1),
                width: widget.selected ? 1.8 : 1.2,
              ),
              boxShadow: <BoxShadow>[
                if (widget.selected)
                  BoxShadow(
                    color: widget.glowColor.withValues(alpha: 0.28),
                    blurRadius: 30,
                    spreadRadius: 1,
                    offset: const Offset(0, 12),
                  ),
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(
                    alpha: _hovered ? 0.10 : 0.06,
                  ),
                  blurRadius: _hovered ? 22 : 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(24 * ui),
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(24 * ui),
                splashColor: widget.glowColor.withValues(alpha: 0.18),
                highlightColor: widget.glowColor.withValues(alpha: 0.08),
                child: Padding(
                  padding: EdgeInsets.all(14 * ui),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 56 * ui,
                        height: 56 * ui,
                        decoration: BoxDecoration(
                          color: widget.iconBackground,
                          borderRadius: BorderRadius.circular(20 * ui),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: widget.iconColor.withValues(alpha: 0.15),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          widget.icon,
                          color: widget.iconColor,
                          size: 29 * ui,
                        ),
                      ),
                      SizedBox(width: 11 * ui),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.title,
                              style: GoogleFonts.manrope(
                                fontSize: 24 * ui,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0B1A3A),
                              ),
                            ),
                            SizedBox(height: 4 * ui),
                            Text(
                              widget.subtitle,
                              style: GoogleFonts.manrope(
                                fontSize: 13.5 * ui,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF54627D),
                              ),
                            ),
                            SizedBox(height: 8 * ui),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: widget.chips
                                    .map(
                                      (FeatureChipConfig chip) => Padding(
                                        padding: EdgeInsets.only(right: 6 * ui),
                                        child: FeatureChip(
                                          icon: chip.icon,
                                          label: chip.label,
                                          foregroundColor: chip.foregroundColor,
                                          backgroundColor: chip.backgroundColor,
                                          scale: ui,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8 * ui),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 24 * ui,
                        height: 24 * ui,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: widget.selected
                                ? widget.glowColor
                                : const Color(0xFF8B96AD),
                            width: 2.4,
                          ),
                        ),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: widget.selected ? 10 * ui : 0,
                            height: widget.selected ? 10 * ui : 0,
                            decoration: BoxDecoration(
                              color: widget.glowColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FeatureChipConfig {
  const FeatureChipConfig({
    required this.label,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
  });

  final String label;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;
}

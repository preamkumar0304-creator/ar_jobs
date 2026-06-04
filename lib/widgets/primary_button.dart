import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isExpanded = true,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isExpanded;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final Widget button = SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed == null || isLoading
              ? const LinearGradient(
                  colors: <Color>[Color(0xFFC6CCE2), Color(0xFFA6AECF)],
                )
              : const LinearGradient(
                  colors: <Color>[
                    AppColors.gradientStart,
                    AppColors.gradientEnd,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: onPressed == null || isLoading
              ? null
              : const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x33435FFF),
                    blurRadius: 16,
                    offset: Offset(0, 7),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLoading ? null : onPressed,
            borderRadius: BorderRadius.circular(18),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: isLoading
                    ? const SizedBox(
                        key: ValueKey<String>('loading'),
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        key: const ValueKey<String>('label'),
                        text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );

    if (isExpanded) {
      return button;
    }
    return IntrinsicWidth(child: button);
  }
}

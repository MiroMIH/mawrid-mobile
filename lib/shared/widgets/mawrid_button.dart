import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';

enum MawridButtonVariant { primary, secondary, danger, success }

class MawridButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final MawridButtonVariant variant;
  final double? width;
  final IconData? icon;

  const MawridButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = MawridButtonVariant.primary,
    this.width = double.infinity,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    bool outlined = false;

    switch (variant) {
      case MawridButtonVariant.primary:
        bg = AppColors.amber;
        fg = AppColors.dark;
      case MawridButtonVariant.secondary:
        bg = AppColors.white;
        fg = AppColors.textPrimary;
        outlined = true;
      case MawridButtonVariant.danger:
        bg = AppColors.danger;
        fg = AppColors.white;
      case MawridButtonVariant.success:
        bg = AppColors.success;
        fg = AppColors.white;
    }

    final child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: fg,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: GoogleFonts.syne(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: fg,
                ),
              ),
            ],
          );

    return SizedBox(
      width: width,
      height: 52,
      child: outlined
          ? OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: child,
            )
          : ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: child,
            ),
    );
  }
}

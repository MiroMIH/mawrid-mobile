import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final double fontSize;

  const StatusChip({super.key, required this.status, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (status.toUpperCase()) {
      case 'DISPONIBLE':
        bg = AppColors.success.withOpacity(0.12);
        fg = AppColors.success;
        label = 'Disponible';
      case 'INDISPONIBLE':
        bg = AppColors.danger.withOpacity(0.12);
        fg = AppColors.danger;
        label = 'Indisponible';
      case 'OPEN':
        bg = AppColors.amber.withOpacity(0.15);
        fg = AppColors.amberDim;
        label = 'Ouvert';
      case 'CLOSED':
        bg = AppColors.textTertiary.withOpacity(0.15);
        fg = AppColors.textSecondary;
        label = 'Fermé';
      case 'CANCELLED':
        bg = AppColors.danger.withOpacity(0.12);
        fg = AppColors.danger;
        label = 'Annulé';
      default:
        bg = AppColors.border;
        fg = AppColors.textSecondary;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

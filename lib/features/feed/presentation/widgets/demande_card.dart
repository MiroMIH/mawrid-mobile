import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_ext.dart';
import '../../../../shared/widgets/score_ring.dart';
import '../../../../shared/extensions/date_extensions.dart';
import '../../data/models/demande_summary.dart';

class DemandeCard extends StatelessWidget {
  final DemandeSummary demande;
  const DemandeCard({super.key, required this.demande});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final deadlineColor = demande.deadline.isUrgent
        ? AppColors.danger
        : demande.deadline.isWarning
            ? AppColors.warning
            : context.textMuted;

    final alreadyResponded = demande.supplierResponse != null;
    final isDisponible = demande.supplierResponse?.status == 'DISPONIBLE';

    return GestureDetector(
      onTap: () => context.push('/feed/${demande.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.cardBorder, width: isDark ? 1 : 0.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.28 : 0.04),
              blurRadius: isDark ? 14 : 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _Badge(label: demande.categoryName.toUpperCase(), color: AppColors.amber),
                            if (alreadyResponded)
                              _Badge(
                                label: isDisponible ? 'RÉPONDU ✓' : 'RÉPONDU ✗',
                                color: isDisponible ? AppColors.success : AppColors.danger,
                              ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Text(
                          demande.title,
                          style: GoogleFonts.syne(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ScoreRing(score: demande.finalScore, size: 46),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _MetaChip(icon: Icons.location_on_outlined, label: demande.buyerWilaya, color: context.textMuted),
                  const SizedBox(width: 10),
                  _MetaChip(icon: Icons.schedule_outlined, label: demande.deadline.toDeadlineLabel(), color: deadlineColor),
                  const SizedBox(width: 10),
                  _MetaChip(icon: Icons.inventory_2_outlined, label: '${demande.quantity} ${demande.unit}', color: context.textMuted),
                ],
              ),
              const SizedBox(height: 14),
              Container(height: 0.5, color: context.dividerColor),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (demande.totalReponses > 0) ...[
                    Text(
                      '${demande.totalReponses} réponse${demande.totalReponses != 1 ? 's' : ''}',
                      style: GoogleFonts.dmSans(fontSize: 12, color: context.textMuted),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: _ResponseBar(demande: demande, isDark: isDark)),
                  ] else
                    Expanded(
                      child: Text(
                        'Soyez le premier à répondre',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: AppColors.amber.withOpacity(0.65),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  Icon(Icons.chevron_right_rounded, size: 16, color: context.textMuted.withOpacity(0.5)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.8),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MetaChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 3),
        Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: color)),
      ],
    );
  }
}

class _ResponseBar extends StatelessWidget {
  final DemandeSummary demande;
  final bool isDark;
  const _ResponseBar({required this.demande, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final total = demande.totalReponses;
    if (total == 0) return const SizedBox.shrink();
    final ratio = demande.disponibleCount / total;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: LinearProgressIndicator(
        value: ratio,
        minHeight: 3,
        backgroundColor: isDark ? Colors.white.withOpacity(0.08) : AppColors.border,
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../shared/extensions/date_extensions.dart';
import '../providers/reponse_provider.dart';

class MyReponsesScreen extends ConsumerStatefulWidget {
  const MyReponsesScreen({super.key});

  @override
  ConsumerState<MyReponsesScreen> createState() => _MyReponsesScreenState();
}

class _MyReponsesScreenState extends ConsumerState<MyReponsesScreen> {
  String _filter = 'Toutes';

  @override
  Widget build(BuildContext context) {
    final reponsesAsync = ref.watch(myReponsesProvider);
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.appBarBg,
        elevation: 0,
        title: Text('Mes réponses', style: GoogleFonts.syne(fontSize: 17, fontWeight: FontWeight.w700, color: context.textPrimary)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: context.cardBorder),
        ),
      ),
      body: Column(
        children: [
          // ── Filter tabs ──
          Container(
            color: context.appBarBg,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Row(
              children: ['Toutes', 'Disponible', 'Indisponible'].map((f) {
                final selected = _filter == f;
                Color chipColor = selected
                    ? (f == 'Disponible'
                        ? AppColors.success
                        : f == 'Indisponible'
                            ? AppColors.danger
                            : AppColors.amber)
                    : Colors.transparent;
                return GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? chipColor.withOpacity(0.12) : context.inputFill,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: selected ? chipColor : context.cardBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      f,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                        color: selected ? chipColor : context.textSub,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // ── List ──
          Expanded(
            child: reponsesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.amber, strokeWidth: 2)),
              error: (e, _) => _ErrorView(e.toString(), () => ref.invalidate(myReponsesProvider)),
              data: (items) {
                final filtered = items.where((d) {
                  if (_filter == 'Toutes') return true;
                  return (d.supplierResponse?.status.toUpperCase() ?? '') == _filter.toUpperCase();
                }).toList();

                if (filtered.isEmpty) return _EmptyView(_filter);

                final disponible = items.where((d) => d.supplierResponse?.status == 'DISPONIBLE').length;
                final indisponible = items.where((d) => d.supplierResponse?.status == 'INDISPONIBLE').length;

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: filtered.length + 1,
                  itemBuilder: (_, i) {
                    if (i == 0) {
                      return _filter == 'Toutes'
                          ? _StatsRow(total: items.length, disponible: disponible, indisponible: indisponible)
                          : const SizedBox.shrink();
                    }
                    final d = filtered[i - 1];
                    final resp = d.supplierResponse;
                    final isDisponible = resp?.status == 'DISPONIBLE';

                    return GestureDetector(
                      onTap: () => context.push('/feed/${d.id}'),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                        decoration: BoxDecoration(
                          color: context.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.cardBorder, width: isDark ? 1 : 0.8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(isDark ? 0.25 : 0.04),
                              blurRadius: isDark ? 10 : 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Left accent bar
                            Container(
                              width: 4,
                              height: 76,
                              decoration: BoxDecoration(
                                color: isDisponible ? AppColors.success : AppColors.danger,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: (isDisponible ? AppColors.success : AppColors.danger).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isDisponible ? Icons.check_rounded : Icons.close_rounded,
                                size: 18,
                                color: isDisponible ? AppColors.success : AppColors.danger,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      d.title,
                                      style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w600, color: context.textPrimary),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.amber.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            d.categoryName,
                                            style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.amber, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        if (resp?.createdAt != null) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            resp!.createdAt.toRelativeTime(),
                                            style: GoogleFonts.dmSans(fontSize: 11, color: context.textMuted),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 14),
                              child: Icon(Icons.chevron_right_rounded, color: context.textMuted, size: 18),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int total;
  final int disponible;
  final int indisponible;
  const _StatsRow({required this.total, required this.disponible, required this.indisponible});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          _StatBox(label: 'Total', value: '$total', color: AppColors.amber),
          const SizedBox(width: 8),
          _StatBox(label: 'Disponible', value: '$disponible', color: AppColors.success),
          const SizedBox(width: 8),
          _StatBox(label: 'Indisponible', value: '$indisponible', color: AppColors.danger),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatBox({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.cardBorder, width: 0.8),
        ),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.dmSans(fontSize: 11, color: context.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String filter;
  const _EmptyView(this.filter);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: context.inputFill,
                shape: BoxShape.circle,
                border: Border.all(color: context.cardBorder),
              ),
              child: Icon(Icons.check_circle_outline_rounded, size: 36, color: context.textMuted),
            ),
            const SizedBox(height: 16),
            Text(
              filter == 'Toutes' ? 'Aucune réponse pour l\'instant' : 'Aucune réponse "$filter"',
              textAlign: TextAlign.center,
              style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'Explorez le fil d\'actualité pour répondre aux demandes',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(fontSize: 13, color: context.textMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView(this.message, this.onRetry);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: GoogleFonts.dmSans(color: context.textSub, fontSize: 13)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(color: AppColors.amber, borderRadius: BorderRadius.circular(10)),
              child: Text('Réessayer', style: GoogleFonts.syne(fontWeight: FontWeight.w700, color: AppColors.dark)),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../shared/widgets/mawrid_button.dart';
import '../../../shared/widgets/score_ring.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/extensions/date_extensions.dart';
import '../../reponse/data/models/reponse_request.dart';
import '../../reponse/providers/reponse_provider.dart';
import '../providers/feed_provider.dart';

class FeedItemScreen extends ConsumerWidget {
  final String id;
  const FeedItemScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(demandeDetailProvider(id));

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.appBarBg,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.inputFill,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.cardBorder, width: 0.8),
            ),
            child: Icon(Icons.arrow_back_rounded, size: 18, color: context.textPrimary),
          ),
          onPressed: () => Navigator.pop(context),
          padding: const EdgeInsets.only(left: 16),
        ),
        title: detailAsync.when(
          data: (d) => Text(
            d.title,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary),
          ),
          loading: () => Text('Chargement...', style: GoogleFonts.syne(color: context.textMuted, fontSize: 15)),
          error: (_, __) => Text('Demande', style: GoogleFonts.syne(color: context.textPrimary, fontSize: 16)),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: context.cardBorder),
        ),
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.amber, strokeWidth: 2)),
        error: (e, _) => _ErrorView(e.toString(), () => ref.invalidate(demandeDetailProvider(id))),
        data: (demande) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header card ──
              _ThemedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _Label(demande.categoryName.toUpperCase()),
                        const Spacer(),
                        StatusChip(status: demande.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      demande.title,
                      style: GoogleFonts.syne(fontSize: 19, fontWeight: FontWeight.w700, color: context.textPrimary, height: 1.3),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _MetaTile(icon: Icons.location_on_outlined, title: 'Wilaya', label: demande.buyerWilaya),
                              const SizedBox(height: 12),
                              _MetaTile(
                                icon: Icons.schedule_outlined,
                                title: 'Délai',
                                label: demande.deadline.toDeadlineLabel(),
                                valueColor: demande.deadline.isUrgent
                                    ? AppColors.danger
                                    : demande.deadline.isWarning
                                        ? AppColors.warning
                                        : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        ScoreRing(score: demande.finalScore, size: 68),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: context.inputFill,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: context.cardBorder, width: 0.8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 14, color: context.textMuted),
                          const SizedBox(width: 8),
                          Text(
                            '${demande.quantity} ${demande.unit}',
                            style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w600, color: context.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // ── Description ──
              if (demande.description != null && demande.description!.isNotEmpty) ...[
                _ThemedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel('Description'),
                      const SizedBox(height: 10),
                      Text(
                        demande.description!,
                        style: GoogleFonts.dmSans(fontSize: 14, color: context.textSub, height: 1.65),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              // ── Response section ──
              _ResponseSection(demandeId: id, demande: demande),
              const SizedBox(height: 10),
              // ── Score breakdown ──
              _ScoreBreakdown(demande: demande),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Meta Tile ────────────────────────────────────────────────────────────────

class _MetaTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String title;
  final Color? valueColor;
  const _MetaTile({required this.icon, required this.label, required this.title, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: valueColor ?? context.textMuted),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.dmSans(fontSize: 10, color: context.textMuted)),
            Text(
              label,
              style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: valueColor ?? context.textPrimary),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Response Section ─────────────────────────────────────────────────────────

class _ResponseSection extends ConsumerStatefulWidget {
  final String demandeId;
  final dynamic demande;
  const _ResponseSection({required this.demandeId, required this.demande});

  @override
  ConsumerState<_ResponseSection> createState() => _ResponseSectionState();
}

class _ResponseSectionState extends ConsumerState<_ResponseSection> {
  String? _selectedStatus;
  final _noteCtrl = TextEditingController();
  bool _editing = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final submitState = ref.watch(reponseSubmitProvider(widget.demandeId));
    final existing = widget.demande.supplierResponse;

    ref.listen(reponseSubmitProvider(widget.demandeId), (_, next) {
      if (next.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Réponse envoyée avec succès'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        ref.invalidate(demandeDetailProvider(widget.demandeId));
        ref.read(feedProvider.notifier).refresh();
        setState(() => _editing = false);
      }
    });

    if (existing != null && !_editing) {
      // Cast createdAt from dynamic to String so extension methods work
      final createdAtStr = existing.createdAt as String;
      final canEdit = createdAtStr.canEdit;
      return _ThemedCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel('Ma réponse'),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: (existing.status == 'DISPONIBLE' ? AppColors.success : AppColors.danger).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    existing.status == 'DISPONIBLE' ? Icons.check_rounded : Icons.close_rounded,
                    color: existing.status == 'DISPONIBLE' ? AppColors.success : AppColors.danger,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusChip(status: existing.status as String, fontSize: 13),
                    const SizedBox(height: 4),
                    Text(
                      'Envoyée ${createdAtStr.toRelativeTime()}',
                      style: GoogleFonts.dmSans(fontSize: 11, color: context.textMuted),
                    ),
                  ],
                ),
              ],
            ),
            if (canEdit) ...[
              const SizedBox(height: 14),
              Container(height: 0.5, color: context.dividerColor),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () {
                  _selectedStatus = existing.status as String;
                  setState(() => _editing = true);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.edit_outlined, size: 14, color: AppColors.amber),
                    const SizedBox(width: 6),
                    Text('Modifier ma réponse', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.amber, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    return _ThemedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(existing != null ? 'Modifier ma réponse' : 'Répondre à cette demande'),
          const SizedBox(height: 16),
          if (submitState.error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, size: 16, color: AppColors.danger),
                  const SizedBox(width: 8),
                  Expanded(child: Text(submitState.error!, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.danger))),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              Expanded(
                child: _ResponseToggle(
                  label: 'DISPONIBLE',
                  icon: Icons.check_circle_outline_rounded,
                  selected: _selectedStatus == 'DISPONIBLE',
                  activeColor: AppColors.success,
                  onTap: () => setState(() => _selectedStatus = 'DISPONIBLE'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResponseToggle(
                  label: 'INDISPONIBLE',
                  icon: Icons.cancel_outlined,
                  selected: _selectedStatus == 'INDISPONIBLE',
                  activeColor: AppColors.danger,
                  onTap: () => setState(() => _selectedStatus = 'INDISPONIBLE'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: context.inputFill,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.cardBorder, width: 0.8),
            ),
            child: TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              maxLength: 500,
              style: GoogleFonts.dmSans(fontSize: 14, color: context.textPrimary),
              cursorColor: AppColors.amber,
              decoration: InputDecoration(
                hintText: 'Note optionnelle...',
                hintStyle: GoogleFonts.dmSans(fontSize: 13, color: context.textMuted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.all(14),
                counterStyle: GoogleFonts.dmSans(fontSize: 10, color: context.textMuted),
              ),
            ),
          ),
          const SizedBox(height: 14),
          MawridButton(
            label: existing != null ? 'Modifier' : 'Envoyer ma réponse',
            isLoading: submitState.isLoading,
            onPressed: _selectedStatus == null
                ? null
                : () {
                    final req = ReponseRequest(status: _selectedStatus!, note: _noteCtrl.text.trim());
                    if (existing != null) {
                      ref.read(reponseSubmitProvider(widget.demandeId).notifier).update(req);
                    } else {
                      ref.read(reponseSubmitProvider(widget.demandeId).notifier).submit(req);
                    }
                  },
          ),
          if (_editing) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => setState(() => _editing = false),
                child: Text('Annuler', style: GoogleFonts.dmSans(color: context.textMuted)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Response Toggle ───────────────────────────────────────────────────────────

class _ResponseToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _ResponseToggle({required this.label, required this.icon, required this.selected, required this.activeColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? activeColor.withOpacity(0.1) : context.inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? activeColor : context.cardBorder, width: selected ? 1.5 : 0.8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: selected ? activeColor : context.textMuted),
            const SizedBox(height: 5),
            Text(
              label,
              style: GoogleFonts.syne(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: selected ? activeColor : context.textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Score Breakdown ───────────────────────────────────────────────────────────

class _ScoreBreakdown extends StatefulWidget {
  final dynamic demande;
  const _ScoreBreakdown({required this.demande});

  @override
  State<_ScoreBreakdown> createState() => _ScoreBreakdownState();
}

class _ScoreBreakdownState extends State<_ScoreBreakdown> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.demande;
    return _ThemedCard(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.amber.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.insights_rounded, size: 16, color: AppColors.amber),
                ),
                const SizedBox(width: 10),
                Text('Pourquoi cette demande ?', style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w600, color: context.textPrimary)),
                const Spacer(),
                Icon(_expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: context.textMuted, size: 20),
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 16),
            Container(height: 0.5, color: context.dividerColor),
            const SizedBox(height: 16),
            _ScoreBar(label: 'Catégorie', score: d.categoryScore as double, max: 35),
            const SizedBox(height: 10),
            _ScoreBar(label: 'Proximité', score: d.proximityScore as double, max: 25),
            const SizedBox(height: 10),
            _ScoreBar(label: 'Urgence', score: d.urgencyScore as double, max: 20),
            const SizedBox(height: 10),
            _ScoreBar(label: 'Quantité', score: (d.quantityScore as double?) ?? 0, max: 10),
            const SizedBox(height: 16),
            Container(height: 0.5, color: context.dividerColor),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Score total', style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 14, color: context.textPrimary)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: context.isDark
                        ? [BoxShadow(color: AppColors.amber.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 3))]
                        : [],
                  ),
                  child: Text(
                    (d.finalScore as double).toInt().toString(),
                    style: GoogleFonts.syne(fontWeight: FontWeight.w800, color: AppColors.dark, fontSize: 15),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Score Bar ────────────────────────────────────────────────────────────────

class _ScoreBar extends StatelessWidget {
  final String label;
  final double score;
  final int max;
  const _ScoreBar({required this.label, required this.score, required this.max});

  @override
  Widget build(BuildContext context) {
    final ratio = (score / max).clamp(0.0, 1.0);
    final color = ratio >= 0.7 ? AppColors.success : ratio >= 0.4 ? AppColors.amber : AppColors.danger;
    return Row(
      children: [
        SizedBox(width: 78, child: Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: context.textMuted))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 5,
              backgroundColor: context.inputFill,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text('${score.toInt()}/$max', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: context.textMuted)),
      ],
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _ThemedCard extends StatelessWidget {
  final Widget child;
  const _ThemedCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorder, width: context.isDark ? 1 : 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(context.isDark ? 0.22 : 0.035),
            blurRadius: context.isDark ? 12 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: AppColors.amber.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.amber, letterSpacing: 0.8)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w700, color: context.textPrimary));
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
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.error_outline_rounded, size: 32, color: AppColors.danger),
          ),
          const SizedBox(height: 14),
          Text(message, style: GoogleFonts.dmSans(color: context.textSub, fontSize: 13)),
          const SizedBox(height: 18),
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

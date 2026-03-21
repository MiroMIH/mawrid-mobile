import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_ext.dart';
import '../providers/feed_provider.dart';
import 'widgets/demande_card.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _FilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.appBarBg,
        elevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(9),
                boxShadow: isDark
                    ? [BoxShadow(color: AppColors.amber.withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 4))]
                    : [],
              ),
              child: const Icon(Icons.settings, size: 18, color: AppColors.dark),
            ),
            const SizedBox(width: 10),
            Text(
              'MAWRID',
              style: GoogleFonts.syne(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: _showFilterSheet,
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: context.inputFill,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: context.cardBorder, width: 0.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tune_rounded, color: context.textSub, size: 15),
                  const SizedBox(width: 5),
                  Text(
                    'Filtres',
                    style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: context.textSub),
                  ),
                ],
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: context.cardBorder),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.amber,
        backgroundColor: context.surface,
        strokeWidth: 2,
        onRefresh: () => ref.read(feedProvider.notifier).refresh(),
        child: _buildBody(feedState, context),
      ),
    );
  }

  Widget _buildBody(FeedState state, BuildContext context) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.amber, strokeWidth: 2));
    }
    if (state.error != null && state.items.isEmpty) {
      return _ErrorView(message: state.error!, onRetry: () => ref.read(feedProvider.notifier).refresh());
    }
    if (state.items.isEmpty) {
      return const _EmptyFeedView();
    }
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == state.items.length) {
          return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: AppColors.amber, strokeWidth: 2)));
        }
        return DemandeCard(demande: state.items[i]);
      },
    );
  }
}

class _EmptyFeedView extends StatelessWidget {
  const _EmptyFeedView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.amber.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.amber.withOpacity(0.2), width: 1),
              ),
              child: const Icon(Icons.inbox_outlined, size: 36, color: AppColors.amber),
            ),
            const SizedBox(height: 20),
            Text('Aucune demande', style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w700, color: context.textPrimary)),
            const SizedBox(height: 8),
            Text(
              'Abonnez-vous à des catégories pour recevoir des demandes correspondant à votre activité.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(fontSize: 13, color: context.textMuted, height: 1.55),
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
  const _ErrorView({required this.message, required this.onRetry});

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
                color: AppColors.danger.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.danger.withOpacity(0.2), width: 1),
              ),
              child: const Icon(Icons.wifi_off_rounded, size: 32, color: AppColors.danger),
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 13, color: context.textSub)),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
                decoration: BoxDecoration(color: AppColors.amber, borderRadius: BorderRadius.circular(10)),
                child: Text('Réessayer', style: GoogleFonts.syne(fontWeight: FontWeight.w700, color: AppColors.dark)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(feedFilterProvider);
    final isDark = context.isDark;
    final wilayas = [
      'Toutes', 'Alger', 'Oran', 'Constantine', 'Annaba', 'Blida',
      'Sétif', 'Béjaïa', 'Tlemcen', 'Batna', 'Tizi Ouzou',
    ];

    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(left: 24, right: 24, top: 12, bottom: MediaQuery.of(context).viewInsets.bottom + 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: context.cardBorder, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text('Filtres', style: GoogleFonts.syne(fontSize: 19, fontWeight: FontWeight.w700, color: context.textPrimary)),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  ref.read(feedFilterProvider.notifier).state = const FeedFilter();
                  Navigator.pop(context);
                  ref.read(feedProvider.notifier).refresh();
                },
                child: Text('Réinitialiser', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.amber, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('WILAYA', style: GoogleFonts.dmSans(fontSize: 11, color: context.textMuted, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: context.inputFill,
              border: Border.all(color: context.cardBorder, width: 0.8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonFormField<String>(
              value: filter.wilaya ?? 'Toutes',
              dropdownColor: context.surface,
              style: GoogleFonts.dmSans(color: context.textPrimary, fontSize: 14),
              iconEnabledColor: context.textMuted,
              decoration: const InputDecoration(
                border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                filled: false, contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              items: wilayas.map((w) => DropdownMenuItem(value: w, child: Text(w, style: GoogleFonts.dmSans(color: context.textPrimary)))).toList(),
              onChanged: (v) {
                ref.read(feedFilterProvider.notifier).state = v == 'Toutes' ? filter.clearWilaya() : filter.copyWith(wilaya: v);
              },
            ),
          ),
          const SizedBox(height: 20),
          Text('TRIER PAR', style: GoogleFonts.dmSans(fontSize: 11, color: context.textMuted, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 10),
          Row(
            children: [
              _SortChip(label: 'Score', value: 'score', current: filter.sortBy),
              const SizedBox(width: 8),
              _SortChip(label: 'Deadline', value: 'deadline', current: filter.sortBy),
              const SizedBox(width: 8),
              _SortChip(label: 'Date', value: 'date', current: filter.sortBy),
            ],
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () { Navigator.pop(context); ref.read(feedProvider.notifier).refresh(); },
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(12),
                boxShadow: isDark ? [BoxShadow(color: AppColors.amber.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))] : [],
              ),
              child: Center(child: Text('Appliquer les filtres', style: GoogleFonts.syne(fontWeight: FontWeight.w700, color: AppColors.dark, fontSize: 15))),
            ),
          ),
        ],
      ),
    );
  }
}

class _SortChip extends ConsumerWidget {
  final String label;
  final String value;
  final String current;
  const _SortChip({required this.label, required this.value, required this.current});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = current == value;
    return GestureDetector(
      onTap: () => ref.read(feedFilterProvider.notifier).update((f) => f.copyWith(sortBy: value)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.amber : context.inputFill,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? AppColors.amber : context.cardBorder, width: 0.8),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? AppColors.dark : context.textSub,
          ),
        ),
      ),
    );
  }
}

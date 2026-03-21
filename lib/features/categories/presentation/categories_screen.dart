import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_ext.dart';
import '../data/models/category_tree.dart';
import '../providers/category_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treeAsync = ref.watch(categoryTreeProvider);
    final subState = ref.watch(subscriptionProvider);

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
        title: Text(
          'Mes abonnements',
          style: GoogleFonts.syne(fontSize: 17, fontWeight: FontWeight.w700, color: context.textPrimary),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: subState.isSaving
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: AppColors.amber, strokeWidth: 2)),
                  )
                : GestureDetector(
                    onTap: () async {
                      await ref.read(subscriptionProvider.notifier).save();
                      ref.invalidate(subscribedIdsProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Abonnements mis à jour'),
                            backgroundColor: AppColors.success,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                        Navigator.pop(context);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.amber,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: context.isDark
                            ? [BoxShadow(color: AppColors.amber.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 3))]
                            : [],
                      ),
                      child: Text(
                        'Sauvegarder',
                        style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.dark),
                      ),
                    ),
                  ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: context.cardBorder),
        ),
      ),
      body: Column(
        children: [
          // ── Selected count banner ──
          if (subState.selectedIds.isNotEmpty)
            Container(
              width: double.infinity,
              color: AppColors.amber.withOpacity(0.07),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(color: AppColors.amber, shape: BoxShape.circle),
                    child: Center(
                      child: Text(
                        '${subState.selectedIds.length}',
                        style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.dark),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'catégorie${subState.selectedIds.length > 1 ? 's' : ''} sélectionnée${subState.selectedIds.length > 1 ? 's' : ''}',
                    style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.amber, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          // ── Hint ──
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text(
              'Sélectionnez les catégories que vous fournissez. Vous recevrez les demandes correspondantes.',
              style: GoogleFonts.dmSans(fontSize: 12, color: context.textMuted, height: 1.5),
            ),
          ),
          if (subState.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(subState.error!, style: GoogleFonts.dmSans(color: AppColors.danger, fontSize: 12)),
            ),
          Expanded(
            child: treeAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.amber, strokeWidth: 2)),
              error: (e, _) => Center(child: Text(e.toString(), style: GoogleFonts.dmSans(color: AppColors.danger))),
              data: (tree) => ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                itemCount: tree.length,
                itemBuilder: (_, i) => _CategoryTile(node: tree[i], depth: 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends ConsumerStatefulWidget {
  final CategoryNode node;
  final int depth;
  const _CategoryTile({required this.node, required this.depth});

  @override
  ConsumerState<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends ConsumerState<_CategoryTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final subState = ref.watch(subscriptionProvider);
    final selected = subState.selectedIds.contains(widget.node.id);
    final hasChildren = widget.node.children.isNotEmpty;
    final isRoot = widget.depth == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isRoot)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
            child: Container(
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? AppColors.amber.withOpacity(0.4) : context.cardBorder,
                  width: 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(context.isDark ? 0.2 : 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: _TileRow(
                node: widget.node,
                depth: widget.depth,
                selected: selected,
                expanded: _expanded,
                hasChildren: hasChildren,
                onExpand: hasChildren ? () => setState(() => _expanded = !_expanded) : null,
                onToggle: () => ref.read(subscriptionProvider.notifier).toggle(widget.node.id),
              ),
            ),
          )
        else
          Padding(
            padding: EdgeInsets.only(left: 16.0 + (widget.depth - 1) * 20, right: 16, top: 1, bottom: 1),
            child: _TileRow(
              node: widget.node,
              depth: widget.depth,
              selected: selected,
              expanded: _expanded,
              hasChildren: hasChildren,
              onExpand: hasChildren ? () => setState(() => _expanded = !_expanded) : null,
              onToggle: () => ref.read(subscriptionProvider.notifier).toggle(widget.node.id),
              isNested: true,
            ),
          ),
        if (_expanded && hasChildren)
          ...widget.node.children.map(
            (child) => _CategoryTile(node: child, depth: widget.depth + 1),
          ),
      ],
    );
  }
}

class _TileRow extends StatelessWidget {
  final CategoryNode node;
  final int depth;
  final bool selected;
  final bool expanded;
  final bool hasChildren;
  final VoidCallback? onExpand;
  final VoidCallback onToggle;
  final bool isNested;

  const _TileRow({
    required this.node,
    required this.depth,
    required this.selected,
    required this.expanded,
    required this.hasChildren,
    required this.onExpand,
    required this.onToggle,
    this.isNested = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onExpand,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: isNested ? 6 : 4),
        child: Row(
          children: [
            if (hasChildren)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  expanded ? Icons.expand_more_rounded : Icons.chevron_right_rounded,
                  size: 18,
                  color: context.textMuted,
                ),
              )
            else
              const SizedBox(width: 26),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                node.name,
                style: GoogleFonts.dmSans(
                  fontSize: depth == 0 ? 14 : 13,
                  fontWeight: depth == 0 ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.amber : context.textPrimary,
                ),
              ),
            ),
            Transform.scale(
              scale: 0.9,
              child: Checkbox(
                value: selected,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.amber,
                checkColor: AppColors.dark,
                side: BorderSide(color: context.cardBorder, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/auth/token_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../categories/providers/category_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscribedAsync = ref.watch(subscribedIdsProvider);
    final categoryTreeAsync = ref.watch(categoryTreeProvider);
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: context.bg,
      body: CustomScrollView(
        slivers: [
          // ── Header ──
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: context.appBarBg,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(0.5),
              child: Container(height: 0.5, color: context.cardBorder),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: context.appBarBg,
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      // Avatar with amber glow
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                          boxShadow: isDark
                              ? [
                                  BoxShadow(
                                    color: AppColors.amber.withOpacity(0.45),
                                    blurRadius: 28,
                                    offset: const Offset(0, 6),
                                  ),
                                ]
                              : [],
                        ),
                        child: const Icon(Icons.settings, size: 36, color: AppColors.dark),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Mon Profil',
                        style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w700, color: context.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      FutureBuilder<List<String?>>(
                        future: Future.wait([TokenStorage.getUserId(), TokenStorage.getRole()]),
                        builder: (_, snap) {
                          final userId = snap.data?[0];
                          final role = snap.data?[1] ?? 'SUPPLIER';
                          final roleLabel = role.contains('SUPPLIER') ? 'Fournisseur' : role;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.amber.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.amber.withOpacity(0.25), width: 0.8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified_rounded, size: 12, color: AppColors.amber),
                                    const SizedBox(width: 4),
                                    Text(
                                      roleLabel,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        color: AppColors.amber,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (userId != null) ...[
                                const SizedBox(height: 5),
                                Text(
                                  '#$userId',
                                  style: GoogleFonts.dmSans(fontSize: 11, color: context.textMuted),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            title: Text(
              'Mon profil',
              style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary),
            ),
            titleSpacing: 20,
          ),

          // ── Body ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Stats row ──
                  subscribedAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (ids) => Row(
                      children: [
                        _StatBox(
                          label: 'Catégories',
                          value: ids.length.toString(),
                          icon: Icons.category_outlined,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 10),
                        _StatBox(
                          label: 'Statut',
                          value: 'Actif',
                          icon: Icons.circle,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 10),
                        _StatBox(
                          label: 'Rôle',
                          value: 'Vendeur',
                          icon: Icons.storefront_outlined,
                          color: context.textSub,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── Categories card ──
                  _ThemedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.amber.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.category_outlined, size: 16, color: AppColors.amber),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Mes catégories',
                              style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w700, color: context.textPrimary),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => context.push('/categories'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.amber.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Gérer',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: AppColors.amber,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        subscribedAsync.when(
                          loading: () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: CircularProgressIndicator(color: AppColors.amber, strokeWidth: 2),
                            ),
                          ),
                          error: (_, __) => Text(
                            'Erreur lors du chargement',
                            style: GoogleFonts.dmSans(color: AppColors.danger, fontSize: 13),
                          ),
                          data: (ids) {
                            if (ids.isEmpty) {
                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: context.inputFill,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: context.cardBorder, width: 0.8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.info_outline, size: 15, color: context.textMuted),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Aucune catégorie — abonnez-vous pour recevoir des demandes',
                                        style: GoogleFonts.dmSans(fontSize: 12, color: context.textSub),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return categoryTreeAsync.when(
                              loading: () => const SizedBox.shrink(),
                              error: (_, __) => const SizedBox.shrink(),
                              data: (tree) {
                                final names = _collectNames(tree, ids.toSet());
                                return Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: names.map((n) => _CategoryTag(n)).toList(),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Account info ──
                  _ThemedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: context.inputFill,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.person_outline_rounded, size: 16, color: context.textSub),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Compte',
                              style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w700, color: context.textPrimary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        FutureBuilder<List<String?>>(
                          future: Future.wait([TokenStorage.getUserId(), TokenStorage.getRole()]),
                          builder: (_, snap) {
                            if (snap.data == null) return const SizedBox.shrink();
                            return Column(
                              children: [
                                _InfoRow(label: 'Identifiant', value: '#${snap.data![0] ?? '—'}'),
                                Container(height: 0.5, color: context.dividerColor, margin: const EdgeInsets.symmetric(vertical: 10)),
                                _InfoRow(
                                  label: 'Type de compte',
                                  value: (snap.data![1]?.contains('SUPPLIER') ?? false) ? 'Fournisseur' : snap.data![1] ?? '—',
                                ),
                                Container(height: 0.5, color: context.dividerColor, margin: const EdgeInsets.symmetric(vertical: 10)),
                                _InfoRow(label: 'Plateforme', value: 'MAWRID B2B'),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Actions ──
                  _ThemedCard(
                    child: Column(
                      children: [
                        _ActionTile(
                          icon: Icons.category_outlined,
                          label: 'Gérer mes abonnements',
                          onTap: () => context.push('/categories'),
                        ),
                        Container(
                          height: 0.5,
                          color: context.dividerColor,
                          margin: const EdgeInsets.only(left: 46),
                        ),
                        _ActionTile(
                          icon: context.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          label: context.isDark ? 'Mode clair' : 'Mode sombre',
                          onTap: () {
                            final current = ref.read(themeModeProvider);
                            ref.read(themeModeProvider.notifier).state =
                                current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
                          },
                        ),
                        Container(height: 0.5, color: context.dividerColor, margin: const EdgeInsets.only(left: 46)),
                        _ActionTile(
                          icon: Icons.logout_rounded,
                          label: 'Se déconnecter',
                          labelColor: AppColors.danger,
                          iconColor: AppColors.danger,
                          onTap: () => _confirmLogout(context, ref),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Text(
                      'MAWRID v1.0 — Espace Fournisseur',
                      style: GoogleFonts.dmSans(fontSize: 11, color: context.textMuted),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _collectNames(List<dynamic> nodes, Set<String> ids) {
    final result = <String>[];
    for (final node in nodes) {
      if (ids.contains(node.id)) result.add(node.name as String);
      result.addAll(_collectNames(node.children as List, ids));
    }
    return result;
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Se déconnecter', style: GoogleFonts.syne(fontWeight: FontWeight.w700, color: context.textPrimary)),
        content: Text(
          'Êtes-vous sûr de vouloir vous déconnecter ?',
          style: GoogleFonts.dmSans(color: context.textSub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text('Annuler', style: GoogleFonts.dmSans(color: context.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            child: Text(
              'Se déconnecter',
              style: GoogleFonts.dmSans(color: AppColors.danger, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat Box ─────────────────────────────────────────────────────────────────

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatBox({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.cardBorder, width: 0.8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 6),
            Text(value, style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: context.textMuted)),
          ],
        ),
      ),
    );
  }
}

// ── Info Row ─────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.dmSans(fontSize: 13, color: context.textMuted)),
        Text(value, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: context.textSub)),
      ],
    );
  }
}

// ── Category Tag ─────────────────────────────────────────────────────────────

class _CategoryTag extends StatelessWidget {
  final String name;
  const _CategoryTag(this.name);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.amber.withOpacity(0.2), width: 0.8),
      ),
      child: Text(
        name,
        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.amber, fontWeight: FontWeight.w500),
      ),
    );
  }
}

// ── Action Tile ───────────────────────────────────────────────────────────────

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? labelColor;
  final Color? iconColor;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.label, required this.onTap, this.labelColor, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor = iconColor ?? context.textSub;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: effectiveIconColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: effectiveIconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: labelColor ?? context.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: (labelColor ?? context.textMuted).withOpacity(0.4),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Themed Card ───────────────────────────────────────────────────────────────

class _ThemedCard extends StatelessWidget {
  final Widget child;
  const _ThemedCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorder, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(context.isDark ? 0.2 : 0.04),
            blurRadius: context.isDark ? 10 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

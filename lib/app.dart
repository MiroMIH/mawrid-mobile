import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/auth/token_storage.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_ext.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/categories/presentation/categories_screen.dart';
import 'features/feed/presentation/feed_item_screen.dart';
import 'features/feed/presentation/feed_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/reponse/presentation/my_reponses_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) async {
      final hasTokens = await TokenStorage.hasTokens();
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/register');
      if (!hasTokens && !isAuthRoute) return '/login';
      if (hasTokens && isAuthRoute) return '/feed';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: '/feed/:id',
        builder: (_, state) => FeedItemScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/categories',
        builder: (_, __) => const CategoriesScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (_, __, child) => _AppShell(child: child),
        routes: [
          GoRoute(path: '/feed', builder: (_, __) => const FeedScreen()),
          GoRoute(path: '/responses', builder: (_, __) => const MyReponsesScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
    ],
  );
});

class _AppShell extends ConsumerWidget {
  final Widget child;
  const _AppShell({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.read(routerProvider);
    final location = GoRouterState.of(context).matchedLocation;
    final isDark = context.isDark;

    int currentIndex = 0;
    if (location.startsWith('/feed')) currentIndex = 0;
    if (location.startsWith('/responses')) currentIndex = 1;
    if (location.startsWith('/profile')) currentIndex = 2;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.navBg,
          border: Border(top: BorderSide(color: context.cardBorder, width: 0.5)),
        ),
        child: NavigationBar(
          backgroundColor: context.navBg,
          indicatorColor: AppColors.amber.withOpacity(0.15),
          selectedIndex: currentIndex,
          onDestinationSelected: (i) {
            switch (i) {
              case 0: router.go('/feed');
              case 1: router.go('/responses');
              case 2: router.go('/profile');
            }
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: isDark ? Colors.white38 : AppColors.textTertiary),
              selectedIcon: const Icon(Icons.home_rounded, color: AppColors.amber),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.check_circle_outline, color: isDark ? Colors.white38 : AppColors.textTertiary),
              selectedIcon: const Icon(Icons.check_circle_rounded, color: AppColors.amber),
              label: 'Réponses',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded, color: isDark ? Colors.white38 : AppColors.textTertiary),
              selectedIcon: const Icon(Icons.person_rounded, color: AppColors.amber),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class MawridApp extends ConsumerWidget {
  const MawridApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'Mawrid Fournisseur',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

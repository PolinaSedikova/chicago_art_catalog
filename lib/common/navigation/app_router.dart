import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:chicago_art_catalog/common/layout/adaptive_shell.dart';
import 'package:chicago_art_catalog/common/l10n/l10n_extensions.dart';
import 'package:chicago_art_catalog/common/widgets/app_scaffold.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/artwork_detail_screen.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/artwork_home_screen.dart';
import 'package:chicago_art_catalog/features/artwork/presentation/view/favorites_screen.dart';

abstract final class AppRoutes {
  static const String list = '/';
  static const String favorites = '/favorites';
  static String detail(int id) => '/artwork/$id';
}

final GoRouter appRouter = _createRouter();

GoRouter _createRouter() {
  GoRouter.optionURLReflectsImperativeAPIs = true;

  return GoRouter(
    initialLocation: AppRoutes.list,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AdaptiveShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.list,
            pageBuilder: (context, state) =>
                _page(state, const ArtworkHomeScreen()),
            routes: [
              GoRoute(
                path: 'favorites',
                pageBuilder: (context, state) =>
                    _page(state, const FavoritesScreen()),
              ),
              GoRoute(
                path: 'artwork/:id',
                pageBuilder: (context, state) {
                  final id = int.tryParse(state.pathParameters['id'] ?? '');
                  return _page(
                    state,
                    id == null
                        ? const _NotFoundScreen()
                        : ArtworkDetailScreen(key: ValueKey(id), artworkId: id),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const _NotFoundScreen(),
  );
}

Page<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(
        position: Tween(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: SlideTransition(
          position: Tween(
            begin: Offset.zero,
            end: const Offset(-0.3, 0),
          ).animate(secondaryAnimation),
          child: FadeTransition(opacity: curved, child: child),
        ),
      );
    },
  );
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: Text(
          context.l10n.pageNotFound,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

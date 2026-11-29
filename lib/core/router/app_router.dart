import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/budget/budget_page.dart';
import '../../features/categories/categories_page.dart';
import '../../features/items/item_detail_page.dart';
import '../../features/items/item_form_page.dart';
import '../../features/items/items_page.dart';
import '../../features/items/photo_viewer_page.dart';
import '../../features/items/starter_list_page.dart';
import '../../features/sharing/sharing_page.dart';
import '../widgets/app_shell.dart';

abstract final class AppRoutes {
  static const items = '/items';
  static const categories = '/categories';
  static const budget = '/budget';
  static const sharing = '/sharing';

  static const newItem = '$items/new';
  static const starterList = '$items/starter';

  static String newItemIn(String? categoryId) => categoryId == null
      ? newItem
      : Uri(
          path: newItem,
          queryParameters: {'category': categoryId},
        ).toString();
  static String itemDetail(String id) => '$items/$id';
  static String editItem(String id) => '$items/$id/edit';
  static String itemPhotos(String id, {int index = 0}) => Uri(
    path: '$items/$id/photos',
    queryParameters: {'index': '$index'},
  ).toString();
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.items,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.items,
                builder: (context, state) => const ItemsPage(),
                routes: [
                  // Declared before ':id' so "new" and "starter" are not
                  // read as ids.
                  GoRoute(
                    path: 'starter',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const StarterListPage(),
                  ),
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => ItemFormPage(
                      initialCategoryId: state.uri.queryParameters['category'],
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) =>
                        ItemDetailPage(itemId: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) =>
                            ItemFormPage(itemId: state.pathParameters['id']),
                      ),
                      GoRoute(
                        path: 'photos',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => PhotoViewerPage(
                          itemId: state.pathParameters['id']!,
                          initialIndex:
                              int.tryParse(
                                state.uri.queryParameters['index'] ?? '',
                              ) ??
                              0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.categories,
                builder: (context, state) => const CategoriesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.budget,
                builder: (context, state) => const BudgetPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sharing,
                builder: (context, state) => const SharingPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

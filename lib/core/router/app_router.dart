import 'package:go_router/go_router.dart';
import '../../domain/models/location_model.dart';
import '../../presentation/screens/items/add_edit_item_screen.dart';
import '../../presentation/screens/items/item_detail_screen.dart';
import '../../presentation/screens/locations/location_items_screen.dart';
import '../../presentation/screens/main_layout/main_navigation_screen.dart';
import '../../presentation/screens/search/search_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../constants/app_routes.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const MainNavigationScreen(initialIndex: 0),
    ),
    GoRoute(
      path: AppRoutes.items,
      builder: (context, state) => const MainNavigationScreen(initialIndex: 1),
    ),
    GoRoute(
      path: AppRoutes.addItem,
      builder: (context, state) => const AddEditItemScreen(),
    ),
    GoRoute(
      path: AppRoutes.editItem,
      builder: (context, state) {
        final itemId = state.extra as String?;
        return AddEditItemScreen(itemIdToEdit: itemId);
      },
    ),
    GoRoute(
      path: AppRoutes.itemDetail,
      builder: (context, state) {
        final itemId = state.extra as String;
        return ItemDetailScreen(itemId: itemId);
      },
    ),
    GoRoute(
      path: AppRoutes.locations,
      builder: (context, state) => const MainNavigationScreen(initialIndex: 2),
    ),
    GoRoute(
      path: AppRoutes.locationDetail,
      builder: (context, state) {
        final location = state.extra as LocationModel;
        return LocationItemsScreen(location: location);
      },
    ),
    GoRoute(
      path: AppRoutes.search,
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const MainNavigationScreen(initialIndex: 3),
    ),
  ],
);

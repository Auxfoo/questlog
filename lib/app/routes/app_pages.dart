import 'package:get/get.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/register_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/search/bindings/search_binding.dart';
import '../modules/search/views/search_view.dart';
import '../modules/library/bindings/library_binding.dart';
import '../modules/library/views/library_view.dart';
import '../modules/game_detail/bindings/game_detail_binding.dart';
import '../modules/game_detail/views/game_detail_view.dart';
import '../modules/settings/bindings/settings_binding.dart';
import '../modules/settings/views/settings_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/category_games/bindings/category_games_binding.dart';
import '../modules/category_games/views/category_games_view.dart';
import 'app_routes.dart';

/// Centralized route configuration.
class AppPages {
  /// Initial route when app launches
  static const String initial = AppRoutes.splash;

  /// All application routes
  static final List<GetPage<dynamic>> routes = [
    GetPage<SplashView>(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage<LoginView>(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage<RegisterView>(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage<HomeView>(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage<SearchView>(
      name: AppRoutes.search,
      page: () => const SearchView(),
      binding: SearchBinding(),
      transition: Transition.downToUp,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage<LibraryView>(
      name: AppRoutes.library,
      page: () => const LibraryView(),
      binding: LibraryBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage<GameDetailView>(
      name: AppRoutes.gameDetail,
      page: () => const GameDetailView(),
      binding: GameDetailBinding(),
      transition: Transition.zoom,
      transitionDuration: const Duration(milliseconds: 350),
    ),
    GetPage<SettingsView>(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage<ProfileView>(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage<CategoryGamesView>(
      name: AppRoutes.categoryGames,
      page: () => const CategoryGamesView(),
      binding: CategoryGamesBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}

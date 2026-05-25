import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/main_screen.dart';
import '../screens/ride_details_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/my_rides_screen.dart';
import '../screens/map_screen.dart';
import '../screens/create_ride_screen.dart';
import '../widgets/adaptive_layout.dart';

/// @file app_router.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Конфигурация маршрутизации приложения для поиска попутчиков.

/// @brief Провайдер маршрутизатора приложения на базе GoRouter.
/// 
/// Содержит описание всех путей, логику перенаправления (Guard) для защиты
/// маршрутов от неавторизованных пользователей и ShellRoute для адаптивного макета.
final routerProvider = Provider<GoRouter>((ref) {
  // Наблюдаем за состоянием авторизации для динамического редиректа.
  // Это позволяет автоматически отправлять пользователя на экран логина при выходе.
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    
    /// @brief Глобальная логика перенаправления.
    /// [WEB] Обеспечивает корректное отображение URL в адресной строке браузера и защиту путей.
    redirect: (context, state) {
      final isLoggedIn = authState != null;
      final isLoggingIn = state.matchedLocation == '/login';

      // Если пользователь не вошел и не на экране входа — отправляем на /login.
      if (!isLoggedIn && !isLoggingIn) return '/login';
      
      // Если пользователь уже вошел, но пытается попасть на /login — отправляем на главную.
      if (isLoggedIn && isLoggingIn) return '/';
      
      return null;
    },

    routes: [
      /// @brief Маршрут экрана входа/регистрации.
      /// Находится вне ShellRoute, так как на нем не должно быть общей навигации.
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      /// @brief Маршрут оболочки (ShellRoute) для вкладок приложения.
      /// Использует AdaptiveLayout для переключения между BottomNavigationBar и NavigationRail
      /// в зависимости от платформы и размера экрана.
      ShellRoute(
        builder: (context, state, child) {
          return AdaptiveLayout(child: child);
        },
        routes: [
          /// @brief Главный экран со списком доступных поездок.
          GoRoute(
            path: '/',
            builder: (context, state) => const MainScreen(),
            routes: [
              /// @brief Подмаршрут деталей конкретной поездки.
              /// @param id Уникальный идентификатор поездки из параметров пути.
              GoRoute(
                path: 'ride/:id',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return RideDetailsScreen(rideId: id);
                },
              ),
              /// @brief Маршрут экрана создания новой поездки.
              GoRoute(
                path: 'create-ride',
                builder: (context, state) => const CreateRideScreen(),
              ),
            ],
          ),

          /// @brief Маршрут экрана личных поездок пользователя и статистики.
          GoRoute(
            path: '/my-rides',
            builder: (context, state) => const MyRidesScreen(),
          ),

          /// @brief Маршрут экрана глобальных настроек приложения.
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),

          /// @brief Маршрут экрана интерактивной карты всех поездок.
          GoRoute(
            path: '/map',
            builder: (context, state) => const MapScreen(),
          ),
        ],
      ),
    ],
  );
});

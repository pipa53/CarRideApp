import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'l10n/app_localizations.dart';
import 'providers/theme_provider.dart';
import 'providers/locale_provider.dart';
import 'router/app_router.dart';
import 'models/ride.dart';
import 'models/user.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'providers/ride_provider.dart';
import 'providers/auth_provider.dart';

/// @file main.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Точка входа в приложение "Поиск попутчиков" с расширенной инициализацией.

/// @class LogoutIntent
/// @brief Интент для обработки глобального сочетания клавиш выхода.
class LogoutIntent extends Intent {
  const LogoutIntent();
}

/// @brief Точка входа в приложение.
Future<void> main() async {
  try {
    // Гарантируем инициализацию связки Flutter.
    WidgetsFlutterBinding.ensureInitialized();
    debugPrint('>>> [INIT] Flutter Binding initialized');
    
    // Инициализация базы данных Hive.
    await Hive.initFlutter();
    debugPrint('>>> [INIT] Hive base initialized');
    
    // Регистрация адаптеров для объектов.
    _registerHiveAdapters();
    debugPrint('>>> [INIT] Hive adapters registered');

    // Инициализация сервиса авторизации.
    final authService = AuthService();
    await authService.init();
    debugPrint('>>> [INIT] AuthService initialized');
    
    // Инициализация сервиса локального хранения.
    final storageService = StorageService();
    await storageService.init();
    debugPrint('>>> [INIT] StorageService initialized');

    runApp(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(authService),
          storageServiceProvider.overrideWithValue(storageService),
        ],
        child: const MyApp(),
      ),
    );
    debugPrint('>>> [INIT] Application running');
  } catch (e, stack) {
    debugPrint('!!! [FATAL ERROR] Failed to start application: $e');
    debugPrint(stack.toString());
  }
}

/// @brief Регистрация адаптеров Hive для пользовательских классов.
void _registerHiveAdapters() {
  try {
    // Регистрация адаптеров с проверкой ID для предотвращения конфликтов.
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(RideAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(UserAdapter());
  } catch (e) {
    debugPrint('Warning: Error registering adapters: $e');
  }
}

/// @class MyApp
/// @brief Корневой виджет приложения, настраивающий тему, локализацию и роутинг.
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);

    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyQ): const LogoutIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          LogoutIntent: CallbackAction<LogoutIntent>(
            onInvoke: (LogoutIntent intent) => ref.read(authProvider.notifier).logout(),
          ),
        },
        child: MaterialApp.router(
          title: 'Carpooling',
          debugShowCheckedModeBanner: false,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          themeMode: themeMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          routerConfig: router,
        ),
      ),
    );
  }
}

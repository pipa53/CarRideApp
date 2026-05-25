import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:lab9_project4_belskiy/l10n/app_localizations.dart';
import 'package:lab9_project4_belskiy/screens/login_screen.dart';
import 'package:lab9_project4_belskiy/screens/settings_screen.dart';
import 'package:lab9_project4_belskiy/screens/my_rides_screen.dart';
import 'package:lab9_project4_belskiy/screens/main_screen.dart';
import 'package:lab9_project4_belskiy/providers/auth_provider.dart';
import 'package:lab9_project4_belskiy/providers/ride_provider.dart';

import 'unit_test.mocks.dart';

/// @file widget_test.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Тесты для проверки корректности отображения UI-компонентов.

void main() {
  late MockAuthService mockAuth;
  late MockStorageService mockStorage;

  /// @brief Инициализация моков перед каждым тестом виджетов.
  setUp(() {
    mockAuth = MockAuthService();
    mockStorage = MockStorageService();
    
    // Настройка поведения моков для корректной загрузки экранов
    when(mockAuth.hasUsers).thenReturn(true);
    when(mockStorage.getAllRides()).thenReturn([]);
  });

  /// @brief Обертка для тестируемого виджета, предоставляющая необходимые провайдеры и локализацию.
  Widget createTestableWidget(Widget child) {
    return ProviderScope(
      overrides: [
        authServiceProvider.overrideWithValue(mockAuth),
        storageServiceProvider.overrideWithValue(mockStorage),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  group('Тестирование интерфейса (Widget Tests):', () {
    testWidgets('1. Экран логина: наличие полей ввода и кнопки', (tester) async {
      await tester.pumpWidget(createTestableWidget(const LoginScreen()));
      // Ждем завершения анимаций и обработки состояния
      await tester.pumpAndSettle(); 
      
      // Должно быть 2 текстовых поля (Email, Password)
      expect(find.byType(TextField), findsNWidgets(2));
      // Должна быть кнопка входа
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('2. Настройки: проверка разделов интерфейса', (tester) async {
      await tester.pumpWidget(createTestableWidget(const SettingsScreen()));
      // Проверяем наличие иконок, соответствующих разделам настроек
      expect(find.byIcon(Icons.palette), findsOneWidget); // Тема
      expect(find.byIcon(Icons.language), findsOneWidget); // Язык
      expect(find.byIcon(Icons.logout), findsOneWidget); // Выход
    });

    testWidgets('3. Мои поездки: отображение статистики бронирований', (tester) async {
      await tester.pumpWidget(createTestableWidget(const MyRidesScreen()));
      // Проверяем, что текст со статистикой (0) присутствует на экране
      expect(find.textContaining('0'), findsOneWidget);
    });

    testWidgets('4. Главный экран: кнопка создания и обновления', (tester) async {
      await tester.pumpWidget(createTestableWidget(const MainScreen()));
      await tester.pump();

      // Проверка наличия FAB (кнопка с плюсом)
      expect(find.byType(FloatingActionButton), findsOneWidget);
      // Проверка иконки обновления в AppBar
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('5. Проверка наличия Drawer (бокового меню) на главной', (tester) async {
      await tester.pumpWidget(createTestableWidget(const MainScreen()));
      await tester.pump();
      
      // Проверяем наличие иконки меню, которая открывает Drawer
      expect(find.byIcon(Icons.menu), findsOneWidget);
    });
  });
}

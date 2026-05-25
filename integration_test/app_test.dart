import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lab9_project4_belskiy/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// @file app_test.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Сквозные (E2E) интеграционные тесты приложения "Поиск попутчиков".

class TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.badCertificateCallback = (cert, host, port) => true;
    return client;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = TestHttpOverrides();

  group('Сквозное тестирование функционала:', () {
    
    /// @brief Вспомогательный метод для очистки данных перед тестом.
    Future<void> clearDatabases() async {
      await Hive.initFlutter();
      await Hive.close();
      await Hive.deleteBoxFromDisk('authBox');
      await Hive.deleteBoxFromDisk('registeredUsers');
      await Hive.deleteBoxFromDisk('rides');
    }

    /// @brief Общий метод для входа, чтобы не дублировать код в каждом тесте.
    Future<void> loginUser(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField).at(0), 'test@mail.com');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }

    testWidgets('1. Сценарий: Регистрация и проверка главного экрана', (tester) async {
      await clearDatabases();
      await app.main();
      await tester.pumpAndSettle();

      await loginUser(tester);
      
      // Проверяем, что мы на главном экране (видим список)
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('2. Сценарий: Навигация по разделам (Настройки и Мои поездки)', (tester) async {
      // Запускаем приложение (сессия должна сохраниться в Hive)
      await app.main();
      await tester.pumpAndSettle();

      // Если мы все еще на экране логина (сессия не подхватилась автоматически в тесте), входим
      if (find.byType(TextField).evaluate().isNotEmpty) {
        await loginUser(tester);
      }

      // Переход в раздел настроек
      // Ищем по иконке. В AdaptiveScaffold иконка может быть в NavigationRail или BottomNavBar
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.language), findsOneWidget);

      // Переход в раздел "Мои поездки"
      await tester.tap(find.byIcon(Icons.person_pin));
      await tester.pumpAndSettle();
      expect(find.textContaining('0'), findsOneWidget);
    });

    testWidgets('3. Сценарий: Работа с интерактивными элементами (Обновление и Меню)', (tester) async {
      await app.main();
      await tester.pumpAndSettle();

      if (find.byType(TextField).evaluate().isNotEmpty) {
        await loginUser(tester);
      }

      // Проверка кнопки обновления
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();

      // Проверка открытия Drawer (бокового меню)
      // На мобильных устройствах это обычно иконка 'menu' слева в AppBar
      final Finder drawerIcon = find.byIcon(Icons.menu);
      if (drawerIcon.evaluate().isNotEmpty) {
        await tester.tap(drawerIcon);
        await tester.pumpAndSettle();
        expect(find.byType(Drawer), findsOneWidget);
      }
    });
  });
}

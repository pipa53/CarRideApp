import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_adaptive_scaffold/flutter_adaptive_scaffold.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// @file adaptive_layout.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Адаптивный макет (оболочка) приложения с поддержкой десктопных меню.

/// @class AdaptiveLayout
/// @brief Виджет-оболочка, реализующий адаптивную навигацию и десктопное меню.
/// 
/// Обеспечивает корректное отображение навигационных элементов на разных платформах:
/// - MenuBar с горячими клавишами (Alt+буква) для Desktop.
/// - BottomNavigationBar для мобильных устройств.
/// - NavigationRail для планшетов.
class AdaptiveLayout extends ConsumerWidget {
  /// @brief Дочерний виджет (текущий экран), отображаемый внутри макета.
  final Widget child;

  const AdaptiveLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Доступ к локализации для именования пунктов меню.
    final l10n = AppLocalizations.of(context)!;
    // Определение текущего маршрута для синхронизации индекса навигации.
    final location = GoRouterState.of(context).matchedLocation;

    /// @brief Вспомогательная функция для расчета индекса выбранного элемента.
    int calculateSelectedIndex() {
      if (location == '/') return 0;
      if (location == '/my-rides') return 1;
      if (location == '/map') return 2;
      if (location == '/settings') return 3;
      return 0;
    }

    /// @brief Обработчик выбора пункта навигации (переход по маршрутам GoRouter).
    void onDestinationSelected(int index) {
      switch (index) {
        case 0: context.go('/'); break;
        case 1: context.go('/my-rides'); break;
        case 2: context.go('/map'); break;
        case 3: context.go('/settings'); break;
      }
    }

    // [ADAPTIVE] Проверка, является ли текущая платформа десктопной (нативная ОС, не Web).
    final bool isDesktop = !kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS);

    return Column(
      children: [
        // [DESKTOP] Верхнее горизонтальное меню (MenuBar) для настольных ОС.
        if (isDesktop)
          MenuBar(
            children: [
              // Группа меню "Файл" с поддержкой акселераторов (Alt+Ф).
              SubmenuButton(
                menuChildren: [
                  MenuItemButton(
                    onPressed: () => context.go('/'),
                    child: MenuAcceleratorLabel(l10n.rides),
                  ),
                  MenuItemButton(
                    onPressed: () => ref.read(authProvider.notifier).logout(),
                    child: MenuAcceleratorLabel(l10n.logout),
                  ),
                ],
                child: const MenuAcceleratorLabel('&Файл'),
              ),
              // Группа меню "Правка" (Alt+П).
              SubmenuButton(
                menuChildren: [
                  MenuItemButton(
                    onPressed: () => context.go('/settings'),
                    child: MenuAcceleratorLabel(l10n.settings),
                  ),
                ],
                child: const MenuAcceleratorLabel('&Правка'),
              ),
            ],
          ),
        // Основная область приложения с адаптивным скаффолдом.
        Expanded(
          child: AdaptiveScaffold(
            selectedIndex: calculateSelectedIndex(),
            onSelectedIndexChange: onDestinationSelected,
            // Пункты назначения для всех видов навигации (Bottom/Rail/Side).
            destinations: [
              NavigationDestination(icon: const Icon(Icons.directions_car), label: l10n.rides),
              NavigationDestination(icon: const Icon(Icons.person_pin), label: l10n.myRides),
              NavigationDestination(icon: const Icon(Icons.map), label: l10n.map),
              NavigationDestination(icon: const Icon(Icons.settings), label: l10n.settings),
            ],
            // Текущее содержимое экрана.
            body: (_) => child,
          ),
        ),
      ],
    );
  }
}

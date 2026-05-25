import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animations/animations.dart';
import '../providers/ride_provider.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart';
import 'ride_details_screen.dart';

/// @file main_screen.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Главный экран со списком всех доступных поездок.

/// @class MainScreen
/// @brief Главный экран приложения со списком поездок.
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

/// @class _MainScreenState
/// @brief Состояние главного экрана.
class _MainScreenState extends ConsumerState<MainScreen> {
  @override
  void initState() {
    super.initState();
    // Инициализация загрузки данных при первом запуске экрана.
    Future.microtask(() => ref.read(rideProvider.notifier).loadRides());
  }

  @override
  Widget build(BuildContext context) {
    // Получение текущего состояния поездок из Riverpod.
    final state = ref.watch(rideProvider);
    // Доступ к локализации для поддержки многоязычности.
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.searchRides),
        actions: [
          // Кнопка принудительного обновления списка данных.
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(rideProvider.notifier).loadRides(),
            tooltip: l10n.refresh,
          ),
        ],
      ),
      // [ADAPTIVE] Боковое меню (Drawer) для мобильной навигации.
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Заголовок меню с брендированием.
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.directions_car, size: 48, color: Colors.white),
                  const SizedBox(height: 10),
                  Text(
                    l10n.appTitle,
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ],
              ),
            ),
            // Ссылка на экран настроек.
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text(l10n.settings),
              onTap: () {
                Navigator.pop(context);
                context.go('/settings');
              },
            ),
            // Кнопка выхода из аккаунта.
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.logout),
              onTap: () {
                Navigator.pop(context);
                ref.read(authProvider.notifier).logout();
              },
            ),
          ],
        ),
      ),
      // Основное содержимое: индикатор загрузки или список карточек.
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                // Адаптивное определение количества колонок сетки в зависимости от ширины окна.
                final int crossAxisCount = constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
                
                if (state.rides.isEmpty) {
                  return Center(child: Text(l10n.noRides));
                }

                // Сетка (Grid) с карточками поездок.
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: constraints.maxWidth > 600 ? 2.5 : 2.0,
                  ),
                  itemCount: state.rides.length,
                  itemBuilder: (context, index) {
                    final ride = state.rides[index];
                    // Анимация плавного перехода к экрану деталей.
                    return OpenContainer(
                      transitionDuration: const Duration(milliseconds: 500),
                      openBuilder: (context, _) => RideDetailsScreen(rideId: ride.id!),
                      closedElevation: 2,
                      closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      closedBuilder: (context, openContainer) => Card(
                        margin: EdgeInsets.zero,
                        child: GestureDetector(
                          // Реализация контекстного меню по нажатию правой кнопкой мыши (для Desktop).
                          onSecondaryTapDown: (details) {
                            final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
                            showMenu(
                              context: context,
                              position: RelativeRect.fromRect(
                                details.globalPosition & const Size(48, 48),
                                Offset.zero & overlay.size,
                              ),
                              items: [
                                PopupMenuItem(
                                  onTap: openContainer,
                                  child: Row(
                                    children: [
                                      const Icon(Icons.info_outline, size: 20),
                                      const SizedBox(width: 8),
                                      Text(l10n.details),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  onTap: () => ref.read(rideProvider.notifier).loadRides(),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.refresh, size: 20),
                                      const SizedBox(width: 8),
                                      Text(l10n.refresh),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                          child: InkWell(
                            onTap: openContainer,
                            mouseCursor: SystemMouseCursors.click,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Заголовок карточки с городами и ценой.
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${ride.fromCity} ➔ ${ride.toCity}',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${ride.price} BYN', 
                                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  // Информационная строка о дате поездки.
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${l10n.date}: ${ride.dateTime.toString().split(' ')[0]}', 
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                  // Информационная строка об имени водителя.
                                  Row(
                                    children: [
                                      const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          '${l10n.driver}: ${ride.driverName}', 
                                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
      // Кнопка для быстрого перехода к созданию новой поездки.
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/create-ride'),
        tooltip: l10n.createRide,
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ride_provider.dart';
import '../l10n/app_localizations.dart';

/// @file my_rides_screen.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Экран личной статистики и управления своими поездками.

/// @class MyRidesScreen
/// @brief Виджет, отображающий список забронированных и созданных пользователем поездок.
class MyRidesScreen extends ConsumerWidget {
  const MyRidesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Получение текущего состояния поездок.
    final state = ref.watch(rideProvider);
    // Инициализация локализации.
    final l10n = AppLocalizations.of(context)!;

    // Фильтрация: поездки, которые забронировал пользователь.
    final bookedRides = state.rides.where((r) => state.bookedRideIds.contains(r.id)).toList();
    // Фильтрация: поездки, созданные пользователем (имитация по имени).
    final createdRides = state.rides.where((r) => r.driverName.contains('Тимофей') && !state.bookedRideIds.contains(r.id)).toList();
    // Объединенный список "моих" поездок.
    final allMyRides = [...bookedRides, ...createdRides];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myRides)),
      body: Column(
        children: [
          // Верхний блок со статистикой активности пользователя.
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            child: Column(
              children: [
                const Icon(Icons.stars, size: 48, color: Colors.amber),
                const SizedBox(height: 10),
                Text(
                  l10n.totalBookings(state.totalBookingsCount),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          // Основная часть: список поездок с возможностью отмены или удаления.
          Expanded(
            child: allMyRides.isEmpty
                ? Center(child: Text(l10n.noRides))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: allMyRides.length,
                    itemBuilder: (context, index) {
                      final ride = allMyRides[index];
                      final bool isBooked = state.bookedRideIds.contains(ride.id);
                      
                      return Card(
                        child: ListTile(
                          // Разная иконка в зависимости от статуса (бронь или своя).
                          leading: Icon(isBooked ? Icons.check_circle : Icons.drive_eta, color: isBooked ? Colors.green : Colors.blue),
                          title: Text('${ride.fromCity} ➔ ${ride.toCity}'),
                          subtitle: Text('${l10n.date}: ${ride.dateTime.toString().split(' ')[0]}'),
                          trailing: IconButton(
                            icon: Icon(isBooked ? Icons.cancel_outlined : Icons.delete_outline, color: Colors.red),
                            onPressed: () {
                              if (isBooked) {
                                // Обработка отмены бронирования через провайдер.
                                ref.read(rideProvider.notifier).cancelBooking(ride.id!, 'Бронирование отменено');
                              } else {
                                // Обработка удаления созданной поездки.
                                ref.read(rideProvider.notifier).deleteRide(ride.id!);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

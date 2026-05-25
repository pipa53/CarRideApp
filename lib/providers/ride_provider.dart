import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ride.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

/// @file ride_provider.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Управление состоянием поездок и историей бронирований.

/// @class RideState
/// @brief Состояние списка поездок и статистики пользователя.
class RideState {
  /// Список всех доступных поездок.
  final List<Ride> rides;
  /// Список ID поездок, забронированных текущим пользователем.
  final List<String> bookedRideIds;
  /// Флаг процесса загрузки.
  final bool isLoading;
  /// Общее количество бронирований за всё время.
  final int totalBookingsCount;

  /// @brief Конструктор состояния.
  RideState({
    this.rides = const [],
    this.bookedRideIds = const [],
    this.isLoading = false,
    this.totalBookingsCount = 0,
  });

  /// @brief Метод для создания копии состояния с измененными полями.
  RideState copyWith({
    List<Ride>? rides,
    List<String>? bookedRideIds,
    bool? isLoading,
    int? totalBookingsCount,
  }) {
    return RideState(
      rides: rides ?? this.rides,
      bookedRideIds: bookedRideIds ?? this.bookedRideIds,
      isLoading: isLoading ?? this.isLoading,
      totalBookingsCount: totalBookingsCount ?? this.totalBookingsCount,
    );
  }
}

/// @class RideNotifier
/// @brief Бизнес-логика управления поездками.
class RideNotifier extends StateNotifier<RideState> {
  final StorageService _storageService;

  /// @brief Конструктор нотификатора.
  /// @param _storageService Сервис для работы с локальной БД.
  RideNotifier(this._storageService) : super(RideState());

  /// @brief Загрузка данных из Hive и SharedPreferences в состояние.
  Future<void> loadRides() async {
    state = state.copyWith(isLoading: true);
    try {
      final rides = _storageService.getAllRides();
      final prefs = await SharedPreferences.getInstance();
      final count = prefs.getInt('total_bookings_count') ?? 0;
      final bookedIds = prefs.getStringList('booked_ride_ids') ?? [];

      state = state.copyWith(
        rides: rides,
        bookedRideIds: bookedIds,
        totalBookingsCount: count,
        isLoading: false,
      );
    } catch (e, stack) {
      state = state.copyWith(isLoading: false);
      // [DEBUG] Вывод ошибки в консоль согласно требованиям ТЗ
      debugPrint('Ошибка при загрузке поездок: $e');
      debugPrint(stack.toString());
    }
  }

  /// @brief Добавление новой поездки в систему.
  /// @param ride Модель новой поездки.
  Future<void> addRide(Ride ride) async {
    await _storageService.addRide(ride);
    await loadRides();
  }

  /// @brief Удаление поездки из системы.
  /// @param id Идентификатор поездки.
  Future<void> deleteRide(String id) async {
    await _storageService.deleteRide(id);
    await loadRides();
  }

  /// @brief Бронирование места в выбранной поездке.
  /// @param rideId ID поездки.
  /// @param message Сообщение для уведомления.
  Future<void> bookRide(String rideId, String message) async {
    if (state.bookedRideIds.contains(rideId)) return;

    final prefs = await SharedPreferences.getInstance();
    final newBookedIds = [...state.bookedRideIds, rideId];
    await prefs.setStringList('booked_ride_ids', newBookedIds);
    await prefs.setInt('total_bookings_count', state.totalBookingsCount + 1);

    final rideIndex = state.rides.indexWhere((r) => r.id == rideId);
    if (rideIndex != -1) {
      final ride = state.rides[rideIndex];
      if (ride.availableSeats > 0) {
        final updatedRide = Ride(
          id: ride.id,
          fromCity: ride.fromCity,
          toCity: ride.toCity,
          dateTime: ride.dateTime,
          availableSeats: ride.availableSeats - 1,
          price: ride.price,
          driverName: ride.driverName,
          description: ride.description,
          fromLat: ride.fromLat,
          fromLng: ride.fromLng,
          toLat: ride.toLat,
          toLng: ride.toLng,
        );
        await _storageService.addRide(updatedRide);
      }
    }
    await loadRides();
    NotificationService.showNotification(message);
  }

  /// @brief Отмена бронирования.
  /// @param rideId ID поездки.
  /// @param message Сообщение для уведомления.
  Future<void> cancelBooking(String rideId, String message) async {
    if (!state.bookedRideIds.contains(rideId)) return;

    final prefs = await SharedPreferences.getInstance();
    final newBookedIds = state.bookedRideIds.where((id) => id != rideId).toList();
    await prefs.setStringList('booked_ride_ids', newBookedIds);
    
    final newCount = state.totalBookingsCount > 0 ? state.totalBookingsCount - 1 : 0;
    await prefs.setInt('total_bookings_count', newCount);

    final rideIndex = state.rides.indexWhere((r) => r.id == rideId);
    if (rideIndex != -1) {
      final ride = state.rides[rideIndex];
      final updatedRide = Ride(
        id: ride.id,
        fromCity: ride.fromCity,
        toCity: ride.toCity,
        dateTime: ride.dateTime,
        availableSeats: ride.availableSeats + 1,
        price: ride.price,
        driverName: ride.driverName,
        description: ride.description,
        fromLat: ride.fromLat,
        fromLng: ride.fromLng,
        toLat: ride.toLat,
        toLng: ride.toLng,
      );
      await _storageService.addRide(updatedRide);
    }
    await loadRides();
    NotificationService.showNotification(message);
  }
}

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

final rideProvider = StateNotifierProvider<RideNotifier, RideState>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return RideNotifier(storage);
});

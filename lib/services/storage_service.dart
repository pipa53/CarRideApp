import 'package:hive_flutter/hive_flutter.dart';
import '../models/ride.dart';

/// @file storage_service.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Сервис для работы с локальным хранилищем данных поездок.

/// @class StorageService
/// @brief Класс для управления локальной базой данных Hive.
/// 
/// Отвечает за сохранение, получение и удаление данных о поездках.
class StorageService {
  static const String _ridesBox = 'rides';

  /// @brief Инициализация хранилища и загрузка начальных данных при необходимости.
  Future<void> init() async {
    await Hive.openBox<Ride>(_ridesBox);
    if (Hive.box<Ride>(_ridesBox).isEmpty) {
      await _seedData();
    }
  }

  /// @brief Заполнение базы данных тестовыми данными при первом запуске.
  Future<void> _seedData() async {
    final box = Hive.box<Ride>(_ridesBox);
    final initialRides = [
      Ride(
        id: '1',
        fromCity: 'Минск',
        toCity: 'Брест',
        dateTime: DateTime.now().add(const Duration(days: 1)),
        availableSeats: 3,
        price: 15.0,
        driverName: 'Сергей',
        description: 'Поедем по трассе М1.',
        fromLat: 53.9006, fromLng: 27.5590,
        toLat: 52.0977, toLng: 23.7341,
      ),
      Ride(
        id: '2',
        fromCity: 'Гомель',
        toCity: 'Минск',
        dateTime: DateTime.now().add(const Duration(hours: 5)),
        availableSeats: 2,
        price: 12.5,
        driverName: 'Александр',
        description: 'Есть место для багажа.',
        fromLat: 52.4345, fromLng: 30.9754,
        toLat: 53.9006, toLng: 27.5590,
      ),
      Ride(
        id: '3',
        fromCity: 'Витебск',
        toCity: 'Могилев',
        dateTime: DateTime.now().add(const Duration(days: 2)),
        availableSeats: 4,
        price: 10.0,
        driverName: 'Мария',
        description: 'Не курю в машине.',
        fromLat: 55.1904, fromLng: 30.2049,
        toLat: 53.9007, toLng: 30.3314,
      ),
    ];
    for (var r in initialRides) {
      await box.put(r.id, r);
    }
  }

  /// @brief Получение всех сохраненных поездок.
  /// @return Список объектов Ride.
  List<Ride> getAllRides() => Hive.box<Ride>(_ridesBox).values.toList();
  
  /// @brief Добавление или обновление поездки в локальном хранилище.
  /// @param ride Объект поездки для сохранения.
  Future<void> addRide(Ride ride) async {
    final box = Hive.box<Ride>(_ridesBox);
    final id = ride.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    await box.put(id, ride);
  }

  /// @brief Удаление поездки по её идентификатору.
  /// @param id Уникальный ID поездки.
  Future<void> deleteRide(String id) async {
    final box = Hive.box<Ride>(_ridesBox);
    await box.delete(id);
  }

  /// @brief Полная очистка кеша и сброс данных к начальному состоянию.
  Future<void> clearCache() async {
    final box = Hive.box<Ride>(_ridesBox);
    await box.clear();
    await _seedData();
  }
}

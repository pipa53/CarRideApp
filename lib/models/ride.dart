import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ride.g.dart';

/// @file ride.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Модель данных для поездки (Carpooling).

/// @class Ride
/// @brief Класс, представляющий модель данных для поездки.
/// 
/// Содержит информацию о маршруте, водителе, цене и координатах для карты.
/// Используется для передачи данных между экранами и хранения в Hive.
@JsonSerializable()
@HiveType(typeId: 3)
class Ride extends HiveObject {
  /// @brief Уникальный идентификатор поездки.
  @HiveField(0)
  final String? id;

  /// @brief Город точки отправления.
  @HiveField(1)
  final String fromCity;

  /// @brief Город точки назначения.
  @HiveField(2)
  final String toCity;

  /// @brief Дата и время запланированной поездки.
  @HiveField(3)
  final DateTime dateTime;

  /// @brief Количество оставшихся свободных мест.
  @HiveField(4)
  final int availableSeats;

  /// @brief Стоимость поездки за одно место.
  @HiveField(5)
  final double price;

  /// @brief Имя водителя.
  @HiveField(6)
  final String driverName;

  /// @brief Дополнительное описание или примечания.
  @HiveField(7)
  final String description;

  /// @brief Координаты точки отправления (широта).
  @HiveField(8)
  final double? fromLat;

  /// @brief Координаты точки отправления (долгота).
  @HiveField(9)
  final double? fromLng;

  /// @brief Координаты точки прибытия (широта).
  @HiveField(10)
  final double? toLat;

  /// @brief Координаты точки прибытия (долгота).
  @HiveField(11)
  final double? toLng;

  /// @brief Конструктор модели поездки.
  /// 
  /// @param id Идентификатор.
  /// @param fromCity Город отправления.
  /// @param toCity Город прибытия.
  /// @param dateTime Время.
  /// @param availableSeats Свободные места.
  /// @param price Цена.
  /// @param driverName Имя водителя.
  /// @param description Описание.
  /// @param fromLat Широта старта.
  /// @param fromLng Долгота старта.
  /// @param toLat Широта финиша.
  /// @param toLng Долгота финиша.
  Ride({
    this.id,
    required this.fromCity,
    required this.toCity,
    required this.dateTime,
    required this.availableSeats,
    required this.price,
    required this.driverName,
    this.description = '',
    this.fromLat,
    this.fromLng,
    this.toLat,
    this.toLng,
  });

  /// @brief Фабричный метод для создания объекта из JSON.
  /// @param json Данные в формате Map.
  /// @return Экземпляр Ride.
  factory Ride.fromJson(Map<String, dynamic> json) => _$RideFromJson(json);
  
  /// @brief Метод для преобразования объекта в JSON.
  /// @return Данные в формате Map.
  Map<String, dynamic> toJson() => _$RideToJson(this);
}

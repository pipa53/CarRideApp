import 'package:dio/dio.dart';
import '../models/ride.dart';

/// @file network_service.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Сервис для сетевого взаимодействия с API.

/// @class NetworkService
/// @brief Класс для обработки HTTP-запросов к бэкенду.
class NetworkService {
  /// Клиент для выполнения запросов.
  final Dio _dio;

  /// @brief Конструктор сервиса.
  /// @param _dio Экземпляр Dio.
  NetworkService(this._dio);

  /// @brief Получение актуального списка поездок с удаленного сервера.
  /// @return Список объектов Ride или пустой список в случае ошибки.
  Future<List<Ride>> getRides() async {
    try {
      final response = await _dio.get('https://api.example.com/rides');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Ride.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}

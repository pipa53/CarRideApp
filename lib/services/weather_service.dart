import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

/// @file weather_service.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Сервис для получения погоды и геокодинга через OpenWeatherMap API.

/// @class WeatherData
/// @brief Контейнер для хранения данных о погоде в конкретной точке.
class WeatherData {
  /// Температура в градусах Цельсия.
  final double temp;
  /// Код иконки погоды.
  final String iconCode;
  /// Текстовое описание погоды.
  final String description;
  /// Широта местоположения.
  final double? lat;
  /// Долгота местоположения.
  final double? lon;

  /// @brief Конструктор данных погоды.
  WeatherData({
    required this.temp, 
    required this.iconCode, 
    required this.description,
    this.lat,
    this.lon,
  });
}

/// @class WeatherService
/// @brief Сервис для взаимодействия с OpenWeatherMap API.
class WeatherService {
  /// HTTP-клиент для запросов.
  final Dio _dio = Dio();
  /// Ключ API.
  static const String _apiKey = 'c1175509d3e979fd3cfc6bd953ec5bdb';
  /// Базовый URL API.
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  /// @brief Получение данных о погоде по названию города.
  /// @param city Название города.
  /// @return Объект WeatherData или null.
  Future<WeatherData?> getWeatherData(String city) async {
    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {
          'q': city,
          'appid': _apiKey,
          'units': 'metric',
          'lang': 'ru',
        },
      );
      return _processResponse(response);
    } catch (e) {
      debugPrint('Исключение при получении погоды по городу ($city): $e');
      return null;
    }
  }

  /// @brief Получение данных о погоде по географическим координатам.
  /// @param lat Широта.
  /// @param lon Долгота.
  /// @return Объект WeatherData или null.
  Future<WeatherData?> getWeatherByCoords(double lat, double lon) async {
    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': 'metric',
          'lang': 'ru',
        },
      );
      return _processResponse(response);
    } catch (e) {
      debugPrint('Исключение при получении погоды по координатам ($lat, $lon): $e');
      return null;
    }
  }

  /// @brief Внутренний метод обработки ответа от API.
  /// @param response Ответ от Dio.
  /// @return Объект WeatherData или null.
  WeatherData? _processResponse(Response response) {
    if (response.statusCode == 200) {
      final data = response.data;
      return WeatherData(
        temp: data['main']['temp'].toDouble(),
        iconCode: data['weather'][0]['icon'],
        description: data['weather'][0]['description'],
        lat: data['coord']?['lat']?.toDouble(),
        lon: data['coord']?['lon']?.toDouble(),
      );
    }
    return null;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../l10n/app_localizations.dart';
import '../providers/ride_provider.dart';
import '../services/weather_service.dart';

/// @file ride_details_screen.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Экран подробной информации о конкретной поездке.

/// @class RideDetailsScreen
/// @brief Виджет, отображающий детали маршрута, карту и данные о погоде.
/// 
/// Особенности:
/// 1. Интерактивная карта с визуализацией маршрута.
/// 2. Загрузка погоды в реальном времени через WeatherService (API OpenWeatherMap).
/// 3. Логика бронирования с мгновенным обновлением состояния через Riverpod.
class RideDetailsScreen extends ConsumerStatefulWidget {
  /// @brief Уникальный идентификатор отображаемой поездки.
  final String rideId;

  const RideDetailsScreen({super.key, required this.rideId});

  @override
  ConsumerState<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

/// @class _RideDetailsScreenState
/// @brief Состояние экрана деталей, отвечающее за загрузку погоды и отрисовку карты.
class _RideDetailsScreenState extends ConsumerState<RideDetailsScreen> {
  /// Сервис для получения данных о погоде.
  final WeatherService _weatherService = WeatherService();
  
  /// Состояние данных о погоде для точек маршрута.
  WeatherData? _weatherFrom;
  WeatherData? _weatherTo;
  
  /// Географические координаты точек для отрисовки на карте.
  LatLng? _fromCoords;
  LatLng? _toCoords;
  
  /// Флаги индикации процесса загрузки сетевых данных.
  bool _isLoadingFrom = true;
  bool _isLoadingTo = true;

  @override
  void initState() {
    super.initState();
    // Инициализация загрузки данных во фрейме после отрисовки.
    Future.microtask(() => _initializeData());
  }

  /// @brief Подготовка данных: получение модели из провайдера и запуск геокодинга/погоды.
  void _initializeData() {
    final ride = ref.read(rideProvider).rides.firstWhere((r) => r.id == widget.rideId);
    
    // Использование сохраненных координат или запуск поиска по названию.
    _fromCoords = (ride.fromLat != null) ? LatLng(ride.fromLat!, ride.fromLng!) : null;
    _toCoords = (ride.toLat != null) ? LatLng(ride.toLat!, ride.toLng!) : null;
    
    _loadSourceWeather(ride.fromCity);
    _loadDestWeather(ride.toCity);
  }

  /// @brief Загрузка погоды и координат для точки отправления.
  Future<void> _loadSourceWeather(String city) async {
    try {
      WeatherData? data;
      if (_fromCoords != null) {
        data = await _weatherService.getWeatherByCoords(_fromCoords!.latitude, _fromCoords!.longitude);
      } else {
        data = await _weatherService.getWeatherData(city);
        if (data != null && data.lat != null && data.lon != null) {
          if (mounted) setState(() => _fromCoords = LatLng(data!.lat!, data.lon!));
        }
      }
      if (mounted) setState(() { _weatherFrom = data; _isLoadingFrom = false; });
    } catch (e) { 
      if (mounted) setState(() => _isLoadingFrom = false); 
    }
  }

  /// @brief Загрузка погоды и координат для точки прибытия.
  Future<void> _loadDestWeather(String city) async {
    try {
      WeatherData? data;
      if (_toCoords != null) {
        data = await _weatherService.getWeatherByCoords(_toCoords!.latitude, _toCoords!.longitude);
      } else {
        data = await _weatherService.getWeatherData(city);
        if (data != null && data.lat != null && data.lon != null) {
          if (mounted) setState(() => _toCoords = LatLng(data!.lat!, data.lon!));
        }
      }
      if (mounted) setState(() { _weatherTo = data; _isLoadingTo = false; });
    } catch (e) { 
      if (mounted) setState(() => _isLoadingTo = false); 
    }
  }

  /// @brief Обработчик нажатия кнопки бронирования.
  void _onBookPressed() async {
    final l10n = AppLocalizations.of(context)!;
    await ref.read(rideProvider.notifier).bookRide(widget.rideId, l10n.bookingSuccess);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.bookingSuccess),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  /// @brief Вспомогательный метод для построения виджета погодного индикатора.
  Widget _buildWeatherItem(String city, WeatherData? data, bool isLoading, AppLocalizations l10n, bool isFrom) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (isLoading)
            const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
          else
            const Icon(Icons.wb_sunny_outlined, size: 28, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              data != null
                  ? '${isFrom ? l10n.from : l10n.weatherIn} $city: ${data.temp.toStringAsFixed(1)}°C (${data.description})'
                  : '${isFrom ? l10n.from : l10n.weatherIn} $city: --°C',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Получение актуальных данных поездки из состояния.
    final state = ref.watch(rideProvider);
    final ride = state.rides.firstWhere((r) => r.id == widget.rideId);
    final l10n = AppLocalizations.of(context)!;
    // Проверка наличия координат для корректного отображения карты.
    final bool showMap = _fromCoords != null && _toCoords != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.details)),
      body: Column(
        children: [
          // Верхняя панель: Интерактивная карта OpenStreetMap с маршрутом.
          SizedBox(
            height: 250,
            child: showMap 
              ? FlutterMap(
                  options: MapOptions(
                    // Центрирование карты посередине между точками отправления и прибытия.
                    initialCenter: LatLng(
                      (_fromCoords!.latitude + _toCoords!.latitude) / 2,
                      (_fromCoords!.longitude + _toCoords!.longitude) / 2,
                    ),
                    initialZoom: 6,
                  ),
                  children: [
                    // Слой тайлов OSM.
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.lab9_project4_belskiy',
                    ),
                    // Отрисовка линии маршрута (Polyline) между городами.
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [_fromCoords!, _toCoords!],
                          color: Colors.blue.withValues(alpha: 0.7),
                          strokeWidth: 5,
                        ),
                      ],
                    ),
                    // Размещение маркеров в начале и конце пути.
                    MarkerLayer(
                      markers: [
                        Marker(point: _fromCoords!, child: const Icon(Icons.location_on, color: Colors.green, size: 30)),
                        Marker(point: _toCoords!, child: const Icon(Icons.location_on, color: Colors.red, size: 30)),
                      ],
                    ),
                  ],
                )
              : const Center(child: CircularProgressIndicator()),
          ),
          
          // Основной контент: текстовая информация о поездке и погодные условия.
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Название маршрута.
                Text('${ride.fromCity} ➔ ${ride.toCity}', 
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                
                // Секция погодных условий для точек старта и финиша.
                _buildWeatherItem(ride.fromCity, _weatherFrom, _isLoadingFrom, l10n, true),
                _buildWeatherItem(ride.toCity, _weatherTo, _isLoadingTo, l10n, false),
                
                const Divider(height: 32),
                
                // Детальный список параметров поездки (водитель, места, цена).
                ListTile(
                  leading: const Icon(Icons.person, color: Colors.blue),
                  title: Text(l10n.driver),
                  subtitle: Text(ride.driverName),
                ),
                ListTile(
                  leading: const Icon(Icons.airline_seat_recline_normal, color: Colors.blue),
                  title: Text(l10n.seats),
                  subtitle: Text('${ride.availableSeats}'),
                ),
                ListTile(
                  leading: const Icon(Icons.money, color: Colors.green),
                  title: Text(l10n.price),
                  subtitle: Text('${ride.price} BYN'),
                ),
                
                const SizedBox(height: 30),
                
                // Интерактивная кнопка бронирования.
                ElevatedButton(
                  onPressed: ride.availableSeats > 0 ? _onBookPressed : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(l10n.book.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../providers/ride_provider.dart';

/// @file map_screen.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Экран с интерактивной картой всех доступных поездок.

/// @class MapScreen
/// @brief Виджет интерактивной карты.
/// 
/// Отображает точки отправления и прибытия всех поездок в системе.
/// Использует AutomaticKeepAliveClientMixin для сохранения состояния карты при переключении вкладок.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

/// @class _MapScreenState
/// @brief Состояние экрана карты с логикой формирования маркеров из данных Riverpod.
class _MapScreenState extends ConsumerState<MapScreen> with AutomaticKeepAliveClientMixin {
  /// @brief Сохранение состояния виджета в памяти для плавного переключения.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    // Вызов метода базового класса для корректной работы KeepAlive.
    super.build(context);
    // Наблюдение за состоянием всех поездок.
    final rideState = ref.watch(rideProvider);
    // Доступ к локализованным строкам.
    final l10n = AppLocalizations.of(context)!;

    // Сбор маркеров на основе координат всех существующих в системе поездок.
    final markers = <Marker>[];
    for (var ride in rideState.rides) {
      // Маркер точки отправления (зеленый).
      if (ride.fromLat != null) {
        markers.add(Marker(
          point: LatLng(ride.fromLat!, ride.fromLng!),
          child: GestureDetector(
            onTap: () => context.push('/ride/${ride.id}'),
            child: const Icon(Icons.location_on, color: Colors.green, size: 30),
          ),
        ));
      }
      // Маркер точки прибытия (красный).
      if (ride.toLat != null) {
        markers.add(Marker(
          point: LatLng(ride.toLat!, ride.toLng!),
          child: GestureDetector(
            onTap: () => context.push('/ride/${ride.id}'),
            child: const Icon(Icons.location_on, color: Colors.red, size: 30),
          ),
        ));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.map)),
      body: FlutterMap(
        options: const MapOptions(
          // Центрирование карты на Минске по умолчанию.
          initialCenter: LatLng(53.9006, 27.5590),
          initialZoom: 7.0,
        ),
        children: [
          // Основной слой карты (OpenStreetMap).
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.lab9_project4_belskiy',
          ),
          // Слой для отображения интерактивных маркеров поездок.
          MarkerLayer(markers: markers),
        ],
      ),
    );
  }
}

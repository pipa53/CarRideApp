import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// @file map_picker_screen.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Экран выбора точки на интерактивной карте.

/// @class MapPickerScreen
/// @brief Виджет, позволяющий пользователю указать координаты нажатием на карту.
class MapPickerScreen extends StatefulWidget {
  /// Заголовок в AppBar (например, "Откуда" или "Куда").
  final String title;
  
  const MapPickerScreen({super.key, required this.title});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

/// @class _MapPickerScreenState
/// @brief Состояние экрана выбора точки, управляющее отображением маркера.
class _MapPickerScreenState extends State<MapPickerScreen> {
  /// Координаты точки, на которую нажал пользователь.
  LatLng? _selectedPoint;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          // Кнопка подтверждения выбора. Появляется только когда точка уже отмечена.
          if (_selectedPoint != null)
            IconButton(
              icon: const Icon(Icons.check, color: Colors.green, size: 28),
              onPressed: () => Navigator.pop(context, _selectedPoint),
              tooltip: 'Подтвердить выбор',
            ),
        ],
      ),
      // Использование Stack для наложения подсказки поверх карты.
      body: Stack(
        children: [
          // Основной компонент карты OpenStreetMap.
          FlutterMap(
            options: MapOptions(
              // Начальная точка — Минск.
              initialCenter: const LatLng(53.9, 27.56), 
              initialZoom: 6,
              // Обработка одиночного касания по карте для установки маркера.
              onTap: (tapPosition, point) => setState(() => _selectedPoint = point),
            ),
            children: [
              // Слой отрисовки тайлов карты.
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.lab9',
              ),
              // Слой отрисовки маркера на месте выбора.
              if (_selectedPoint != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedPoint!,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                  ],
                ),
            ],
          ),
          // Нижняя панель-подсказка для пользователя.
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Нажмите на карту, чтобы выбрать место',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

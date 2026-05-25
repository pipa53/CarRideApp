import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../providers/ride_provider.dart';
import '../models/ride.dart';
import 'map_picker_screen.dart';

/// @file create_ride_screen.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Экран создания новой поездки пользователем.

/// @class CreateRideScreen
/// @brief Виджет формы для ввода параметров новой поездки.
/// 
/// Позволяет вводить города, цену, места и выбирать координаты на карте.
class CreateRideScreen extends ConsumerStatefulWidget {
  const CreateRideScreen({super.key});

  @override
  ConsumerState<CreateRideScreen> createState() => _CreateRideScreenState();
}

class _CreateRideScreenState extends ConsumerState<CreateRideScreen> {
  /// Ключ для валидации текстовых полей формы.
  final _formKey = GlobalKey<FormState>();
  
  /// Контроллеры для управления вводом названий городов.
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  
  /// Переменные для хранения числовых параметров.
  int _seats = 1;
  double _price = 0.0;
  String _driverName = 'Тимофей';
  
  /// Координаты, выбранные пользователем на интерактивной карте.
  LatLng? _fromPoint;
  LatLng? _toPoint;

  @override
  void dispose() {
    // Освобождение ресурсов при закрытии экрана.
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  /// @brief Переход к экрану карты для выбора точных координат.
  Future<void> _pickLocation(bool isFrom) async {
    final l10n = AppLocalizations.of(context)!;
    final LatLng? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapPickerScreen(title: isFrom ? l10n.fromCity : l10n.toCity),
      ),
    );

    if (result != null) {
      setState(() {
        if (isFrom) {
          _fromPoint = result;
          // Автоматическая подстановка координат, если поле пустое.
          if (_fromController.text.isEmpty) {
            _fromController.text = '${result.latitude.toStringAsFixed(4)}, ${result.longitude.toStringAsFixed(4)}';
          }
        } else {
          _toPoint = result;
          if (_toController.text.isEmpty) {
            _toController.text = '${result.latitude.toStringAsFixed(4)}, ${result.longitude.toStringAsFixed(4)}';
          }
        }
      });
    }
  }

  /// @brief Валидация и сохранение новой поездки.
  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final ride = Ride(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fromCity: _fromController.text,
        toCity: _toController.text,
        dateTime: DateTime.now().add(const Duration(days: 1)),
        availableSeats: _seats,
        price: _price,
        driverName: _driverName,
        fromLat: _fromPoint?.latitude,
        fromLng: _fromPoint?.longitude,
        toLat: _toPoint?.latitude,
        toLng: _toPoint?.longitude,
      );

      // Вызов провайдера для записи в Hive.
      await ref.read(rideProvider.notifier).addRide(ride);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createRide)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Поле "Откуда" с кнопкой выбора на карте.
            TextFormField(
              controller: _fromController,
              decoration: InputDecoration(
                labelText: l10n.fromCity,
                prefixIcon: const Icon(Icons.location_on_outlined),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.map_outlined), 
                  onPressed: () => _pickLocation(true),
                ),
              ),
              validator: (v) => v!.isEmpty ? l10n.error : null,
            ),
            const SizedBox(height: 12),
            // Поле "Куда" с кнопкой выбора на карте.
            TextFormField(
              controller: _toController,
              decoration: InputDecoration(
                labelText: l10n.toCity,
                prefixIcon: const Icon(Icons.flag_outlined),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.map_outlined), 
                  onPressed: () => _pickLocation(false),
                ),
              ),
              validator: (v) => v!.isEmpty ? l10n.error : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _driverName,
              decoration: InputDecoration(
                labelText: l10n.driver,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              onSaved: (v) => _driverName = v ?? 'Тимофей',
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: InputDecoration(
                labelText: l10n.price,
                prefixIcon: const Icon(Icons.money),
                suffixText: 'BYN',
              ),
              keyboardType: TextInputType.number,
              onSaved: (v) => _price = double.tryParse(v!) ?? 0,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: InputDecoration(
                labelText: l10n.seats,
                prefixIcon: const Icon(Icons.airline_seat_recline_normal),
              ),
              keyboardType: TextInputType.number,
              onSaved: (v) => _seats = int.tryParse(v!) ?? 1,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: Text(l10n.createRide.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

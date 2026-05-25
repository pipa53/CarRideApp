import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lab9_project4_belskiy/providers/ride_provider.dart';
import 'package:lab9_project4_belskiy/services/storage_service.dart';
import 'package:lab9_project4_belskiy/models/ride.dart';
import 'package:lab9_project4_belskiy/models/user.dart';
import 'package:lab9_project4_belskiy/services/auth_service.dart';

/// @file unit_test.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Модульные тесты для проверки бизнес-логики провайдеров и моделей данных.

@GenerateMocks([StorageService, AuthService])
import 'unit_test.mocks.dart';

void main() {
  /// [ALL] Инициализация базового функционала Flutter для тестов.
  TestWidgetsFlutterBinding.ensureInitialized();
  
  late MockStorageService mockStorage;
  late RideNotifier rideNotifier;

  /// @brief Выполняется перед каждым тестом для обеспечения чистоты окружения.
  setUp(() {
    // Имитация пустых настроек SharedPreferences
    SharedPreferences.setMockInitialValues({});
    mockStorage = MockStorageService();
    
    // БАЗОВАЯ ЗАГЛУШКА: По умолчанию возвращаем пустой список, 
    // так как loadRides() вызывается почти во всех методах Notifier.
    when(mockStorage.getAllRides()).thenReturn([]);

    // Инициализация тестируемого контроллера с моком хранилища
    rideNotifier = RideNotifier(mockStorage);
  });

  group('Бизнес-логика поездок (RideNotifier):', () {
    test('1. Проверка начального состояния (должно быть пустым)', () {
      expect(rideNotifier.state.rides, isEmpty);
      expect(rideNotifier.state.isLoading, isFalse);
    });

    test('2. Загрузка списка поездок из StorageService', () async {
      final testRides = [
        Ride(id: '1', fromCity: 'Минск', toCity: 'Гродно', dateTime: DateTime.now(), availableSeats: 4, price: 10.0, driverName: 'Тест')
      ];
      // Обучаем мок возвращать наш список
      when(mockStorage.getAllRides()).thenReturn(testRides);

      await rideNotifier.loadRides();

      expect(rideNotifier.state.rides.length, 1);
      expect(rideNotifier.state.rides[0].toCity, 'Гродно');
    });

    test('3. Логика бронирования места (увеличение счетчика)', () async {
      await rideNotifier.bookRide('1', 'Успешно');
      // Состояние должно обновиться: 1 бронирование в статистике
      expect(rideNotifier.state.totalBookingsCount, 1);
      expect(rideNotifier.state.bookedRideIds, contains('1'));
    });

    test('4. Логика отмены бронирования (уменьшение счетчика)', () async {
      // Сначала бронируем
      await rideNotifier.bookRide('1', 'Бронь');
      expect(rideNotifier.state.totalBookingsCount, 1);
      
      // Затем отменяем
      await rideNotifier.cancelBooking('1', 'Отмена');
      expect(rideNotifier.state.totalBookingsCount, 0);
      expect(rideNotifier.state.bookedRideIds, isNot(contains('1')));
    });

    test('5. Взаимодействие с Hive при добавлении поездки', () async {
      final newRide = Ride(id: '10', fromCity: 'А', toCity: 'Б', dateTime: DateTime.now(), availableSeats: 2, price: 5.0, driverName: 'Драйвер');
      await rideNotifier.addRide(newRide);
      // Проверяем, что метод сервиса был вызван ровно 1 раз
      verify(mockStorage.addRide(newRide)).called(1);
    });
  });

  group('Тестирование моделей (Data Models):', () {
    test('6. Валидация модели пользователя (User)', () {
      final user = User(email: 'dev@flutter.com', token: 'secret_token');
      expect(user.email, 'dev@flutter.com');
      expect(user.token, 'secret_token');
    });

    test('7. Валидация модели поездки (Ride)', () {
      final date = DateTime(2025, 12, 31);
      final ride = Ride(id: 'id', fromCity: 'CityA', toCity: 'CityB', dateTime: date, availableSeats: 1, price: 99.9, driverName: 'Admin');
      expect(ride.price, 99.9);
      expect(ride.dateTime.year, 2025);
    });
  });
}

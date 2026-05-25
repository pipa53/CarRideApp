// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Поиск попутчиков';

  @override
  String get searchRides => 'Поиск поездок';

  @override
  String get createRide => 'Создать поездку';

  @override
  String get fromCity => 'Откуда';

  @override
  String get toCity => 'Куда';

  @override
  String get date => 'Дата';

  @override
  String get seats => 'Мест';

  @override
  String get price => 'Цена';

  @override
  String get driver => 'Водитель';

  @override
  String get book => 'Забронировать';

  @override
  String get details => 'Детали';

  @override
  String get noRides => 'Поездок не найдено';

  @override
  String get error => 'Произошла ошибка';

  @override
  String get weatherIn => 'Погода в';

  @override
  String get bookingSuccess => 'Бронирование успешно!';

  @override
  String get noSeats => 'Нет свободных мест';

  @override
  String get deleteRide => 'Удалить поездку';

  @override
  String get deleteConfirm => 'Вы уверены, что хотите удалить эту поездку?';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get from => 'Из';

  @override
  String get selectOnMap => 'Выбрать на карте';

  @override
  String get locationSelected => 'Место выбрано';

  @override
  String get loadingCoords => 'Определение координат города...';

  @override
  String get login => 'Вход';

  @override
  String get register => 'Регистрация';

  @override
  String get email => 'Эл. почта';

  @override
  String get password => 'Пароль';

  @override
  String get logout => 'Выйти';

  @override
  String get settings => 'Настройки';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Темная';

  @override
  String get themeSystem => 'Системная';

  @override
  String get clearCache => 'Очистить кеш';

  @override
  String get version => 'Версия: 1.0.0';

  @override
  String get rides => 'Поездки';

  @override
  String get myRides => 'Мои поездки';

  @override
  String get map => 'Карта';

  @override
  String totalBookings(Object count) {
    return 'Всего бронирований: $count';
  }

  @override
  String welcome(Object name) {
    return 'Добро пожаловать, $name!';
  }

  @override
  String get userNotFound => 'Пользователь не найден';

  @override
  String get wrongPassword => 'Неверный пароль';

  @override
  String get fillFields => 'Заполните все поля';

  @override
  String get passwordShort => 'Пароль слишком короткий';

  @override
  String get language => 'Язык';

  @override
  String get refresh => 'Обновить';
}

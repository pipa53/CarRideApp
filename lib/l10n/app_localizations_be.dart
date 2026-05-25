// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Belarusian (`be`).
class AppLocalizationsBe extends AppLocalizations {
  AppLocalizationsBe([String locale = 'be']) : super(locale);

  @override
  String get appTitle => 'Пошук папутчыкаў';

  @override
  String get searchRides => 'Пошук паездак';

  @override
  String get createRide => 'Стварыць паездку';

  @override
  String get fromCity => 'Адкуль';

  @override
  String get toCity => 'Куды';

  @override
  String get date => 'Дата';

  @override
  String get seats => 'Месцаў';

  @override
  String get price => 'Цана';

  @override
  String get driver => 'Вадзіцель';

  @override
  String get book => 'Забраніраваць';

  @override
  String get details => 'Дэталі';

  @override
  String get noRides => 'Паездак не знойдзена';

  @override
  String get error => 'Адбылася памылка';

  @override
  String get weatherIn => 'Надвор\'е ў';

  @override
  String get bookingSuccess => 'Браніраванне паспяхова!';

  @override
  String get noSeats => 'Няма свабодных месцаў';

  @override
  String get deleteRide => 'Выдаліць паездку';

  @override
  String get deleteConfirm => 'Вы ўпэўнены, што хочаце выдаліць гэтую паездку?';

  @override
  String get cancel => 'Адмена';

  @override
  String get delete => 'Выдаліць';

  @override
  String get from => 'З';

  @override
  String get selectOnMap => 'Выбраць на карце';

  @override
  String get locationSelected => 'Месца выбрана';

  @override
  String get loadingCoords => 'Вызначэнне каардынат горада...';

  @override
  String get login => 'Уваход';

  @override
  String get register => 'Рэгістрацыя';

  @override
  String get email => 'Эл. пошта';

  @override
  String get password => 'Пароль';

  @override
  String get logout => 'Выйсці';

  @override
  String get settings => 'Налады';

  @override
  String get theme => 'Тэма';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Цёмная';

  @override
  String get themeSystem => 'Сістэмная';

  @override
  String get clearCache => 'Ачысціць кэш';

  @override
  String get version => 'Версія: 1.0.0';

  @override
  String get rides => 'Паездкі';

  @override
  String get myRides => 'Мае паездкі';

  @override
  String get map => 'Карта';

  @override
  String totalBookings(Object count) {
    return 'Усяго браніраванняў: $count';
  }

  @override
  String welcome(Object name) {
    return 'Сардэчна запрашаем, $name!';
  }

  @override
  String get userNotFound => 'Карыстальнік не знойдзены';

  @override
  String get wrongPassword => 'Няправільны пароль';

  @override
  String get fillFields => 'Запоўніце ўсе палі';

  @override
  String get passwordShort => 'Пароль занадта кароткі';

  @override
  String get language => 'Мова';

  @override
  String get refresh => 'Абнавіць';
}

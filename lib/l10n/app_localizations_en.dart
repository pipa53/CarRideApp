// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Carpooling';

  @override
  String get searchRides => 'Search Rides';

  @override
  String get createRide => 'Create Ride';

  @override
  String get fromCity => 'From';

  @override
  String get toCity => 'To';

  @override
  String get date => 'Date';

  @override
  String get seats => 'Seats';

  @override
  String get price => 'Price';

  @override
  String get driver => 'Driver';

  @override
  String get book => 'Book';

  @override
  String get details => 'Details';

  @override
  String get noRides => 'No rides found';

  @override
  String get error => 'Error occurred';

  @override
  String get weatherIn => 'Weather in';

  @override
  String get bookingSuccess => 'Booking successful!';

  @override
  String get noSeats => 'No seats available';

  @override
  String get deleteRide => 'Delete Ride';

  @override
  String get deleteConfirm => 'Are you sure you want to delete this ride?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get from => 'From';

  @override
  String get selectOnMap => 'Select on map';

  @override
  String get locationSelected => 'Location selected';

  @override
  String get loadingCoords => 'Determining city coordinates...';

  @override
  String get login => 'Login';

  @override
  String get register => 'Registration';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get logout => 'Logout';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get clearCache => 'Clear Cache';

  @override
  String get version => 'Version: 1.0.0';

  @override
  String get rides => 'Rides';

  @override
  String get myRides => 'My Rides';

  @override
  String get map => 'Map';

  @override
  String totalBookings(Object count) {
    return 'Total Bookings: $count';
  }

  @override
  String welcome(Object name) {
    return 'Welcome, $name!';
  }

  @override
  String get userNotFound => 'User not found';

  @override
  String get wrongPassword => 'Wrong password';

  @override
  String get fillFields => 'Please fill all fields';

  @override
  String get passwordShort => 'Password is too short';

  @override
  String get language => 'Language';

  @override
  String get refresh => 'Refresh';
}


import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _lastCityKey = 'last_searched_city';

  Future<void> saveLastCity(String city) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _lastCityKey,
      city,
    );
  }

  Future<String?> getLastCity() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getString(_lastCityKey);
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _fuelConsumptionKey = 'fuel_consumption';
  static const double defaultFuelConsumption = 17.1;

  static Future<double> getFuelConsumption() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_fuelConsumptionKey) ?? defaultFuelConsumption;
  }

  static Future<void> setFuelConsumption(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fuelConsumptionKey, value);
  }
}
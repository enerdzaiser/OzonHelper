import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:courier_helper/services/settings_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('returns default fuel consumption when not saved', () async {
    expect(
      await SettingsService.getFuelConsumption(),
      SettingsService.defaultFuelConsumption,
    );
  });

  test('persists fuel consumption', () async {
    await SettingsService.setFuelConsumption(12.5);

    expect(await SettingsService.getFuelConsumption(), 12.5);
  });
}

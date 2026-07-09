import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';

class SettingsProvider extends ChangeNotifier {
  bool _darkMode = false;
  bool get darkMode => _darkMode;

  Future<void> init() async {
    _darkMode = await DatabaseHelper.instance.getDarkMode();
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await DatabaseHelper.instance.saveDarkMode(value);
    notifyListeners();
  }
}

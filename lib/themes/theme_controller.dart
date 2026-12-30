import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'kdev_theme.dart';

class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  static const _prefKey = 'kdev_music_theme_id';

  KDevThemeId _currentId = KDevThemeId.perlaLunar;
  KDevThemeId get currentId => _currentId;
  KDevThemeTokens get tokens => KDevThemeTokens.fromId(_currentId);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null) {
      final match = KDevThemeId.values.where((e) => e.name == saved);
      if (match.isNotEmpty) {
        _currentId = match.first;
        notifyListeners();
      }
    }
  }

  Future<void> select(KDevThemeId id) async {
    if (_currentId == id) return;
    _currentId = id;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, id.name);
  }
}

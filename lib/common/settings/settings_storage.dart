import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Обёртка над [SharedPreferencesWithCache] для настроек оформления.
///
/// Ключи объявлены константами здесь и больше нигде не повторяются.
/// Экземпляр создаётся в `main()` до `runApp`, поэтому начальное состояние
/// Cubit'ов уже содержит сохранённые значения и первый кадр рисуется без мигания.
class SettingsStorage {
  SettingsStorage(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _themeModeKey = 'theme_mode';
  static const String _localeCodeKey = 'locale_code';

  static const Set<String> keys = {_themeModeKey, _localeCodeKey};

  static Future<SettingsStorage> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: keys),
    );
    return SettingsStorage(prefs);
  }

  ThemeMode get themeMode => switch (_prefs.getString(_themeModeKey)) {
    'dark' => ThemeMode.dark,
    _ => ThemeMode.light,
  };

  Locale get locale => switch (_prefs.getString(_localeCodeKey)) {
    'ru' => const Locale('ru'),
    _ => const Locale('en'),
  };

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeModeKey, mode.name);

  Future<void> setLocale(Locale locale) =>
      _prefs.setString(_localeCodeKey, locale.languageCode);
}

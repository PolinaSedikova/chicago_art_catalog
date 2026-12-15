import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/settings/settings_storage.dart';

/// Язык читается из настроек до первого кадра и сохраняется при переключении.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._settings) : super(_settings.locale);

  final SettingsStorage _settings;

  void toggleLocale() {
    final next = state.languageCode == 'ru'
        ? const Locale('en')
        : const Locale('ru');
    emit(next);
    _settings.setLocale(next);
  }
}

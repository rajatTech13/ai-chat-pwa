import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/app_settings.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  AppSettings read() {
    final defaults = AppSettings.defaults();

    return AppSettings(
      apiKey: _prefs.getString(StorageKeys.apiKey) ?? defaults.apiKey,
      model: _prefs.getString(StorageKeys.model) ?? defaults.model,
      systemPrompt:
          _prefs.getString(StorageKeys.systemPrompt) ?? defaults.systemPrompt,
      temperature:
          _prefs.getDouble(StorageKeys.temperature) ?? defaults.temperature,
      themeMode: AppThemeMode.values
              .asNameMap()[_prefs.getString(StorageKeys.themeMode)] ??
          defaults.themeMode,
    );
  }

  Future<void> write(AppSettings settings) async {
    await Future.wait([
      _prefs.setString(StorageKeys.apiKey, settings.apiKey),
      _prefs.setString(StorageKeys.model, settings.model),
      _prefs.setString(StorageKeys.systemPrompt, settings.systemPrompt),
      _prefs.setDouble(StorageKeys.temperature, settings.temperature),
      _prefs.setString(StorageKeys.themeMode, settings.themeMode.name),
    ]);
  }
}

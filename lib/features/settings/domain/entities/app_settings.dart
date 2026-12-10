import '../../../../core/constants/app_constants.dart';

enum AppThemeMode { system, light, dark }

class AppSettings {
  const AppSettings({
    required this.apiKey,
    required this.model,
    required this.systemPrompt,
    required this.temperature,
    required this.themeMode,
  });

  factory AppSettings.defaults() => const AppSettings(
        apiKey: '',
        model: AppConstants.defaultModel,
        systemPrompt: AppConstants.defaultSystemPrompt,
        temperature: AppConstants.defaultTemperature,
        themeMode: AppThemeMode.system,
      );

  final String apiKey;
  final String model;
  final String systemPrompt;
  final double temperature;
  final AppThemeMode themeMode;

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  AppSettings copyWith({
    String? apiKey,
    String? model,
    String? systemPrompt,
    double? temperature,
    AppThemeMode? themeMode,
  }) {
    return AppSettings(
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      temperature: temperature ?? this.temperature,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

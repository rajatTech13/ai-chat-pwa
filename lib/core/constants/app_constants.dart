abstract final class AppConstants {
  static const appName = 'AI Chat';

  // Gemini REST API
  static const geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';

  /// "-latest" aliases always point to the current Flash model, so the app
  /// keeps working when Google retires older model versions.
  static const defaultModel = 'gemini-flash-latest';
  static const modelPresets = <String>[
    'gemini-flash-latest',
    'gemini-3.6-flash',
    'gemini-3.5-flash-lite',
  ];

  static const defaultSystemPrompt =
      'You are a helpful, concise assistant. Use short paragraphs and plain language.';

  // Google recommends keeping the default temperature for Gemini 3 models.
  static const defaultTemperature = 1.0;

  /// How many recent messages are sent to the model as context.
  static const maxContextMessages = 20;

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 90);

  static const suggestions = <String>[
    'Explain Flutter state management in simple words',
    'Write a polite follow-up email to a client',
    'Give me a 7-day beginner workout plan',
    'What is clean architecture?',
  ];
}

abstract final class StorageKeys {
  static const apiKey = 'settings.api_key';
  static const model = 'settings.model';
  static const systemPrompt = 'settings.system_prompt';
  static const temperature = 'settings.temperature';
  static const themeMode = 'settings.theme_mode';
  static const chatHistory = 'chat.history';
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _apiKeyController;
  late final TextEditingController _modelController;
  late final TextEditingController _promptController;
  late double _temperature;
  late AppThemeMode _themeMode;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _apiKeyController = TextEditingController(text: settings.apiKey);
    _modelController = TextEditingController(text: settings.model);
    _promptController = TextEditingController(text: settings.systemPrompt);
    _temperature = settings.temperature;
    _themeMode = settings.themeMode;
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _modelController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = ref.read(settingsProvider).copyWith(
          apiKey: _apiKeyController.text.trim(),
          model: _modelController.text.trim(),
          systemPrompt: _promptController.text.trim(),
          temperature: _temperature,
          themeMode: _themeMode,
        );
    await ref.read(settingsProvider.notifier).save(updated);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved')),
    );
    if (context.canPop()) context.pop();
  }

  void _resetToDefaults() {
    final defaults = AppSettings.defaults();
    setState(() {
      // The API key is kept on purpose.
      _modelController.text = defaults.model;
      _promptController.text = defaults.systemPrompt;
      _temperature = defaults.temperature;
      _themeMode = defaults.themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Gemini API', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _apiKeyController,
                  obscureText: _obscureKey,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: 'API key',
                    helperText:
                        'Stored only in this browser. Get a key at aistudio.google.com/apikey',
                    helperMaxLines: 2,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureKey
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscureKey = !_obscureKey),
                    ),
                  ),
                  validator: (value) {
                    final key = value?.trim() ?? '';
                    if (key.isNotEmpty && key.length < 20) {
                      return 'This does not look like a valid API key';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _modelController,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Model',
                    helperText: 'You can type any model id from Google AI Studio',
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Model is required'
                      : null,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final preset in AppConstants.modelPresets)
                      ActionChip(
                        label: Text(preset),
                        onPressed: () =>
                            setState(() => _modelController.text = preset),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                Text('Behaviour', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _promptController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'System prompt',
                    helperText: 'Tells the AI how to behave',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Temperature: ${_temperature.toStringAsFixed(1)}',
                  style: textTheme.bodyMedium,
                ),
                Slider(
                  value: _temperature,
                  min: 0,
                  max: 2,
                  divisions: 20,
                  label: _temperature.toStringAsFixed(1),
                  onChanged: (value) => setState(
                    () => _temperature = double.parse(value.toStringAsFixed(1)),
                  ),
                ),
                Text(
                  'Lower = more focused, higher = more creative.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 28),
                Text('Appearance', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                SegmentedButton<AppThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: AppThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto_outlined),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  selected: {_themeMode},
                  onSelectionChanged: (selection) =>
                      setState(() => _themeMode = selection.first),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check),
                  label: const Text('Save'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _resetToDefaults,
                  child: const Text('Reset to defaults'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

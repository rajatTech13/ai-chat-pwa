import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/chat_message.dart';
import '../models/chat_message_model.dart';

class ChatLocalDataSource {
  ChatLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  List<ChatMessage> read() {
    final raw = _prefs.getString(StorageKeys.chatHistory);
    if (raw == null) return [];

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Corrupted data: start with an empty chat instead of crashing.
      return [];
    }
  }

  Future<void> write(List<ChatMessage> messages) async {
    final json = messages
        .where((m) => !m.isError)
        .map(ChatMessageModel.toJson)
        .toList();
    await _prefs.setString(StorageKeys.chatHistory, jsonEncode(json));
  }

  Future<void> clear() async {
    await _prefs.remove(StorageKeys.chatHistory);
  }
}

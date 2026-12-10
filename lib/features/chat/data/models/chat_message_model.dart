import '../../domain/entities/chat_message.dart';

abstract final class ChatMessageModel {
  static ChatMessage fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      text: json['text'] as String,
      role: MessageRole.values.byName(json['role'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isError: (json['isError'] as bool?) ?? false,
    );
  }

  static Map<String, dynamic> toJson(ChatMessage message) {
    return {
      'id': message.id,
      'text': message.text,
      'role': message.role.name,
      'createdAt': message.createdAt.toIso8601String(),
      'isError': message.isError,
    };
  }
}

enum MessageRole { user, model }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.role,
    required this.createdAt,
    this.isError = false,
  });

  factory ChatMessage.create({
    required String text,
    required MessageRole role,
    bool isError = false,
  }) {
    return ChatMessage(
      id: _nextId(),
      text: text,
      role: role,
      createdAt: DateTime.now(),
      isError: isError,
    );
  }

  final String id;
  final String text;
  final MessageRole role;
  final DateTime createdAt;

  /// Error messages are shown in the UI but never sent to the AI
  /// and never saved to storage.
  final bool isError;

  bool get isUser => role == MessageRole.user;

  static int _counter = 0;
  static String _nextId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_counter++}';
}

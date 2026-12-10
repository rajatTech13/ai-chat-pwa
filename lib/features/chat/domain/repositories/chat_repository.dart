import '../../../../core/result/result.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../entities/chat_message.dart';

abstract interface class ChatRepository {
  /// Sends [history] to the AI and returns the text of its reply.
  Future<Result<String>> generateReply({
    required List<ChatMessage> history,
    required AppSettings settings,
  });

  List<ChatMessage> loadHistory();

  Future<void> saveHistory(List<ChatMessage> messages);

  Future<void> clearHistory();
}

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Business rules for asking the AI a question:
///  - an API key must exist
///  - error bubbles are never sent as context
///  - only the most recent messages are sent
///  - the conversation sent to the AI must start with a user message
class SendMessage {
  const SendMessage(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatMessage>> call({
    required List<ChatMessage> history,
    required AppSettings settings,
  }) async {
    if (!settings.hasApiKey) {
      return const Err<ChatMessage>(
        AuthFailure('Add your Gemini API key in Settings first.'),
      );
    }

    final context = history.where((m) => !m.isError).toList();
    final limit = AppConstants.maxContextMessages;
    final recent = context.length > limit
        ? context.sublist(context.length - limit)
        : context;

    final firstUserIndex = recent.indexWhere((m) => m.isUser);
    if (firstUserIndex == -1) {
      return const Err<ChatMessage>(UnknownFailure('Nothing to send.'));
    }
    final conversation = recent.sublist(firstUserIndex);

    final result = await _repository.generateReply(
      history: conversation,
      settings: settings,
    );

    return result.when<Result<ChatMessage>>(
      onSuccess: (text) => Success<ChatMessage>(
        ChatMessage.create(text: text, role: MessageRole.model),
      ),
      onFailure: (failure) => Err<ChatMessage>(failure),
    );
  }
}

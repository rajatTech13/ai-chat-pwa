import 'package:ai_chat_pwa/core/constants/app_constants.dart';
import 'package:ai_chat_pwa/core/error/failure.dart';
import 'package:ai_chat_pwa/core/result/result.dart';
import 'package:ai_chat_pwa/features/chat/domain/entities/chat_message.dart';
import 'package:ai_chat_pwa/features/chat/domain/repositories/chat_repository.dart';
import 'package:ai_chat_pwa/features/chat/domain/usecases/send_message.dart';
import 'package:ai_chat_pwa/features/settings/domain/entities/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeChatRepository implements ChatRepository {
  Result<String> nextResult = const Success<String>('Hello from AI');
  List<ChatMessage>? lastHistory;

  @override
  Future<Result<String>> generateReply({
    required List<ChatMessage> history,
    required AppSettings settings,
  }) async {
    lastHistory = history;
    return nextResult;
  }

  @override
  List<ChatMessage> loadHistory() => [];

  @override
  Future<void> saveHistory(List<ChatMessage> messages) async {}

  @override
  Future<void> clearHistory() async {}
}

void main() {
  late FakeChatRepository repository;
  late SendMessage sendMessage;
  late AppSettings settings;

  setUp(() {
    repository = FakeChatRepository();
    sendMessage = SendMessage(repository);
    settings = AppSettings.defaults().copyWith(apiKey: 'test-api-key-123456789');
  });

  ChatMessage user(String text) =>
      ChatMessage.create(text: text, role: MessageRole.user);
  ChatMessage model(String text) =>
      ChatMessage.create(text: text, role: MessageRole.model);

  test('returns AuthFailure when the API key is missing', () async {
    final result = await sendMessage(
      history: [user('Hi')],
      settings: AppSettings.defaults(),
    );

    expect(result, isA<Err<ChatMessage>>());
    expect((result as Err<ChatMessage>).failure, isA<AuthFailure>());
    expect(repository.lastHistory, isNull);
  });

  test('returns a model message on success', () async {
    final result = await sendMessage(history: [user('Hi')], settings: settings);

    expect(result, isA<Success<ChatMessage>>());
    final message = (result as Success<ChatMessage>).value;
    expect(message.text, 'Hello from AI');
    expect(message.role, MessageRole.model);
  });

  test('passes repository failures through', () async {
    repository.nextResult = const Err<String>(RateLimitFailure());

    final result = await sendMessage(history: [user('Hi')], settings: settings);

    expect((result as Err<ChatMessage>).failure, isA<RateLimitFailure>());
  });

  test('does not send error messages as context', () async {
    final error = ChatMessage.create(
      text: 'boom',
      role: MessageRole.model,
      isError: true,
    );

    await sendMessage(history: [user('Hi'), error], settings: settings);

    expect(repository.lastHistory!.any((m) => m.isError), isFalse);
  });

  test('sends only the most recent messages, starting with a user turn',
      () async {
    final history = List.generate(
      30,
      (i) => i.isEven ? user('q$i') : model('a$i'),
    );

    await sendMessage(history: history, settings: settings);

    final sent = repository.lastHistory!;
    expect(sent.length, AppConstants.maxContextMessages);
    expect(sent.first.isUser, isTrue);
  });
}

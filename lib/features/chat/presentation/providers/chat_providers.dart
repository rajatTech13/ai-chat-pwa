import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/datasources/chat_local_datasource.dart';
import '../../data/datasources/gemini_remote_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/send_message.dart';

// ----------------------------- Dependencies --------------------------------

final geminiRemoteDataSourceProvider = Provider<GeminiRemoteDataSource>(
  (ref) => GeminiRemoteDataSource(ref.watch(dioProvider)),
);

final chatLocalDataSourceProvider = Provider<ChatLocalDataSource>(
  (ref) => ChatLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepositoryImpl(
    remote: ref.watch(geminiRemoteDataSourceProvider),
    local: ref.watch(chatLocalDataSourceProvider),
  ),
);

final sendMessageProvider = Provider<SendMessage>(
  (ref) => SendMessage(ref.watch(chatRepositoryProvider)),
);

// --------------------------------- State -----------------------------------

class ChatState {
  const ChatState({this.messages = const [], this.isLoading = false});

  final List<ChatMessage> messages;
  final bool isLoading;

  ChatState copyWith({List<ChatMessage>? messages, bool? isLoading}) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);

class ChatNotifier extends Notifier<ChatState> {
  /// Incremented on every "clear", so a reply that arrives after the chat
  /// was cleared is ignored.
  int _session = 0;

  @override
  ChatState build() {
    final history = ref.read(chatRepositoryProvider).loadHistory();
    return ChatState(messages: history);
  }

  Future<void> send(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || state.isLoading) return;

    final userMessage = ChatMessage.create(text: text, role: MessageRole.user);
    state = state.copyWith(messages: [...state.messages, userMessage]);
    await _requestReply();
  }

  /// Re-sends the conversation after the last request failed.
  Future<void> retry() async {
    if (state.isLoading || state.messages.isEmpty) return;
    if (!state.messages.last.isError) return;

    state = state.copyWith(
      messages: state.messages.sublist(0, state.messages.length - 1),
    );
    await _requestReply();
  }

  Future<void> clear() async {
    _session++;
    state = const ChatState();
    await ref.read(chatRepositoryProvider).clearHistory();
  }

  Future<void> _requestReply() async {
    final session = _session;
    state = state.copyWith(isLoading: true);
    await _persist();

    final result = await ref.read(sendMessageProvider)(
      history: state.messages,
      settings: ref.read(settingsProvider),
    );

    if (session != _session) return; // chat was cleared meanwhile

    final reply = result.when<ChatMessage>(
      onSuccess: (message) => message,
      onFailure: (failure) => ChatMessage.create(
        text: failure.message,
        role: MessageRole.model,
        isError: true,
      ),
    );

    state = state.copyWith(
      messages: [...state.messages, reply],
      isLoading: false,
    );
    await _persist();
  }

  Future<void> _persist() {
    return ref.read(chatRepositoryProvider).saveHistory(state.messages);
  }
}

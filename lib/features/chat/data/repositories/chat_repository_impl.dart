import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_datasource.dart';
import '../datasources/gemini_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({
    required GeminiRemoteDataSource remote,
    required ChatLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final GeminiRemoteDataSource _remote;
  final ChatLocalDataSource _local;

  @override
  Future<Result<String>> generateReply({
    required List<ChatMessage> history,
    required AppSettings settings,
  }) async {
    try {
      final prompt = settings.systemPrompt.trim();
      final text = await _remote.generate(
        apiKey: settings.apiKey.trim(),
        model: _normalizeModel(settings.model),
        contents: _toContents(history),
        temperature: settings.temperature,
        systemPrompt: prompt.isEmpty ? null : prompt,
      );
      return Success<String>(text);
    } on DioException catch (e) {
      return Err<String>(_mapDioException(e));
    } on ContentBlockedException {
      return const Err<String>(ContentBlockedFailure());
    } on EmptyResponseException {
      return const Err<String>(
        ServerFailure('The model returned an empty response. Try again.'),
      );
    } catch (_) {
      return const Err<String>(UnknownFailure());
    }
  }

  @override
  List<ChatMessage> loadHistory() => _local.read();

  @override
  Future<void> saveHistory(List<ChatMessage> messages) =>
      _local.write(messages);

  @override
  Future<void> clearHistory() => _local.clear();

  // ---------------------------------------------------------------------------

  /// Accepts "models/gemini-x" as well as "gemini-x".
  String _normalizeModel(String model) {
    final trimmed = model.trim();
    return trimmed.startsWith('models/') ? trimmed.substring(7) : trimmed;
  }

  /// Converts chat messages to the Gemini "contents" format.
  /// Consecutive messages from the same role are merged, because the API
  /// expects user/model turns to alternate.
  List<Map<String, dynamic>> _toContents(List<ChatMessage> history) {
    final contents = <Map<String, dynamic>>[];

    for (final message in history) {
      final role = message.isUser ? 'user' : 'model';
      if (contents.isNotEmpty && contents.last['role'] == role) {
        final parts = contents.last['parts'] as List<Map<String, dynamic>>;
        parts.add({'text': message.text});
      } else {
        contents.add({
          'role': role,
          'parts': <Map<String, dynamic>>[
            {'text': message.text},
          ],
        });
      }
    }
    return contents;
  }

  Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();

      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        final apiMessage = _extractApiMessage(e.response?.data);

        if (status == 401 || status == 403) {
          return AuthFailure(apiMessage ?? 'Invalid API key or no access.');
        }
        if (status == 400 &&
            (apiMessage?.toLowerCase().contains('api key') ?? false)) {
          return const AuthFailure('The API key is not valid.');
        }
        if (status == 404) {
          return const ServerFailure(
            'Model not found. Check the model name in Settings.',
          );
        }
        if (status == 429) return const RateLimitFailure();
        if (status >= 500) return const ServerFailure();
        return ServerFailure(apiMessage ?? 'Request failed ($status).');

      case DioExceptionType.cancel:
        return const UnknownFailure('Request was cancelled.');

      default:
        return const UnknownFailure();
    }
  }

  String? _extractApiMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final error = data['error'];
      if (error is Map<String, dynamic>) {
        final message = error['message'];
        if (message is String) return message;
      }
    }
    return null;
  }
}

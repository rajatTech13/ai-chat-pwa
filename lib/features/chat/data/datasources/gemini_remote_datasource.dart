import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';

/// Talks to the Gemini REST API. Throws on failure; the repository maps
/// exceptions to Failures.
class GeminiRemoteDataSource {
  GeminiRemoteDataSource(this._dio);

  final Dio _dio;

  Future<String> generate({
    required String apiKey,
    required String model,
    required List<Map<String, dynamic>> contents,
    required double temperature,
    String? systemPrompt,
  }) async {
    final body = <String, dynamic>{
      'contents': contents,
      'generationConfig': {'temperature': temperature},
      if (systemPrompt != null)
        'systemInstruction': {
          'parts': [
            {'text': systemPrompt},
          ],
        },
    };

    final response = await _dio.post<Map<String, dynamic>>(
      '/models/$model:generateContent',
      data: body,
      options: Options(headers: {'x-goog-api-key': apiKey}),
    );

    return _parseText(response.data);
  }

  String _parseText(Map<String, dynamic>? data) {
    if (data == null) throw const EmptyResponseException();

    final candidates = data['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      final feedback = data['promptFeedback'];
      if (feedback is Map<String, dynamic> &&
          feedback['blockReason'] is String) {
        throw ContentBlockedException(feedback['blockReason'] as String);
      }
      throw const EmptyResponseException();
    }

    final candidate = candidates.first;
    if (candidate is! Map<String, dynamic>) {
      throw const EmptyResponseException();
    }

    final content = candidate['content'];
    final parts = content is Map<String, dynamic> ? content['parts'] : null;

    final buffer = StringBuffer();
    if (parts is List) {
      for (final part in parts) {
        // Skip "thought" parts, keep only the final answer text.
        if (part is Map<String, dynamic> &&
            part['thought'] != true &&
            part['text'] is String) {
          buffer.write(part['text'] as String);
        }
      }
    }

    final text = buffer.toString().trim();
    if (text.isNotEmpty) return text;

    final finishReason = candidate['finishReason'];
    if (finishReason == 'SAFETY' || finishReason == 'PROHIBITED_CONTENT') {
      throw ContentBlockedException(finishReason as String);
    }
    throw const EmptyResponseException();
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'chat_config.dart';

/// Error legible para mostrar en el chat.
class GeminiException implements Exception {
  const GeminiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Habla con la API de Gemini por HTTP y entrega la respuesta en trozos
/// (streaming SSE). La API no recuerda nada: en cada petición se reenvía el
/// historial y el prompt de sistema.
class GeminiService {
  GeminiService({
    required this.systemPrompt,
    http.Client? client,
    String? apiKey,
    String? model,
  }) : _client = client ?? http.Client(),
       _apiKey = apiKey ?? kGeminiApiKey,
       _model = model ?? kGeminiModel;

  /// Se llama en cada mensaje para que el contexto (catálogo, reservas)
  /// esté siempre actualizado.
  final String Function() systemPrompt;
  final http.Client _client;
  final String _apiKey;
  final String _model;

  /// Memoria de la conversación (turnos user/model).
  final _history = <Map<String, dynamic>>[];

  /// Máximo de turnos que se reenvían; evita peticiones cada vez más largas.
  static const _maxTurns = 20;

  void reset() => _history.clear();

  http.Request _buildRequest() {
    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$_model:streamGenerateContent',
      {'alt': 'sse'},
    );
    final recent = _history.length > _maxTurns
        ? _history.sublist(_history.length - _maxTurns)
        : _history;
    return http.Request('POST', uri)
      ..headers['Content-Type'] = 'application/json'
      ..headers['x-goog-api-key'] = _apiKey
      ..body = jsonEncode({
        'systemInstruction': {
          'parts': [
            {'text': systemPrompt()},
          ],
        },
        'contents': recent,
        'generationConfig': {'temperature': 0.2},
      });
  }

  /// Saca el texto de una línea `data: {...}` del flujo SSE.
  static String textFromLine(String line) {
    final payload = line.substring(5).trim();
    if (payload.isEmpty || payload == '[DONE]') return '';
    final json = jsonDecode(payload);
    final parts =
        (json['candidates'] as List?)?.firstOrNull?['content']?['parts'];
    if (parts is! List) return '';
    return parts.map((p) => p['text'] ?? '').join();
  }

  static String _friendlyError(int status, String body) => switch (status) {
    400 when body.contains('API_KEY') || body.contains('API key') =>
      'La clave de Gemini no es válida. Revisa GEMINI_API_KEY.',
    400 => 'Gemini rechazó la petición (400).',
    401 || 403 => 'La clave de Gemini no tiene permiso para este modelo.',
    404 => 'El modelo "$kGeminiModel" no existe. Cambia GEMINI_MODEL.',
    429 => 'Se alcanzó el límite gratuito de Gemini. Espera un minuto.',
    500 || 503 => 'Gemini está saturado. Intenta en unos segundos.',
    _ => 'Gemini respondió con un error ($status).',
  };

  Stream<String> sendMessageStream(String message) async* {
    if (_apiKey.trim().isEmpty) {
      throw const GeminiException(
        'El asistente no está configurado: falta GEMINI_API_KEY.',
      );
    }
    _history.add({
      'role': 'user',
      'parts': [
        {'text': message},
      ],
    });
    final reply = StringBuffer();
    try {
      final http.StreamedResponse res;
      try {
        res = await _client
            .send(_buildRequest())
            .timeout(const Duration(seconds: 30));
      } on TimeoutException {
        throw const GeminiException('Gemini tardó demasiado en responder.');
      } on http.ClientException {
        throw const GeminiException(
          'Sin conexión a internet. Revisa tu red e intenta otra vez.',
        );
      }
      if (res.statusCode != 200) {
        final body = await res.stream.bytesToString();
        throw GeminiException(_friendlyError(res.statusCode, body));
      }
      final lines = res.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter());
      await for (final line in lines) {
        if (!line.startsWith('data:')) continue;
        final text = textFromLine(line);
        reply.write(text);
        if (text.isNotEmpty) yield text;
      }
      _history.add({
        'role': 'model',
        'parts': [
          {'text': reply.toString()},
        ],
      });
    } catch (_) {
      _history.removeLast(); // no se guarda un intercambio fallido
      rethrow;
    }
  }

  void dispose() => _client.close();
}

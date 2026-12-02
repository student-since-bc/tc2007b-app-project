import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatbotRespuesta {
  final String texto;
  final List<String> fuentes;

  const ChatbotRespuesta(this.texto, {this.fuentes = const []});
}

class ChatbotService {
  static final _db = Supabase.instance.client;

  static const _errorGenerico =
      'No pude responder en este momento. Intenta de nuevo en unos segundos.';
  static const _ocupado =
      'Estoy recibiendo muchas preguntas en este momento. Intenta de nuevo en un minuto, por favor.';

  static Future<ChatbotRespuesta> preguntar(
    String pregunta, {
    List<({bool esUsuario, String texto})> historial = const [],
  }) async {
    final turnos = historial.length > 6 ? historial.sublist(historial.length - 6) : historial;
    try {
      final res = await _db.functions.invoke(
        'ask',
        body: {
          'question': pregunta,
          'history': [
            for (final t in turnos)
              {'role': t.esUsuario ? 'user' : 'assistant', 'text': t.texto},
          ],
        },
      );
      final data = res.data;
      if (data is Map && data['answer'] is String) {
        final fuentes = [
          for (final s in (data['sources'] as List? ?? const []))
            if (s is Map && s['titulo'] is String) s['titulo'] as String,
        ];
        return ChatbotRespuesta(data['answer'] as String, fuentes: fuentes);
      }
      return const ChatbotRespuesta(_errorGenerico);
    } on FunctionException catch (e) {
      debugPrint(
        'ASK FunctionException -> status: ${e.status}, details: ${e.details}, reason: ${e.reasonPhrase}',
      );
      final d = e.details;
      if (d is Map && d['answer'] is String) return ChatbotRespuesta(d['answer'] as String);
      return ChatbotRespuesta(e.status == 429 ? _ocupado : _errorGenerico);
    } catch (e, st) {
      debugPrint('ASK unexpected error -> $e\n$st');
      return const ChatbotRespuesta(_errorGenerico);
    }
  }
}
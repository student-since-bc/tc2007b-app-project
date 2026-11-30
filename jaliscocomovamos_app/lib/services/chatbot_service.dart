import 'package:supabase_flutter/supabase_flutter.dart';

/// Respuesta del asistente: texto y, si las hay, las fuentes en que se apoya.
class ChatbotRespuesta {
  final String texto;
  final List<String> fuentes; // títulos legibles de los fragmentos citados

  const ChatbotRespuesta(this.texto, {this.fuentes = const []});
} // ChatbotRespuesta

/// Habla con la Edge Function `ask` (supabase/functions/ask). La llave de
/// Gemini vive en el servidor; la app solo manda la pregunta.
class ChatbotService {
  static final _db = Supabase.instance.client;

  static const _errorGenerico =
      'No pude responder en este momento. Intenta de nuevo en unos segundos.';
  static const _ocupado =
      'Estoy recibiendo muchas preguntas en este momento. Intenta de nuevo en un minuto, por favor.';

  /// [historial]: turnos previos (más antiguo primero), para preguntas de
  /// seguimiento como "¿y eso es bueno?". Solo se envían los últimos 6.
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
      } // if
      return const ChatbotRespuesta(_errorGenerico);
    } on FunctionException catch (e) {
      // La función también manda un mensaje amable en el cuerpo del error
      final d = e.details;
      if (d is Map && d['answer'] is String) return ChatbotRespuesta(d['answer'] as String);
      return ChatbotRespuesta(e.status == 429 ? _ocupado : _errorGenerico);
    } catch (_) {
      return const ChatbotRespuesta(_errorGenerico); // sin internet, etc.
    } // try / catch
  } // preguntar()
} // ChatbotService

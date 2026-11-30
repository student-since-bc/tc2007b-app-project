import 'package:flutter/material.dart';
import '../services/chatbot_service.dart';

/// Floating circular button that opens the chatbot panel.
/// Answers come from the `ask` Edge Function (RAG + Gemini).
class ChatbotButton extends StatelessWidget {
  const ChatbotButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'chatbot',
      shape: const CircleBorder(),
      tooltip: 'Asistente',
      onPressed: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => const ChatbotSheet(),
      ),
      child: const Icon(Icons.chat_bubble_outline),
    );
  } // build()
} // ChatbotButton

class _Mensaje {
  final String texto;
  final bool esUsuario;
  final List<String> fuentes;

  const _Mensaje(this.texto, {required this.esUsuario, this.fuentes = const []});
} // _Mensaje

/// Chat panel shown inside the bottom sheet.
class ChatbotSheet extends StatefulWidget {
  const ChatbotSheet({super.key});

  @override
  State<ChatbotSheet> createState() => _ChatbotSheetState();
} // ChatbotSheet

class _ChatbotSheetState extends State<ChatbotSheet> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  final List<_Mensaje> _mensajes = [
    const _Mensaje(
      '¡Hola! Soy el asistente de Jalisco Cómo Vamos. ¿En qué te puedo ayudar?',
      esUsuario: false,
    ),
  ];

  static const _sugerencias = [
    '¿Qué es Jalisco Cómo Vamos?',
    '¿Cómo puedo donar?',
    '¿Qué datos míos se guardan?',
    '¿Qué te puedo preguntar?',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  } // dispose()

  bool _cargando = false;

  void _bajar() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  } // _bajar()

  Future<void> _enviar(String texto) async {
    final t = texto.trim();
    if (t.isEmpty || _cargando) return;

    // Historial = lo anterior a esta pregunta, sin el saludo inicial
    final historial = [
      for (final m in _mensajes.skip(1)) (esUsuario: m.esUsuario, texto: m.texto),
    ];

    setState(() {
      _mensajes.add(_Mensaje(t, esUsuario: true));
      _cargando = true;
    });
    _controller.clear();
    _bajar();

    final r = await ChatbotService.preguntar(t, historial: historial);

    if (!mounted) return; // el usuario cerró el panel mientras esperaba
    setState(() {
      _mensajes.add(_Mensaje(r.texto, esUsuario: false, fuentes: r.fuentes));
      _cargando = false;
    });
    _bajar();
  } // _enviar()

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      // Keeps the input above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.smart_toy_outlined, color: scheme.primary),
                  const SizedBox(width: 8),
                  Text('Asistente', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                itemCount: _mensajes.length + (_cargando ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == _mensajes.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  } // if
                  final m = _mensajes[i];
                  return Align(
                    alignment: m.esUsuario ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      decoration: BoxDecoration(
                        color: m.esUsuario ? scheme.primary : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.texto,
                            style: TextStyle(
                              color: m.esUsuario ? scheme.onPrimary : scheme.onSurface,
                            ),
                          ),
                          if (m.fuentes.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Fuente: ${m.fuentes.join(' · ')}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _sugerencias.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(_sugerencias[i]),
                  onPressed: _cargando ? null : () => _enviar(_sugerencias[i]),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      maxLength: 500,
                      onSubmitted: _enviar,
                      decoration: const InputDecoration(
                        hintText: 'Escribe tu pregunta...',
                        border: OutlineInputBorder(),
                        isDense: true,
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Enviar',
                    icon: const Icon(Icons.send),
                    color: scheme.primary,
                    onPressed: _cargando ? null : () => _enviar(_controller.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  } // build()
} // _ChatbotSheetState

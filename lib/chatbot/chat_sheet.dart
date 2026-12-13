import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/vehiculo.dart';
import 'assistant_context.dart';
import 'chat_config.dart';
import 'chat_message.dart';
import 'gemini_service.dart';

/// Chat con Renta Bot dentro de un BottomSheet.
class ChatSheet extends StatefulWidget {
  const ChatSheet({
    super.key,
    required this.vehicles,
    required this.systemPrompt,
    required this.onOpenVehicle,
    this.service,
    this.configured,
  });

  final List<Vehiculo> vehicles;
  final String Function() systemPrompt;
  final void Function(Vehiculo vehicle) onOpenVehicle;

  /// Solo para pruebas.
  final GeminiService? service;
  final bool? configured;

  static const suggestions = [
    'Busco un auto automático para 5 personas',
    '¿Cuál es la opción más barata?',
    'Compara precios entre empresas',
    '¿Qué pagos tengo pendientes?',
  ];

  @override
  State<ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends State<ChatSheet> {
  late final GeminiService _gemini =
      widget.service ?? GeminiService(systemPrompt: widget.systemPrompt);
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <ChatMessage>[];
  bool _loading = false;

  bool get _configured => widget.configured ?? geminiConfigured;

  @override
  void initState() {
    super.initState();
    _messages.add(_greeting());
  }

  ChatMessage _greeting() => _configured
      ? ChatMessage(
          '¡Hola! Soy Renta Bot. Te ayudo a encontrar el vehículo ideal, comparar precios entre empresas y revisar tus reservas y pagos. ¿Qué necesitas?',
          isUser: false,
        )
      : ChatMessage(
          'El asistente todavía no está configurado. Ejecuta la app con --dart-define=GEMINI_API_KEY=tu_clave.',
          isUser: false,
          isError: true,
        );

  @override
  void dispose() {
    _gemini.dispose();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  void _clear() {
    if (_loading) return;
    _gemini.reset();
    setState(() {
      _messages
        ..clear()
        ..add(_greeting());
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || _loading || !_configured) return;
    _controller.clear();
    final reply = ChatMessage('', isUser: false);
    setState(() {
      _messages.addAll([ChatMessage(text, isUser: true), reply]);
      _loading = true;
    });
    _scrollDown();
    try {
      await for (final chunk in _gemini.sendMessageStream(text)) {
        if (!mounted) return;
        setState(() => reply.text += chunk); // efecto máquina de escribir
        _scrollDown();
      }
      if (reply.text.trim().isEmpty) {
        reply.text = 'No pude generar una respuesta. Intenta reformular.';
      }
    } catch (error) {
      reply
        ..text = '$error'
        ..isError = true;
    } finally {
      if (mounted) setState(() => _loading = false);
      _scrollDown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onlyGreeting = _messages.length == 1;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      Icons.smart_toy_outlined,
                      size: 18,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Renta Bot',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: tr(context, 'Nueva conversación'),
                    onPressed: _loading ? null : _clear,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (_, i) => _Bubble(
                  message: _messages[i],
                  vehicles: widget.vehicles,
                  onOpenVehicle: widget.onOpenVehicle,
                ),
              ),
            ),
            if (onlyGreeting && _configured)
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final s in ChatSheet.suggestions)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(tr(context, s)),
                          onPressed: () => _send(s),
                        ),
                      ),
                  ],
                ),
              ),
            _inputBar(context),
          ],
        ),
      ),
    );
  }

  Widget _inputBar(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: _configured,
              textInputAction: TextInputAction.send,
              minLines: 1,
              maxLines: 4,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: tr(context, 'Escribe un mensaje...'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton.filled(
            tooltip: tr(context, 'Enviar'),
            onPressed: _loading || !_configured ? null : () => _send(),
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.vehicles,
    required this.onOpenVehicle,
  });

  final ChatMessage message;
  final List<Vehiculo> vehicles;
  final void Function(Vehiculo vehicle) onOpenVehicle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = message.isUser;
    final parsed = user
        ? (text: message.text, vehicleIds: const <String>[])
        : extractVehicleRefs(message.text);
    final linked = [
      for (final id in parsed.vehicleIds)
        ...vehicles.where((v) => v.id == id).take(1),
    ];
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          crossAxisAlignment: user
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isError
                    ? scheme.errorContainer
                    : user
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: parsed.text.isEmpty
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : SelectableText(
                      parsed.text,
                      style: TextStyle(
                        color: message.isError
                            ? scheme.onErrorContainer
                            : user
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                        height: 1.35,
                      ),
                    ),
            ),
            if (linked.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final v in linked)
                    ActionChip(
                      avatar: Icon(
                        v.tipo == 'motorcycle'
                            ? Icons.two_wheeler_rounded
                            : Icons.directions_car_rounded,
                        size: 18,
                      ),
                      label: Text(
                        '${v.nombre} · ${v.currencySymbol} ${v.precioDiario.toStringAsFixed(0)}/día',
                      ),
                      onPressed: () => onOpenVehicle(v),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

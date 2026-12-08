// import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import "package:material_ui/material_ui.dart";
// import 'package:flutter/widgets.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  //
  final _input = TextEditingController();
  final _turns = <_Turn>[];
  bool _busy = false;
  InferenceChat? _chat;
  InferenceModel? _inference;
  Object? _loadError;

  @override
  void initState() {
    super.initState();

    debugPrint('[LIFECYCLE] initState called');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('[LIFECYCLE] First frame completed');
      _load();
    });
  }

  Future<void> _load() async {
    try {
      // initialize
      // await FlutterEdgeAi.initialize(
      //   inferenceEngines: const [LiteRtLmEngine()],
      // );
      // get the model/inference
      final inference = await FlutterEdgeAi.getActiveModel(
        preferredBackend: PreferredBackend.cpu,
      );

      if (!mounted) {
        await inference.close();
        return;
      }

      final chat = await inference.openChat(
        systemInstruction:
            'You are a helpful assistant. Always respond in English.',
      );

      if (!mounted) {
        await chat.close();
        return;
      }
      setState(() {
        _chat = chat;
        _inference = inference;
      });
      debugPrint('[DEBUG] 5. Runtime ready');
    } catch (error, stackTrace) {
      debugPrint('[ERROR] $error');
      debugPrint('[STACKTRACE] $stackTrace');

      if (mounted) setState(() => _loadError = error);
    }
  }

  void _retryLoad() {
    setState(() => _loadError = null);
    _load();
  }

  Future<void> _send() async {
    final chat = _chat;
    final text = _input.text.trim();
    if (chat == null || text.isEmpty || _busy) return;
    setState(() {
      _turns.add(_Turn(text, fromUser: true));
      _input.clear();
      _busy = true;
    });

    try {
      await chat.addQueryChunk(Message.text(text: text, isUser: true));
      final response = await chat.generateChatResponse();

      if (!mounted) return;
      setState(() {
        _turns.add(
          _Turn(switch (response) {
            TextResponse(:final token) => token,
            _ => '(unsupported response)',
          }, fromUser: false),
        );
      });
    } catch (error) {
      if (mounted) {
        setState(() => _turns.add(_Turn("⚠️ $error", fromUser: false)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _closeRuntime() async {
    final chat = _chat;
    final inference = _inference;
    try {
      await chat?.close();
    } finally {
      await inference?.close();
    }
  }

  @override
  void dispose() {
    _closeRuntime().catchError((Object _) {});
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _chat != null;
    final error = _loadError;
    return Scaffold(
      appBar: AppBar(title: Text("LLM Chat ")),
      body: Column(
        children: [
          if (error != null)
            _LoadFailed(error: error, onRetry: _retryLoad)
          else if (!ready)
            const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _turns.length,
              itemBuilder: (context, i) => _Bubble(turn: _turns[i]),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      enabled: ready && !_busy,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: ready
                            ? 'Ask something'
                            : error != null
                            ? 'No model loaded'
                            : 'Loading the model…',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: ready && !_busy ? _send : null,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Turn {
  const _Turn(this.text, {required this.fromUser});
  final String text;
  final bool fromUser;
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text('The model did not load.\n$error', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.turn});

  final _Turn turn;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: turn.fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: turn.fromUser
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: SelectableText(turn.text),
      ),
    );
  }
}

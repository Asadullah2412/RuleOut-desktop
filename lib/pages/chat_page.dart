// import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'dart:convert';

import "package:material_ui/material_ui.dart";
// import 'package:flutter/widgets.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:ruleout_app/tools.dart';

enum _TurnKind { user, model, toolCall, toolResult }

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

  /// A one-line problem that is not worth losing the chat over.
  String? _notice;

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
        maxTokens: 4096,
      );

      if (!mounted) {
        await inference.close();
        return;
      }

      final chat = await inference.openChat(
        tools: const [retrieveDoc],
        enableThinking: true,
        maxOutputTokens: 512,

        toolChoice: ToolChoice.auto,
        supportsFunctionCalls: true,
        systemInstruction:
            'You are RuleOut, an AI Pediatric Clinical Intelligence Assistant '
            'for licensed healthcare professionals. '
            'Use retrieveDoc when clinical evidence is needed. '
            'After receiving tool results, carefully examine the retrieved evidence '
            'and generate a final, structured clinical response. '
            'Do not simply repeat tool outputs or return raw JSON. '
            'If the retrieved evidence is insufficient, explicitly state the limitation. '
            'Never invent clinical evidence or references.',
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
      _turns.add(_Turn(text, kind: _TurnKind.user));
      _input.clear();
      _notice = null;
      _busy = true;
    });

    try {
      await chat.addQueryChunk(Message.text(text: text, isUser: true));
      // ROUND ONE. The model either answers, or asks for the function.
      final calls = await _generate(chat);
      if (calls.isEmpty) return;

      for (final call in calls) {
        final result = await _run(call);
        if (mounted) {
          setState(() {
            _turns
              ..add(_Turn(_describeCall(call), kind: _TurnKind.toolCall))
              ..add(_Turn(jsonEncode(result), kind: _TurnKind.toolResult));
          });
        }
        await chat.addQueryChunk(
          Message.toolResponse(toolName: call.name, response: result),
        );
      }
      // ROUND TWO. Same session, same history — now with the result in it.
      final again = await _generate(chat);
      if (again.isEmpty) return;

      for (final call in calls) {
        final result = await _run(call);

        if (mounted) {
          setState(() {
            _turns.add(_Turn(_describeCall(call), kind: _TurnKind.toolCall));
          });
        }
        // feed back the result to model
        await chat.addQueryChunk(
          Message.toolResponse(toolName: call.name, response: result),
        );
      }
      await _generate(chat);
      // ⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️
      // for (final call in again) {
      //   if (mounted) {
      //     setState(() {
      //       _turns.add(_Turn(_describeCall(call), kind: _TurnKind.toolCall));
      //     });
      //   }
      //   await chat.addQueryChunk(
      //     Message.toolResponse(
      //       toolName: call.name,
      //       response: const {
      //         'status': 'not run — this app runs one round of tool calls',
      //       },
      //     ),
      //   );
      // }

      //
      if (mounted) {
        setState(() {
          _notice =
              'The model asked for another call. This hand-written loop runs '
              'one round and stops. Step 3 hands the loop to the SDK, which '
              'keeps going up to a limit you set.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          final at = _turns.length - 1;
          if (at >= 0 && _turns[at].kind == _TurnKind.model) {
            _turns[at] = _Turn('⚠️ $error', kind: _TurnKind.model);
          } else {
            _turns.add(_Turn('⚠️ $error', kind: _TurnKind.model));
          }
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<List<FunctionCallResponse>> _generate(InferenceChat chat) async {
    final pending = <FunctionCallResponse>[];
    final buffer = StringBuffer();

    if (mounted) {
      setState(() {
        _turns.add(const _Turn("", kind: _TurnKind.model));
      });
      final at = _turns.length - 1;
      debugPrint('[AGENT] Starting generation');
      await for (final chunk in chat.generateChatResponseAsync()) {
        switch (chunk) {
          case TextResponse(:final token):
            debugPrint('[AGENT TEXT] $token');
            buffer.write(token);
            if (mounted) {
              setState(() {
                _turns[at] = _Turn(buffer.toString(), kind: _TurnKind.model);
              });
            }
          case FunctionCallResponse():
            pending.add(chunk);
          case ParallelFunctionCallResponse(:final calls):
            debugPrint('[AGENT TOOLS] ${calls.length}');
            pending.addAll(calls);
          case ThinkingResponse():
            debugPrint('[AGENT THINKING]');
            break;
        }
      }
      if (buffer.isEmpty && mounted) {
        setState(() {
          _turns.removeAt(at);
        });
      }
    }
    return pending;
  }

  // ⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️
  Future<Map<String, dynamic>> _run(FunctionCallResponse call) async =>
      switch (call.name) {
        'retrieveDoc' => await _handleFetchDocuments(call.args),
        _ => {'error': 'This app has no tool named "${call.name}".'},
      };

  // Helper to extract the query from call.args and map the Record to a Map
  Future<Map<String, dynamic>> _handleFetchDocuments(
    Map<String, dynamic> args,
  ) async {
    // Replace 'query' with whatever argument key your tool schema defines
    final query = args['query']?.toString() ?? '';
    final result = await fetchDocuments(query);

    if (result.error != null) {
      return {'error': result.error};
    }
    return {'message': result.message};
  }

  String _describeCall(FunctionCallResponse call) {
    final args = call.args.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(', ');
    return '${call.name}($args)';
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
  const _Turn(this.text, {required this.kind});
  final String text;
  // final bool fromUser;
  final _TurnKind kind;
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (label, colour) = switch (turn.kind) {
      _TurnKind.user => (null, scheme.primaryContainer),
      _TurnKind.model => (null, scheme.surfaceContainerHighest),
      _TurnKind.toolCall => ('the model asked for', scheme.tertiaryContainer),
      _TurnKind.toolResult => (
        'your function answered',
        scheme.secondaryContainer,
      ),
    };
    final mono =
        turn.kind == _TurnKind.toolCall || turn.kind == _TurnKind.toolResult;

    return Align(
      alignment: turn.kind == _TurnKind.user
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: colour,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              Text(label, style: theme.textTheme.labelSmall),
              const SizedBox(height: 4),
            ],
            SelectableText(
              turn.text,
              style: mono
                  ? theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

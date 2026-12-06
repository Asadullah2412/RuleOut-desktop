import 'package:flutter/widgets.dart';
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
  void initstate() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final inference = await FlutterEdgeAi.getActiveModel();

      if (!mounted) {
        await inference.close();
        return;
      }
      setState(() => _inference = inference);

      final chat = await inference.openChat(
        systemInstruction:
            'You are a helpful assistant. Always respond in English.',
      );

      if (!mounted) {
        await chat.close();
        return;
      }
      setState(() => _chat = chat);
    } catch (error) {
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
    return const Placeholder();
  }
}

class _Turn {
  const _Turn(this.text, {required this.fromUser});
  final String text;
  final bool fromUser;
}

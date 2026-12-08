// import 'package:flutter/widgets.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'package:material_ui/material_ui.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  bool _isLoading = false;
  String _output = "Tap the button to download Qwen and run the inference";
  TextEditingController userInput = TextEditingController();

  Future<void> chat(String userText) async {
    setState(() {
      _isLoading = true;
      _output = 'Thinking 🤔';
    });

    try {
      // await FlutterEdgeAi.initialize(
      //   inferenceEngines: const [LiteRtLmEngine()],
      // );

      final model = await FlutterEdgeAi.getActiveModel(
        preferredBackend: PreferredBackend.cpu,
      );
      final chat = await model.openChat(
        systemInstruction:
            'You are a helpful assistant. Always respond in English.',
      );
      try {
        await chat.addQueryChunk(Message.text(text: userText, isUser: true));
        final response = await chat.generateChatResponse();

        setState(() => _output += response.toString());
      } finally {
        // await chat.close();
      }
    } catch (e) {
      setState(() => _output = 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Qwen3 LiteRT-LM')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: userInput,
              decoration: InputDecoration(
                hintText: 'Ask Qwen...',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    print(userInput.text);
                    chat(userInput.text.trim());
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: SingleChildScrollView(child: SelectableText(_output)),
            ),
          ],
        ),
      ),
    );
  }
}

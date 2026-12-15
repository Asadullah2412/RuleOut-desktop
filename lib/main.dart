import 'package:material_ui/material_ui.dart';
import 'package:ruleout_app/pages/chat_page.dart';
// import 'package:ruleout_app/home_page.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'package:ruleout_app/pages/home_page.dart';

const String modelUrl = 'https://huggingface.co';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FlutterEdgeAi.initialize(inferenceEngines: const [LiteRtLmEngine()]);

  // await FlutterEdgeAi.installModel(
  //   modelType: ModelType.gemma4, // check this
  //   fileType: ModelFileType.litertlm,
  // ).fromNetwork(modelUrl).install();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RuleOut',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      // home: Homepage(), // before
      home: ChatPage(), // after
    );
  }
}

// import 'package:flutter/widgets.dart';
// import 'package:flutter_edge_ai/flutter_edge_ai.dart';
// import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // Opt into the LiteRT-LM engine (handles ModelFileType.litertlm).
//   await FlutterEdgeAi.initialize(inferenceEngines: [LiteRtLmEngine()]);

//   // Install a .litertlm model (downloads + sets it active).
//   // Install Qwen3 0.6B from the official model catalog.
//   await FlutterEdgeAi.installModelFromCatalog(
//     LiteRtLmModels.qwen3_0_6b.dynamicInt4,
//   ).withProgress((progress) {
//     print('Download progress: $progress%');
//   }).install();

//   // Create a model + session and generate.
//   final model = await FlutterEdgeAi.getActiveModel(maxTokens: 1024);
//   final session = await model.openSession();
//   await session.addQueryChunk(
//     const Message(text: 'Hello! what is 2 + 2', isUser: true),
//   );
//   final reply = await session.getResponse();
//   print(reply);

//   await session.close();
//   await model.close();
// }

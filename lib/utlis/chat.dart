import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

const String modelUrl = 'https://huggingface.co';

Future<void> chat() async {
  // initialization
  await FlutterEdgeAi.initialize(inferenceEngines: const [LiteRtLmEngine()]);

  // installing model [downloads for first time and cached or later use]
  await FlutterEdgeAi.installModel(
    modelType: ModelType.gemma4, // check this
    fileType: ModelFileType.litertlm,
  ).fromNetwork(modelUrl).install();

  // creating the model with full capabilities
  final model = await FlutterEdgeAi.getActiveModel(
    preferredBackend: PreferredBackend.cpu,
  );

  // final chat = await model.openChat(
  //   temperature: 0.7,
  //   randomSeed: 1,
  //   topK: 40,
  //   supportAudio: false,
  //   supportImage: false,
  // );

  final session = await model.openSession();
  await session.addQueryChunk(Message(text: "HI what is 2 + 2", isUser: true));
  await for (final chunk in session.getResponseAsync()) {
    print(chunk);
  }
  await session.close();
}

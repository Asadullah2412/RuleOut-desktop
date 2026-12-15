import 'dart:convert';

import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:http/http.dart' as http;

const retrieveDoc = Tool(
  name: 'retrieveDoc',
  description:
      "Searches for the keywords and returns the top 3 (default 3) matching documents with metadata.",
  parameters: {
    "type": 'object',
    'properties': {
      'KeyWords': {"type": "string", "description": "Query or the keywords"},
    },
    "required": ['KeyWords'],
  },
);

Future<({String message, String? error})> fetchDocuments(String query) async {
  String? _errorMessage;
  String message = '';
  try {
    final url = Uri.parse("http://127.0.0.1:8000/retrieve_docs");
    // final response = await http.post(url, body: query);
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'query':
            query, // Make sure 'query' matches the field name in your FastAPI Pydantic model
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> decodedJson = json.decode(response.body);
      message = decodedJson.toString();
      // print("From the server ⚠️⚠️⚠️⚠️");
      // print(decodedJson);
    } else {
      _errorMessage = "API failed due to ${response.statusCode}";
    }
  } catch (e) {
    _errorMessage = 'Could not sync with Python workspace framework: $e';
  }
  return (message: message, error: _errorMessage);
  // return message;
}

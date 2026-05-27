import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_item.dart';

class AiService {
  final String _apiKey;

  AiService(this._apiKey);

  Future<String?> generateTaskSummary(TaskItem task) async {
    if (task.description == null || task.description!.isEmpty) {
      return "Escreva uma descrição para que a IA possa analisar.";
    }

    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'llama-3.1-8b-instant', // Modelo Llama 3.1 rápido e eficiente
          'messages': [
            {
              'role': 'system',
              'content': 'Você é um assistente de produtividade. Resuma tarefas de forma concisa em 3 tópicos.'
            },
            {
              'role': 'user',
              'content': 'Resuma esta tarefa: Título: ${task.title}. Descrição: ${task.description}'
            }
          ],
          'temperature': 0.7,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'];
      } else {
        print("Erro Groq: ${response.body}");
        return "[Llama Erro] Status: ${response.statusCode}";
      }
    } catch (e) {
      print("Erro Técnico Llama: $e");
      return "[Llama Erro] Falha na conexão: $e";
    }
  }
}

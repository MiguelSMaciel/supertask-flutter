import 'dart:io';
import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../services/ai_service.dart';

class TaskDetailsScreen extends StatefulWidget {
  final TaskItem task;

  const TaskDetailsScreen({super.key, required this.task});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late TaskItem _currentTask;
  bool _isGeneratingAi = false;
  
  // TODO: Consider moving API key to a secure config or environment variable
  final String _apiKey = "TOKEN";

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
  }

  Future<void> _generateAiSummary() async {
    setState(() => _isGeneratingAi = true);
    
    try {
      final aiService = AiService(_apiKey);
      final summary = await aiService.generateTaskSummary(_currentTask);
      
      if (summary != null) {
        setState(() {
          _currentTask = _currentTask.copyWith(aiSummary: summary);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao gerar resumo: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingAi = false);
      }
    }
  }

  void _toggleComplete() {
    setState(() {
      _currentTask = _currentTask.copyWith(isCompleted: !_currentTask.isCompleted);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Tarefa'),
        actions: [
          IconButton(
            icon: Icon(_currentTask.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked),
            color: _currentTask.isCompleted ? Colors.green : null,
            onPressed: _toggleComplete,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () => Navigator.pop(context, _currentTask),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_currentTask.imageUrl != null)
              Image.file(
                File(_currentTask.imageUrl!),
                height: 250,
                fit: BoxFit.cover,
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentTask.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration: _currentTask.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                  ),
                  const SizedBox(height: 8),
                  if (_currentTask.subject != null && _currentTask.subject!.isNotEmpty)
                    Chip(
                      label: Text(_currentTask.subject!),
                      backgroundColor: Colors.blue.withOpacity(0.1),
                    ),
                  const Divider(height: 32),
                  _buildDetailRow(Icons.priority_high, 'Prioridade', _currentTask.priority.name.toUpperCase()),
                  if (_currentTask.dateTime != null)
                    _buildDetailRow(Icons.calendar_today, 'Data', _currentTask.dateTime.toString().substring(0, 16)),
                  const SizedBox(height: 20),
                  Text(
                    'Descrição',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentTask.description ?? 'Sem descrição.',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 30),
                  
                  _buildAiSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.purple, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Assistente de IA',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple),
                  ),
                ],
              ),
              if (_isGeneratingAi)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.purple),
                )
              else
                TextButton.icon(
                  onPressed: _generateAiSummary,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Gerar Resumo'),
                  style: TextButton.styleFrom(foregroundColor: Colors.purple),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _currentTask.aiSummary ?? 'Clique em gerar para que a IA analise esta tarefa.',
            style: TextStyle(
              color: _currentTask.aiSummary == null ? Colors.grey[600] : Colors.black87,
              fontStyle: _currentTask.aiSummary == null ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}

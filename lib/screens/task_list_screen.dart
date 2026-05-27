import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_item.dart';
import 'add_task_screen.dart';
import 'task_details_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<TaskItem> _tasks = [];
  List<TaskItem> _filteredTasks = [];
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksJson = prefs.getString('tasks');
    
    if (tasksJson != null) {
      final List<dynamic> decodedList = json.decode(tasksJson);
      setState(() {
        _tasks = decodedList.map((item) => TaskItem.fromJson(item)).toList();
        _filteredTasks = _tasks;
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = json.encode(_tasks.map((task) => task.toJson()).toList());
    await prefs.setString('tasks', encodedList);
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _filteredTasks = _tasks;
      }
    });
  }

  void _filterTasks(String query) {
    setState(() {
      _filteredTasks = _tasks
          .where((task) => task.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _deleteTask(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar Tarefa?'),
        content: const Text('Tem certeza que deseja excluir esta tarefa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _tasks.removeWhere((t) => t.id == id);
                _filterTasks(_searchController.text);
              });
              _saveTasks();
              Navigator.pop(context);
            },
            child: const Text('Apagar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _addNewTask() async {
    final TaskItem? result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );

    if (result != null) {
      setState(() {
        _tasks.add(result);
        _filterTasks(_searchController.text);
      });
      _saveTasks();
    }
  }

  Future<void> _viewTaskDetails(TaskItem task) async {
    final TaskItem? updatedTask = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => TaskDetailsScreen(task: task)),
    );

    if (updatedTask != null) {
      setState(() {
        final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
        if (index != -1) {
          _tasks[index] = updatedTask;
          _filterTasks(_searchController.text);
        }
      });
      _saveTasks();
    }
  }

  void _toggleTaskStatus(TaskItem task) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        final current = _tasks[index];
        _tasks[index] = TaskItem(
          id: current.id,
          title: current.title,
          subject: current.subject,
          description: current.description,
          dateTime: current.dateTime,
          priority: current.priority,
          imageUrl: current.imageUrl,
          recurrence: current.recurrence,
          aiSummary: current.aiSummary,
          isCompleted: !current.isCompleted,
        );
        _filterTasks(_searchController.text);
      }
    });
    _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Pesquisar tarefa...',
                  border: InputBorder.none,
                ),
                onChanged: _filterTasks,
              )
            : const Text('SuperTask'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: _filteredTasks.isEmpty
          ? const Center(child: Text('Nenhuma tarefa encontrada.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _filteredTasks.length,
              itemBuilder: (context, index) {
                final task = _filteredTasks[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: 2,
                  child: InkWell(
                    onTap: () => _viewTaskDetails(task),
                    onLongPress: () => _deleteTask(task.id),
                    child: Column(
                      children: [
                        if (task.imageUrl != null)
                          _buildImage(task.imageUrl!),
                        ListTile(
                          leading: IconButton(
                            icon: Icon(
                              task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: task.isCompleted ? Colors.green : null,
                            ),
                            onPressed: () => _toggleTaskStatus(task),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: task.subject != null && task.subject!.isNotEmpty 
                            ? Text(task.subject!) 
                            : null,
                          trailing: Icon(
                            Icons.circle,
                            size: 12,
                            color: _getPriorityColor(task.priority),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewTask,
        label: const Text('Nova Tarefa'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.alta: return Colors.red;
      case TaskPriority.media: return Colors.orange;
      case TaskPriority.baixa: return Colors.green;
    }
  }

  Widget _buildImage(String path) {
    return Image.file(
      File(path),
      height: 120,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );
  }
}

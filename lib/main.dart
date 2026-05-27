import 'package:flutter/material.dart';
import 'screens/task_list_screen.dart';

void main() {
  runApp(const SuperTaskApp());
}

class SuperTaskApp extends StatelessWidget {
  const SuperTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SuperTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const TaskListScreen(),
    );
  }
}

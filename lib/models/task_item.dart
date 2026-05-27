enum TaskPriority { baixa, media, alta }

class TaskItem {
  final String id;
  final String title;
  final String? subject; // Assunto/Categoria
  final String? description; // Conteúdo detalhado
  final DateTime? dateTime; // Data e Hora
  final TaskPriority priority; // baixa, media, alta
  final String? imageUrl; // Anexo de Imagem
  final String? recurrence; // Novo: Diária, Semanal, etc.
  final String? aiSummary; // Novo: Para armazenar o resumo da IA (RF04)
  final bool isCompleted;

  TaskItem({
    required this.id,
    required this.title,
    this.subject,
    this.description,
    this.dateTime,
    this.priority = TaskPriority.media,
    this.imageUrl,
    this.recurrence,
    this.aiSummary,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'description': description,
        'dateTime': dateTime?.toIso8601String(),
        'priority': priority.name,
        'imageUrl': imageUrl,
        'recurrence': recurrence,
        'aiSummary': aiSummary,
        'isCompleted': isCompleted,
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'],
        title: json['title'],
        subject: json['subject'],
        description: json['description'],
        dateTime: json['dateTime'] != null ? DateTime.parse(json['dateTime']) : null,
        priority: TaskPriority.values.firstWhere(
          (e) => e.name == (json['priority'] ?? 'media'),
          orElse: () => TaskPriority.media,
        ),
        imageUrl: json['imageUrl'],
        recurrence: json['recurrence'],
        aiSummary: json['aiSummary'],
        isCompleted: json['isCompleted'] ?? false,
      );

  TaskItem copyWith({
    String? id,
    String? title,
    String? subject,
    String? description,
    DateTime? dateTime,
    TaskPriority? priority,
    String? imageUrl,
    String? recurrence,
    String? aiSummary,
    bool? isCompleted,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      priority: priority ?? this.priority,
      imageUrl: imageUrl ?? this.imageUrl,
      recurrence: recurrence ?? this.recurrence,
      aiSummary: aiSummary ?? this.aiSummary,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

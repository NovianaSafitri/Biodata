// File: lib/note.dart

class Note {
  final String id;
  final String title;
  final String content;
  final String category;
  final DateTime createdAt;
  final bool isCompleted;
  final DateTime dueDate; 

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    required this.dueDate, 
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'category': category,
    'createdAt': createdAt.toIso8601String(),
    'dueDate': dueDate.toIso8601String(), 
    'isCompleted': isCompleted,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    category: json['category'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    dueDate: DateTime.parse(json['dueDate'] as String), 
    isCompleted: json['isCompleted'] as bool? ?? false,
  );

  Note copyWith({bool? isCompleted, String? title, String? content, String? category, DateTime? dueDate}) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate, 
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
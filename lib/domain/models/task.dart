import '../enums/priority.dart';
import '../enums/task_status.dart';

/// Immutable domain model for a task.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    required this.priority,
    required this.status,
    required this.hasReminder,
    this.reminderAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final Priority priority;
  final TaskStatus status;
  final bool hasReminder;
  final DateTime? reminderAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Creates a copy with the given fields replaced.
  Task copyWith({
    String? id,
    String? title,
    String? Function()? description,
    DateTime? Function()? dueDate,
    Priority? priority,
    TaskStatus? status,
    bool? hasReminder,
    DateTime? Function()? reminderAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description != null ? description() : this.description,
      dueDate: dueDate != null ? dueDate() : this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderAt: reminderAt != null ? reminderAt() : this.reminderAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Converts this task to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority.name,
      'status': status.name,
      'hasReminder': hasReminder,
      'reminderAt': reminderAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Creates a Task from a Firestore document snapshot.
  factory Task.fromFirestore(String docId, Map<String, dynamic> data) {
    return Task(
      id: docId,
      title: data['title'] as String? ?? '',
      description: data['description'] as String?,
      dueDate: data['dueDate'] != null
          ? DateTime.parse(data['dueDate'] as String)
          : null,
      priority: Priority.values.firstWhere(
        (p) => p.name == data['priority'],
        orElse: () => Priority.medium,
      ),
      status: TaskStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => TaskStatus.pending,
      ),
      hasReminder: data['hasReminder'] as bool? ?? false,
      reminderAt: data['reminderAt'] != null
          ? DateTime.parse(data['reminderAt'] as String)
          : null,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'] as String)
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          dueDate == other.dueDate &&
          priority == other.priority &&
          status == other.status &&
          hasReminder == other.hasReminder &&
          reminderAt == other.reminderAt &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        dueDate,
        priority,
        status,
        hasReminder,
        reminderAt,
        createdAt,
        updatedAt,
      );

  @override
  String toString() =>
      'Task(id: $id, title: $title, status: $status, priority: $priority)';
}

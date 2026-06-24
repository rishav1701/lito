import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/enums/priority.dart';
import '../../domain/enums/task_status.dart';
import '../../domain/models/task.dart';

/// Repository that manages tasks in Firebase Firestore.
class TaskRepository {
  TaskRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tasksRef =>
      _firestore.collection('tasks');

  /// Watch all tasks ordered by creation date (newest first).
  Stream<List<Task>> watchAllTasks() {
    return _tasksRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Task.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  /// Watch only pending tasks, ordered by due date (soonest first).
  Stream<List<Task>> watchPendingTasks() {
    return _tasksRef
        .where('status', isEqualTo: TaskStatus.pending.name)
        .orderBy('dueDate')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Task.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  /// Watch only completed tasks.
  Stream<List<Task>> watchCompletedTasks() {
    return _tasksRef
        .where('status', isEqualTo: TaskStatus.completed.name)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Task.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  /// Watch tasks that are overdue (due date before today, still pending).
  /// Firestore doesn't support compound inequality + equality across different
  /// fields in one query, so we fetch pending tasks and filter client-side.
  Stream<List<Task>> watchOverdueTasks() {
    return _tasksRef
        .where('status', isEqualTo: TaskStatus.pending.name)
        .snapshots()
        .map((snap) {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      return snap.docs
          .map((doc) => Task.fromFirestore(doc.id, doc.data()))
          .where((task) =>
              task.dueDate != null && task.dueDate!.isBefore(todayStart))
          .toList()
        ..sort((a, b) => (a.dueDate ?? DateTime(9999))
            .compareTo(b.dueDate ?? DateTime(9999)));
    });
  }

  /// Watch tasks due today (pending only).
  Stream<List<Task>> watchTasksDueToday() {
    return _tasksRef
        .where('status', isEqualTo: TaskStatus.pending.name)
        .snapshots()
        .map((snap) {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
      return snap.docs
          .map((doc) => Task.fromFirestore(doc.id, doc.data()))
          .where((task) =>
              task.dueDate != null &&
              !task.dueDate!.isBefore(todayStart) &&
              !task.dueDate!.isAfter(todayEnd))
          .toList();
    });
  }

  /// Get a single task by ID.
  Future<Task?> getTaskById(String id) async {
    final doc = await _tasksRef.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return Task.fromFirestore(doc.id, doc.data()!);
  }

  /// Create a new task. Returns the new document ID.
  Future<String> createTask({
    required String title,
    String? description,
    DateTime? dueDate,
    required Priority priority,
    bool hasReminder = false,
    DateTime? reminderAt,
  }) async {
    final now = DateTime.now();
    final task = Task(
      id: '', // placeholder, will be replaced by Firestore doc ID
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      status: TaskStatus.pending,
      hasReminder: hasReminder,
      reminderAt: reminderAt,
      createdAt: now,
      updatedAt: now,
    );
    final docRef = await _tasksRef.add(task.toFirestore());
    return docRef.id;
  }

  /// Update an existing task.
  Future<bool> updateTask(Task task) async {
    try {
      await _tasksRef.doc(task.id).update(task.toFirestore());
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Toggle task completion status.
  Future<bool> toggleTaskStatus(Task task) {
    final newStatus = task.status == TaskStatus.completed
        ? TaskStatus.pending
        : TaskStatus.completed;
    return updateTask(task.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    ));
  }

  /// Archive a task.
  Future<bool> archiveTask(Task task) {
    return updateTask(task.copyWith(
      status: TaskStatus.archived,
      updatedAt: DateTime.now(),
    ));
  }

  /// Delete a task by ID.
  Future<void> deleteTask(String id) async {
    await _tasksRef.doc(id).delete();
  }

  /// Count of pending tasks due today (one-shot).
  Future<int> countTasksDueToday() async {
    final snap = await _tasksRef
        .where('status', isEqualTo: TaskStatus.pending.name)
        .get();
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return snap.docs
        .map((doc) => Task.fromFirestore(doc.id, doc.data()))
        .where((task) =>
            task.dueDate != null &&
            !task.dueDate!.isBefore(todayStart) &&
            !task.dueDate!.isAfter(todayEnd))
        .length;
  }

  /// Count of overdue tasks (one-shot).
  Future<int> countOverdueTasks() async {
    final snap = await _tasksRef
        .where('status', isEqualTo: TaskStatus.pending.name)
        .get();
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return snap.docs
        .map((doc) => Task.fromFirestore(doc.id, doc.data()))
        .where(
            (task) => task.dueDate != null && task.dueDate!.isBefore(todayStart))
        .length;
  }
}

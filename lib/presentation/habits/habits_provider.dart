import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/habit_repository.dart';
import '../../domain/enums/habit_frequency.dart';
import '../../domain/models/habit.dart';
import '../tasks/tasks_provider.dart';

// ══════════════════════════════════════════════════════════════════
// Stream providers for reactive habit lists
// ══════════════════════════════════════════════════════════════════

/// All habits.
final allHabitsProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(habitRepositoryProvider).watchAllHabits();
});

// ══════════════════════════════════════════════════════════════════
// Habit mutations
// ══════════════════════════════════════════════════════════════════

final habitActionsProvider =
    Provider<HabitActions>((ref) => HabitActions(ref));

class HabitActions {
  HabitActions(this._ref);
  final Ref _ref;

  HabitRepository get _repo => _ref.read(habitRepositoryProvider);

  Future<String> createHabit({
    required String title,
    String? description,
    required HabitFrequency frequency,
    int? targetDaysPerWeek,
    required String colorHex,
    required int iconCodePoint,
  }) {
    return _repo.createHabit(
      title: title,
      description: description,
      frequency: frequency,
      targetDaysPerWeek: targetDaysPerWeek,
      colorHex: colorHex,
      iconCodePoint: iconCodePoint,
    );
  }

  Future<void> updateHabit(Habit habit) async {
    await _repo.updateHabit(habit);
  }

  Future<void> markComplete(String habitId) async {
    await _repo.markHabitComplete(habitId);
  }

  Future<void> unmarkComplete(String habitId) async {
    await _repo.unmarkHabitComplete(habitId);
  }

  Future<void> deleteHabit(String id) async {
    await _repo.deleteHabit(id);
  }
}

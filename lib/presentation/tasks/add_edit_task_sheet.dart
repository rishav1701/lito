import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/app_strings.dart';
import '../../domain/enums/priority.dart';
import '../../domain/models/task.dart';
import 'tasks_provider.dart';

/// Modal bottom sheet for creating or editing a task.
class AddEditTaskSheet extends ConsumerStatefulWidget {
  const AddEditTaskSheet({super.key, this.existingTask});

  final Task? existingTask;

  @override
  ConsumerState<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends ConsumerState<AddEditTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late Priority _priority;
  DateTime? _dueDate;
  bool _hasReminder = false;
  DateTime? _reminderAt;
  bool _isSaving = false;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _priority = t?.priority ?? Priority.medium;
    _dueDate = t?.dueDate;
    _hasReminder = t?.hasReminder ?? false;
    _reminderAt = t?.reminderAt;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.backgroundElevated,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.textMuted,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Title
                Text(
                  _isEditing ? AppStrings.editTask : AppStrings.addTask,
                  style: AppTypography.headlineMedium,
                ),
                const SizedBox(height: 20),

                // ── Task Title ──
                TextFormField(
                  controller: _titleController,
                  style: AppTypography.bodyLarge,
                  decoration: const InputDecoration(
                    hintText: AppStrings.taskTitle,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return AppStrings.titleRequired;
                    }
                    return null;
                  },
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 14),

                // ── Description ──
                TextFormField(
                  controller: _descController,
                  style: AppTypography.bodyMedium,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: AppStrings.taskDescription,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 20),

                // ── Due Date ──
                _OptionTile(
                  icon: Icons.calendar_today_rounded,
                  label: AppStrings.dueDate,
                  value: _dueDate != null
                      ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                      : AppStrings.selectDueDate,
                  hasValue: _dueDate != null,
                  onTap: _pickDueDate,
                  onClear: _dueDate != null
                      ? () => setState(() {
                            _dueDate = null;
                            _hasReminder = false;
                            _reminderAt = null;
                          })
                      : null,
                ),
                const SizedBox(height: 12),

                // ── Priority ──
                Text(AppStrings.priority,
                    style: AppTypography.labelMedium
                        .copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: Priority.values.map((p) {
                    final isSelected = p == _priority;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                            right:
                                p != Priority.low ? 8 : 0),
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _priority = p);
                          },
                          child: AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _priorityColor(p)
                                      .withValues(alpha: 0.15)
                                  : AppColors.backgroundSubtle,
                              borderRadius:
                                  BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? _priorityColor(p)
                                        .withValues(alpha: 0.5)
                                    : AppColors.border,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _priorityLabel(p),
                                style: AppTypography.labelMedium
                                    .copyWith(
                                  color: isSelected
                                      ? _priorityColor(p)
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // ── Reminder ──
                Row(
                  children: [
                    const Icon(Icons.notifications_outlined,
                        size: 20, color: AppColors.textMuted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(AppStrings.setReminder,
                          style: AppTypography.bodyMedium),
                    ),
                    Switch.adaptive(
                      value: _hasReminder,
                      activeTrackColor: AppColors.accentPrimary,
                      onChanged: (val) {
                        setState(() {
                          _hasReminder = val;
                          if (val && _dueDate != null) {
                            _reminderAt = _dueDate!.subtract(
                                const Duration(hours: 1));
                          }
                        });
                        if (val) _pickReminderTime();
                      },
                    ),
                  ],
                ),
                if (_hasReminder && _reminderAt != null) ...[
                  const SizedBox(height: 8),
                  _OptionTile(
                    icon: Icons.access_time_rounded,
                    label: AppStrings.reminderTime,
                    value:
                        '${_reminderAt!.day}/${_reminderAt!.month}/${_reminderAt!.year} ${_reminderAt!.hour}:${_reminderAt!.minute.toString().padLeft(2, '0')}',
                    hasValue: true,
                    onTap: _pickReminderTime,
                  ),
                ],
                const SizedBox(height: 32),

                // ── Save Button ──
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(AppStrings.save),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.accentPrimary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _pickReminderTime() async {
    final now = DateTime.now();
    final initialDate = _reminderAt ?? _dueDate ?? now;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 3)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _reminderAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final actions = ref.read(taskActionsProvider);
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();

    if (_isEditing) {
      final updated = widget.existingTask!.copyWith(
        title: title,
        description: () => desc.isEmpty ? null : desc,
        dueDate: () => _dueDate,
        priority: _priority,
        hasReminder: _hasReminder,
        reminderAt: () => _reminderAt,
        updatedAt: DateTime.now(),
      );
      await actions.updateTask(updated);
    } else {
      await actions.createTask(
        title: title,
        description: desc.isEmpty ? null : desc,
        dueDate: _dueDate,
        priority: _priority,
        hasReminder: _hasReminder,
        reminderAt: _reminderAt,
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Color _priorityColor(Priority p) {
    switch (p) {
      case Priority.high:
        return AppColors.priorityHigh;
      case Priority.medium:
        return AppColors.priorityMedium;
      case Priority.low:
        return AppColors.priorityLow;
    }
  }

  String _priorityLabel(Priority p) {
    switch (p) {
      case Priority.high:
        return AppStrings.high;
      case Priority.medium:
        return AppStrings.medium;
      case Priority.low:
        return AppStrings.low;
    }
  }
}

// ══════════════════════════════════════════════════════════════════

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.hasValue,
    required this.onTap,
    this.onClear,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool hasValue;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.backgroundSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppTypography.labelSmall
                          .copyWith(color: AppColors.textMuted)),
                  Text(
                    value,
                    style: AppTypography.bodyMedium.copyWith(
                      color: hasValue
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Icon(Icons.close_rounded,
                    size: 18, color: AppColors.textMuted),
              ),
          ],
        ),
      ),
    );
  }
}

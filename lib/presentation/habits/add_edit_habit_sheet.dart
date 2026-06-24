import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/app_strings.dart';
import '../../domain/enums/habit_frequency.dart';
import '../../domain/models/habit.dart';
import 'habits_provider.dart';

/// Modal bottom sheet for creating or editing a habit.
class AddEditHabitSheet extends ConsumerStatefulWidget {
  const AddEditHabitSheet({super.key, this.existingHabit});

  final Habit? existingHabit;

  @override
  ConsumerState<AddEditHabitSheet> createState() =>
      _AddEditHabitSheetState();
}

class _AddEditHabitSheetState extends ConsumerState<AddEditHabitSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late HabitFrequency _frequency;
  late int _targetDays;
  late int _selectedIconCodePoint;
  late Color _selectedColor;
  bool _isSaving = false;

  bool get _isEditing => widget.existingHabit != null;

  static const List<IconData> _iconOptions = [
    Icons.fitness_center_rounded,
    Icons.menu_book_rounded,
    Icons.self_improvement_rounded,
    Icons.water_drop_rounded,
    Icons.directions_run_rounded,
    Icons.bedtime_rounded,
    Icons.music_note_rounded,
    Icons.code_rounded,
    Icons.brush_rounded,
    Icons.restaurant_rounded,
    Icons.favorite_rounded,
    Icons.spa_rounded,
    Icons.eco_rounded,
    Icons.psychology_rounded,
    Icons.edit_note_rounded,
    Icons.health_and_safety_rounded,
    Icons.timer_rounded,
    Icons.school_rounded,
    Icons.language_rounded,
    Icons.phone_disabled_rounded,
    Icons.local_cafe_rounded,
    Icons.pets_rounded,
    Icons.cleaning_services_rounded,
    Icons.savings_rounded,
  ];

  @override
  void initState() {
    super.initState();
    final h = widget.existingHabit;
    _titleController = TextEditingController(text: h?.title ?? '');
    _descController = TextEditingController(text: h?.description ?? '');
    _frequency = h?.frequency ?? HabitFrequency.daily;
    _targetDays = h?.targetDaysPerWeek ?? 5;
    _selectedIconCodePoint = h?.iconCodePoint ?? Icons.fitness_center_rounded.codePoint;
    _selectedColor = h != null
        ? Color(int.tryParse(h.colorHex.replaceFirst('#', '0xFF')) ??
            0xFF6366F1)
        : AppColors.habitColorPresets[0];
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
      initialChildSize: 0.82,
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

                Text(
                  _isEditing
                      ? AppStrings.editHabit
                      : AppStrings.addHabit,
                  style: AppTypography.headlineMedium,
                ),
                const SizedBox(height: 20),

                // ── Title ──
                TextFormField(
                  controller: _titleController,
                  style: AppTypography.bodyLarge,
                  decoration: const InputDecoration(
                    hintText: AppStrings.habitTitle,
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
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: AppStrings.habitDescription,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 20),

                // ── Frequency ──
                Text(AppStrings.frequency,
                    style: AppTypography.labelMedium
                        .copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: HabitFrequency.values.map((f) {
                    final isSelected = f == _frequency;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                            right: f == HabitFrequency.daily
                                ? 8
                                : 0),
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _frequency = f);
                          },
                          child: AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.accentPrimary
                                      .withValues(alpha: 0.15)
                                  : AppColors.backgroundSubtle,
                              borderRadius:
                                  BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accentPrimary
                                        .withValues(alpha: 0.5)
                                    : AppColors.border,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                f == HabitFrequency.daily
                                    ? AppStrings.daily
                                    : AppStrings.weekly,
                                style: AppTypography.labelMedium
                                    .copyWith(
                                  color: isSelected
                                      ? AppColors.accentPrimary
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

                // ── Target days (weekly only) ──
                if (_frequency == HabitFrequency.weekly) ...[
                  const SizedBox(height: 16),
                  Text(AppStrings.targetDays,
                      style: AppTypography.labelMedium
                          .copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(7, (i) {
                      final day = i + 1;
                      final isSelected = day <= _targetDays;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _targetDays = day);
                        },
                        child: AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 200),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.accentPrimary
                                : AppColors.backgroundSubtle,
                            borderRadius:
                                BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.accentPrimary
                                  : AppColors.border,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '$day',
                              style: AppTypography.labelMedium
                                  .copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
                const SizedBox(height: 20),

                // ── Color Picker ──
                Text(AppStrings.chooseColor,
                    style: AppTypography.labelMedium
                        .copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children:
                      AppColors.habitColorPresets.map((color) {
                    final isSelected = _selectedColor.toARGB32() ==
                        color.toARGB32();
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedColor = color);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: Colors.white, width: 3)
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color
                                        .withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  )
                                ]
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // ── Icon Picker ──
                Text(AppStrings.chooseIcon,
                    style: AppTypography.labelMedium
                        .copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: _iconOptions.length,
                  itemBuilder: (context, index) {
                    final icon = _iconOptions[index];
                    final isSelected =
                        icon.codePoint == _selectedIconCodePoint;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() =>
                            _selectedIconCodePoint = icon.codePoint);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _selectedColor
                                  .withValues(alpha: 0.2)
                              : AppColors.backgroundSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? _selectedColor
                                : AppColors.border,
                          ),
                        ),
                        child: Icon(
                          icon,
                          size: 22,
                          color: isSelected
                              ? _selectedColor
                              : AppColors.textMuted,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),

                // ── Save ──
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

  String _colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final actions = ref.read(habitActionsProvider);
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final colorHex = _colorToHex(_selectedColor);

    if (_isEditing) {
      final updated = widget.existingHabit!.copyWith(
        title: title,
        description: () => desc.isEmpty ? null : desc,
        frequency: _frequency,
        targetDaysPerWeek: () =>
            _frequency == HabitFrequency.weekly ? _targetDays : null,
        colorHex: colorHex,
        iconCodePoint: _selectedIconCodePoint,
      );
      await actions.updateHabit(updated);
    } else {
      await actions.createHabit(
        title: title,
        description: desc.isEmpty ? null : desc,
        frequency: _frequency,
        targetDaysPerWeek:
            _frequency == HabitFrequency.weekly ? _targetDays : null,
        colorHex: colorHex,
        iconCodePoint: _selectedIconCodePoint,
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}

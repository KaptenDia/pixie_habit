import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/habit.dart';
import '../../viewmodels/habit_viewmodel.dart';
import '../../widgets/pixel_button.dart';

/// Habit Form Screen - Add or edit habit
class HabitFormScreen extends ConsumerStatefulWidget {
  final int? habitId;

  const HabitFormScreen({super.key, this.habitId});

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedIcon = HabitIcons.icons.first;
  Color _selectedColor = AppColors.habitColors.first;
  HabitFrequency _selectedFrequency = HabitFrequency.daily;
  int _targetDays = AppConstants.defaultHabitTargetDays;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.habitId != null) {
      _loadHabitData();
    }
  }

  Future<void> _loadHabitData() async {
    final habitAsync = ref.read(habitByIdProvider(widget.habitId!));
    habitAsync.when(
      data: (habit) {
        if (habit != null) {
          setState(() {
            _nameController.text = habit.name;
            _descriptionController.text = habit.description ?? '';
            _selectedIcon = habit.icon;
            _selectedColor =
                Color(int.parse(habit.color.replaceFirst('#', '0xFF')));
            _selectedFrequency = habit.frequency;
            _targetDays = habit.targetDays;
          });
        }
      },
      loading: () {},
      error: (_, __) {},
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habitId == null ? 'Add Habit' : 'Edit Habit'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Name Field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Habit Name *',
                hintText: 'e.g., Morning Exercise',
                prefixIcon: Icon(Icons.edit),
              ),
              maxLength: AppConstants.maxHabitNameLength,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a habit name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description Field
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What is this habit about?',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
              maxLength: AppConstants.maxHabitDescriptionLength,
            ),
            const SizedBox(height: 24),

            // Icon Selector
            Text(
              'Choose an Icon',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _buildIconSelector(),
            const SizedBox(height: 24),

            // Color Selector
            Text(
              'Choose a Color',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _buildColorSelector(),
            const SizedBox(height: 24),

            // Frequency Selector
            Text(
              'Frequency',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _buildFrequencySelector(),
            const SizedBox(height: 24),

            // Target Days
            Text(
              'Target Days: $_targetDays days',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Slider(
              value: _targetDays.toDouble(),
              min: 7,
              max: 90,
              divisions: 83,
              label: '$_targetDays days',
              onChanged: (value) {
                setState(() {
                  _targetDays = value.toInt();
                });
              },
            ),
            const SizedBox(height: 32),

            // Submit Button
            PixelButton(
              text: widget.habitId == null ? 'Create Habit' : 'Update Habit',
              onPressed: _submitForm,
              isLoading: _isLoading,
              icon: const Icon(Icons.check),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconSelector() {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: HabitIcons.icons.length,
        itemBuilder: (context, index) {
          final icon = HabitIcons.icons[index];
          final isSelected = icon == _selectedIcon;
          return GestureDetector(
            onTap: () => setState(() => _selectedIcon = icon),
            child: Container(
              width: 60,
              height: 60,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? _selectedColor.withAlpha(50)
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: isSelected
                    ? Border.all(color: _selectedColor, width: 2)
                    : null,
              ),
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 28)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorSelector() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: AppColors.habitColors.length,
        itemBuilder: (context, index) {
          final color = AppColors.habitColors[index];
          final isSelected = color == _selectedColor;
          return GestureDetector(
            onTap: () => setState(() => _selectedColor = color),
            child: Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: AppColors.textPrimary, width: 3)
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withAlpha(125),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white)
                  : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildFrequencySelector() {
    return Row(
      children: HabitFrequency.values.map((frequency) {
        final isSelected = frequency == _selectedFrequency;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(frequency.displayName),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedFrequency = frequency);
              },
              selectedColor: _selectedColor.withAlpha(75),
              backgroundColor: AppColors.surfaceVariant,
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final colorHex =
        '#${_selectedColor.value.toRadixString(16).substring(2).toUpperCase()}';

    final habit = Habit(
      id: widget.habitId,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      icon: _selectedIcon,
      color: colorHex,
      frequency: _selectedFrequency,
      targetDays: _targetDays,
    );

    bool success;
    if (widget.habitId == null) {
      success = await ref.read(habitListProvider.notifier).addHabit(habit);
    } else {
      success = await ref.read(habitListProvider.notifier).updateHabit(habit);
    }

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.habitId == null
                ? 'Habit created successfully! 🎉'
                : 'Habit updated successfully! ✨',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.habitId == null
                ? 'Failed to create habit'
                : 'Failed to update habit',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}

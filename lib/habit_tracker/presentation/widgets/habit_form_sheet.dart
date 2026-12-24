import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/habit.dart';
import '../providers/habit_provider.dart';
import 'habit_style.dart';

Future<void> showHabitForm(BuildContext context, [Habit? habit]) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ChangeNotifierProvider.value(
      value: context.read<HabitProvider>(),
      child: HabitFormSheet(habit: habit),
    ),
  );
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.habit?.name);
  late int _iconIndex = widget.habit?.iconIndex ?? 0;
  late int _colorIndex = widget.habit?.colorIndex ?? 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<HabitProvider>();
    final habit = widget.habit;
    if (habit == null) {
      await provider.add(
        name: _name.text,
        iconIndex: _iconIndex,
        colorIndex: _colorIndex,
      );
    } else {
      await provider.edit(
        habit,
        name: _name.text,
        iconIndex: _iconIndex,
        colorIndex: _colorIndex,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = habitColor(_colorIndex);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.habit == null ? 'Yangi odat' : 'Odatni tahrirlash',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              autofocus: widget.habit == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Odat nomi',
                hintText: 'Masalan: 2 litr suv ichish',
                border: const OutlineInputBorder(),
                prefixIcon: Icon(habitIcon(_iconIndex), color: color),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Odat nomini kiriting'
                  : null,
            ),
            const SizedBox(height: 20),
            Text('Belgi', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < habitIcons.length; i++)
                  _Choice(
                    selected: i == _iconIndex,
                    color: color,
                    onTap: () => setState(() => _iconIndex = i),
                    child: Icon(
                      habitIcons[i],
                      color: i == _iconIndex ? Colors.white : color,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Rang', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < habitColors.length; i++)
                  _Choice(
                    selected: i == _colorIndex,
                    color: habitColors[i],
                    onTap: () => setState(() => _colorIndex = i),
                    child: i == _colorIndex
                        ? const Icon(Icons.check, color: Colors.white)
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('Saqlash'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.selected,
    required this.color,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? color : color.withValues(alpha: 0.15),
        ),
        child: Center(child: child),
      ),
    );
  }
}

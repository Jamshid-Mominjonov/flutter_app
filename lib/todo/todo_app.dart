import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

import 'task.dart';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vazifalar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      locale: const Locale('uz'),
      supportedLocales: const [Locale('uz'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const TodoHomePage(),
    );
  }
}

extension PriorityLabel on Priority {
  String get label => switch (this) {
    Priority.low => 'Past',
    Priority.medium => "O'rta",
    Priority.high => 'Yuqori',
  };

  Color get color => switch (this) {
    Priority.low => Colors.green,
    Priority.medium => Colors.orange,
    Priority.high => Colors.red,
  };
}

String formatDeadline(DateTime value) {
  return DateFormat('dd.MM.yyyy  HH:mm').format(value);
}

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key, this.store});

  final TaskStore? store;

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  late final TaskStore _store = widget.store ?? TaskStore();

  @override
  void initState() {
    super.initState();
    if (!_store.loaded) _store.load();
  }

  @override
  void dispose() {
    if (widget.store == null) _store.dispose();
    super.dispose();
  }

  Future<void> _openEditor([Task? task]) async {
    final result = await Navigator.of(context).push<Task>(
      MaterialPageRoute(builder: (_) => TaskEditorPage(task: task)),
    );
    if (result == null) return;
    if (task == null) {
      _store.add(result);
    } else {
      _store.update(result);
    }
  }

  void _delete(Task task) {
    final index = _store.remove(task);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text("\"${task.title}\" o'chirildi"),
          action: SnackBarAction(
            label: 'Qaytarish',
            onPressed: () => _store.restore(index, task),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final tasks = _store.visible;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Vazifalar'),
            actions: [
              PopupMenuButton<TaskSort>(
                icon: const Icon(Icons.sort),
                tooltip: 'Saralash',
                initialValue: _store.sort,
                onSelected: _store.setSort,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: TaskSort.deadline,
                    child: Text("Deadline bo'yicha"),
                  ),
                  PopupMenuItem(
                    value: TaskSort.priority,
                    child: Text("Muhimlik bo'yicha"),
                  ),
                ],
              ),
              IconButton(
                tooltip: "Bajarilganlarni o'chirish",
                icon: const Icon(Icons.cleaning_services_outlined),
                onPressed: _store.doneCount == 0 ? null : _store.clearDone,
              ),
            ],
          ),
          body: !_store.loaded
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    _Summary(
                      done: _store.doneCount,
                      total: _store.total,
                      overdue: _store.overdueCount,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<TaskFilter>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: TaskFilter.all,
                              label: Text('Hammasi'),
                            ),
                            ButtonSegment(
                              value: TaskFilter.active,
                              label: Text('Faol'),
                            ),
                            ButtonSegment(
                              value: TaskFilter.done,
                              label: Text('Bajarilgan'),
                            ),
                          ],
                          selected: {_store.filter},
                          onSelectionChanged: (value) =>
                              _store.setFilter(value.first),
                        ),
                      ),
                    ),
                    Expanded(
                      child: tasks.isEmpty
                          ? const _EmptyState()
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                              itemCount: tasks.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final task = tasks[index];
                                return Dismissible(
                                  key: ValueKey(task.id),
                                  direction: DismissDirection.endToStart,
                                  background: const _DeleteBackground(),
                                  onDismissed: (_) => _delete(task),
                                  child: TaskTile(
                                    task: task,
                                    onToggle: () => _store.toggle(task),
                                    onTap: () => _openEditor(task),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('Yangi vazifa'),
          ),
        );
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.done,
    required this.total,
    required this.overdue,
  });

  final int done;
  final int total;
  final int overdue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(16),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Bajarildi: $done / $total',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (overdue > 0)
                  Text(
                    "Muddati o'tgan: $overdue",
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.red,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 8,
                value: total == 0 ? 0 : done / total,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outline;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.task_alt, size: 64, color: color),
          const SizedBox(height: 12),
          Text("Vazifalar yo'q", style: TextStyle(color: color, fontSize: 16)),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }
}

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deadline = task.deadline;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: task.priority.color, width: 5),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(value: task.done, onChanged: (_) => onToggle()),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                          color: task.done ? theme.colorScheme.outline : null,
                        ),
                      ),
                      if (task.note.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            task.note,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _Badge(
                            icon: Icons.flag,
                            text: task.priority.label,
                            color: task.priority.color,
                          ),
                          if (deadline != null)
                            _Badge(
                              icon: Icons.schedule,
                              text: formatDeadline(deadline),
                              color: task.isOverdue
                                  ? Colors.red
                                  : theme.colorScheme.primary,
                            ),
                          if (task.isOverdue)
                            const _Badge(
                              icon: Icons.warning_amber,
                              text: "Muddati o'tgan",
                              color: Colors.red,
                            ),
                          if (task.done)
                            const _Badge(
                              icon: Icons.check_circle,
                              text: 'Bajarildi',
                              color: Colors.green,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}

class TaskEditorPage extends StatefulWidget {
  const TaskEditorPage({super.key, this.task});

  final Task? task;

  @override
  State<TaskEditorPage> createState() => _TaskEditorPageState();
}

class _TaskEditorPageState extends State<TaskEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _note = TextEditingController(text: widget.task?.note);
  late Priority _priority = widget.task?.priority ?? Priority.medium;
  late DateTime? _deadline = widget.task?.deadline;
  late bool _done = widget.task?.done ?? false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final initial = _deadline ?? now.add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!mounted) return;
    final picked = time ?? const TimeOfDay(hour: 23, minute: 59);
    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Task(
        id: widget.task?.id ?? TaskStore.newId(),
        title: _title.text.trim(),
        note: _note.text.trim(),
        priority: _priority,
        deadline: _deadline,
        done: _done,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deadline = _deadline;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Yangi vazifa' : 'Vazifani tahrirlash'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              autofocus: widget.task == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Vazifa nomi',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Vazifa nomini kiriting'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _note,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Izoh (ixtiyoriy)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text('Muhimlik darajasi', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<Priority>(
              showSelectedIcon: false,
              segments: [
                for (final priority in Priority.values)
                  ButtonSegment(
                    value: priority,
                    icon: Icon(Icons.flag, color: priority.color),
                    label: Text(priority.label),
                  ),
              ],
              selected: {_priority},
              onSelectionChanged: (value) =>
                  setState(() => _priority = value.first),
            ),
            const SizedBox(height: 24),
            Text('Deadline', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.event),
                title: Text(
                  deadline == null ? 'Belgilanmagan' : formatDeadline(deadline),
                ),
                subtitle: const Text('Sana va vaqtni tanlang'),
                onTap: _pickDeadline,
                trailing: deadline == null
                    ? null
                    : IconButton(
                        tooltip: "Deadline'ni olib tashlash",
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _deadline = null),
                      ),
              ),
            ),
            if (widget.task != null) ...[
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Bajarildi'),
                value: _done,
                onChanged: (value) => setState(() => _done = value),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}

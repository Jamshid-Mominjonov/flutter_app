import 'package:flutter/material.dart';

void main() {
  runApp(const CreateTaskApp());
}

const Color kViolet = Color(0xFF5B5FD6);
const Color kTextDark = Color(0xFF111111);
const Color kTextGrey = Color(0xFF5F6368);
const Color kLine = Color(0xFFE8E8EC);

ThemeData createTaskTheme() {
  return ThemeData(
    scaffoldBackgroundColor: const Color(0xFFDCDCE6),
    colorScheme: ColorScheme.fromSeed(seedColor: kViolet),
  );
}

class CreateTaskApp extends StatelessWidget {
  const CreateTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Create new task',
      debugShowCheckedModeBanner: false,
      theme: createTaskTheme(),
      home: const TasksScreen(),
    );
  }
}

class Task {
  const Task({
    required this.title,
    required this.project,
    required this.dueDate,
    required this.assignees,
    required this.priority,
  });

  final String title;
  final String project;
  final DateTime dueDate;
  final List<String> assignees;
  final String priority;
}

const List<String> kAvatars = [
  'assets/images/assignee_1.jpg',
  'assets/images/assignee_2.jpg',
  'assets/images/assignee_3.jpg',
];

String formatDue(DateTime date) {
  final today = DateUtils.dateOnly(DateTime.now());
  final diff = DateUtils.dateOnly(date).difference(today).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  return '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.${date.year}';
}

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final List<Task> _tasks = [];

  Future<void> _openSheet() async {
    final task = await showModalBottomSheet<Task>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const CreateTaskSheet(),
    );
    if (task != null) setState(() => _tasks.add(task));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFDCDCE6),
        title: const Text('Tasks'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openSheet,
        backgroundColor: kViolet,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
      body: _tasks.isEmpty
          ? const Center(
              child: Text(
                'Hali vazifa yo\'q',
                style: TextStyle(color: kTextGrey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(task.title),
                    subtitle: Text(
                      '${task.project} · ${formatDue(task.dueDate)} · '
                      '${task.priority}',
                    ),
                    trailing: Text('${task.assignees.length} 👤'),
                  ),
                );
              },
            ),
    );
  }
}

class CreateTaskSheet extends StatefulWidget {
  const CreateTaskSheet({super.key});

  @override
  State<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<CreateTaskSheet> {
  final _titleController =
      TextEditingController(text: 'Work on the checkout prototype');
  DateTime _dueDate = DateTime.now();
  final List<String> _assignees = List.of(kAvatars);
  bool _advanced = false;
  String _priority = 'Medium';

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _addAssignee() {
    final missing = kAvatars.where((a) => !_assignees.contains(a)).toList();
    if (missing.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hamma a\'zolar qo\'shilgan')),
      );
      return;
    }
    setState(() => _assignees.add(missing.first));
  }

  void _done() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    Navigator.pop(
      context,
      Task(
        title: title,
        project: 'Flasso App',
        dueDate: _dueDate,
        assignees: List.of(_assignees),
        priority: _priority,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kLine,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Create new task',
                      style: TextStyle(
                        color: kTextDark,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF0F0F3),
                    ),
                    icon: const Icon(Icons.close, color: kTextDark, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Title', style: TextStyle(color: kTextGrey)),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD9D9DE)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: kViolet),
                  ),
                ),
              ),
              _row(
                'Project',
                _pill(
                  background: const Color(0xFFF0F0F3),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(radius: 4, backgroundColor: Color(0xFF4CC9A0)),
                      SizedBox(width: 8),
                      Text('Flasso App', style: TextStyle(color: kTextDark)),
                    ],
                  ),
                ),
              ),
              const Divider(color: kLine, height: 1),
              _row(
                'Due Date',
                GestureDetector(
                  onTap: _pickDate,
                  child: _pill(
                    background: const Color(0xFFFDECEC),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: Color(0xFFE5484D),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          formatDue(_dueDate),
                          style: const TextStyle(color: Color(0xFFE5484D)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(color: kLine, height: 1),
              const SizedBox(height: 18),
              const Text('Assignee', style: TextStyle(color: kTextGrey)),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final avatar in _assignees)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _assignees.remove(avatar)),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundImage: AssetImage(avatar),
                        ),
                      ),
                    ),
                  InkWell(
                    onTap: _addAssignee,
                    customBorder: const CircleBorder(),
                    child: const CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(0xFFE9E9FB),
                      child: Icon(Icons.add, color: kViolet, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => setState(() => _advanced = !_advanced),
                style: TextButton.styleFrom(
                  foregroundColor: kViolet,
                  padding: EdgeInsets.zero,
                ),
                icon: Icon(
                  _advanced ? Icons.expand_less : Icons.expand_more,
                ),
                label: const Text(
                  'Advanced settings',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              if (_advanced)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'Low', label: Text('Low')),
                      ButtonSegment(value: 'Medium', label: Text('Medium')),
                      ButtonSegment(value: 'High', label: Text('High')),
                    ],
                    selected: {_priority},
                    onSelectionChanged: (value) =>
                        setState(() => _priority = value.first),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _done,
                  style: FilledButton.styleFrom(
                    backgroundColor: kViolet,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Done', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, Widget trailing) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: kTextGrey)),
          const Spacer(),
          trailing,
        ],
      ),
    );
  }

  Widget _pill({required Color background, required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

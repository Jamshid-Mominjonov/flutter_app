import 'package:flutter/material.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

void main() {
  runApp(const TaskPlannerApp());
}

const Color kBlack = Color(0xFF111111);
const Color kGreyLight = Color(0xFFEFF1F2);
const Color kOrange = Color(0xFFDF5529);
const Color kPanel = Color(0xFFFCFCFC);
const Color kDayCard = Color(0xFF1E1E1E);
const Color kTextGrey = Color(0xFF3A3A3A);

ThemeData taskPlannerTheme() {
  return ThemeData(
    scaffoldBackgroundColor: kBlack,
    colorScheme: ColorScheme.fromSeed(seedColor: kOrange),
  );
}

class TaskPlannerApp extends StatelessWidget {
  const TaskPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tasks',
      debugShowCheckedModeBanner: false,
      theme: taskPlannerTheme(),
      home: const TaskPlannerScreen(),
    );
  }
}

class TaskColor {
  const TaskColor(this.card, this.dot);

  final Color card;
  final Color dot;
}

const List<TaskColor> kTaskColors = [
  TaskColor(Color(0xFFF6D9B9), Color(0xFFF2994A)),
  TaskColor(Color(0xFFC3F2CC), Color(0xFF4CD964)),
  TaskColor(Color(0xFFF1C9F5), Color(0xFFE040FB)),
  TaskColor(Color(0xFFBFE6F5), Color(0xFF1565C0)),
];

class Task {
  const Task({
    required this.title,
    required this.description,
    required this.start,
    required this.end,
    required this.color,
  });

  final String title;
  final String description;
  final TimeOfDay start;
  final TimeOfDay end;
  final TaskColor color;
}

const List<String> kWeekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> kMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String formatTime(TimeOfDay time) {
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

int toMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

List<Task> sampleTasks() {
  const templates = [
    ('Daily sync', 'To discuss with team all work processes for the day', 9, 0, 10, 30),
    ('UX Wireframes design', 'Make 10 Wireframes for a mobile fitness app. Need to show the basic functionality of the screens and the layout of the elements', 10, 30, 13, 30),
    ('Dribbble shots', 'Make 2 shots for Dribbble on any topic', 13, 30, 18, 0),
    ('Logo design', 'Create 4 versions of a logo for TBD task management app', 16, 0, 17, 30),
    ('Code review', 'Review pull requests from the mobile team', 17, 30, 18, 30),
    ('English lesson', 'Speaking practice and new vocabulary', 19, 0, 20, 0),
    ('Gym', 'Upper body workout', 20, 0, 21, 0),
    ('Reading', 'Read 30 pages of a book', 21, 30, 22, 0),
    ('Plan tomorrow', 'Write down top 3 priorities', 22, 0, 22, 15),
  ];
  return [
    for (var i = 0; i < templates.length; i++)
      Task(
        title: templates[i].$1,
        description: templates[i].$2,
        start: TimeOfDay(hour: templates[i].$3, minute: templates[i].$4),
        end: TimeOfDay(hour: templates[i].$5, minute: templates[i].$6),
        color: kTaskColors[i % kTaskColors.length],
      ),
  ];
}

class TaskPlannerScreen extends StatefulWidget {
  const TaskPlannerScreen({super.key});

  @override
  State<TaskPlannerScreen> createState() => _TaskPlannerScreenState();
}

class _TaskPlannerScreenState extends State<TaskPlannerScreen> {
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _selected = _today;
  late final List<DateTime> _days = List.generate(
    14,
    (i) => _today.add(Duration(days: i - 2)),
  );
  final Map<DateTime, List<Task>> _tasks = {};
  final _scrollController = ScrollController();
  final _daysController = ScrollController(initialScrollOffset: 128.0);
  final _listController = ListController();
  String _query = '';
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _tasks[_today] = sampleTasks();
    _tasks[_today.add(const Duration(days: 1))] =
        sampleTasks().take(4).toList();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _daysController.dispose();
    _listController.dispose();
    super.dispose();
  }

  List<Task> get _visibleTasks {
    final tasks = List.of(_tasks[_selected] ?? const <Task>[])
      ..sort((a, b) => toMinutes(a.start).compareTo(toMinutes(b.start)));
    if (_query.isEmpty) return tasks;
    final q = _query.toLowerCase();
    return tasks
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q))
        .toList();
  }

  void _jumpToNow() {
    final tasks = _visibleTasks;
    if (tasks.isEmpty) return;
    final now = toMinutes(TimeOfDay.now());
    var index = tasks.indexWhere((t) => toMinutes(t.end) > now);
    if (index == -1) index = tasks.length - 1;
    _listController.animateToItem(
      index: index,
      scrollController: _scrollController,
      alignment: 0,
      duration: (distance) => const Duration(milliseconds: 500),
      curve: (distance) => Curves.easeInOut,
    );
  }

  Future<void> _addTask() async {
    final task = await showModalBottomSheet<Task>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kPanel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddTaskSheet(
        color: kTaskColors[(_tasks[_selected]?.length ?? 0) % kTaskColors.length],
      ),
    );
    if (task == null) return;
    setState(() => (_tasks[_selected] ??= []).add(task));
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _visibleTasks;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 18),
            _daySelector(),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: kPanel,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 12, 8),
                      sliver: SliverToBoxAdapter(child: _panelTitle(tasks.length)),
                    ),
                    if (tasks.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'Bu kunga vazifa yo\'q',
                            style: TextStyle(color: kTextGrey, fontSize: 15),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        sliver: SuperSliverList(
                          listController: _listController,
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => TaskRow(task: tasks[index]),
                            childCount: tasks.length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    final title = '${_selected.year} ${kMonths[_selected.month - 1]}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: _searching
                ? TextField(
                    autofocus: true,
                    onChanged: (value) => setState(() => _query = value),
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                    cursorColor: kOrange,
                    decoration: const InputDecoration(
                      hintText: 'Search tasks',
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                  )
                : Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          IconButton(
            onPressed: _addTask,
            icon: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
          IconButton(
            onPressed: () => setState(() {
              _searching = !_searching;
              _query = '';
            }),
            icon: Icon(
              _searching ? Icons.close : Icons.search,
              color: Colors.white,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _daySelector() {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        controller: _daysController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _days.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final day = _days[index];
          final selected = day == _selected;
          return GestureDetector(
            onTap: () => setState(() => _selected = day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 62,
              decoration: BoxDecoration(
                color: selected ? kOrange : kDayCard,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.day}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    kWeekDays[day.weekday - 1],
                    style: const TextStyle(color: kGreyLight, fontSize: 13),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _panelTitle(int count) {
    final isToday = _selected == _today;
    final label = isToday
        ? '$count Tasks today'
        : '$count Tasks · ${_selected.day} ${kMonths[_selected.month - 1]}';
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: kBlack,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (isToday && count > 0)
          TextButton.icon(
            onPressed: _jumpToNow,
            style: TextButton.styleFrom(foregroundColor: kOrange),
            icon: const Icon(Icons.schedule, size: 18),
            label: const Text('Now'),
          ),
      ],
    );
  }
}

class TaskRow extends StatelessWidget {
  const TaskRow({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 7,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              decoration: BoxDecoration(
                color: task.color.card,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: const TextStyle(
                      color: kBlack,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    task.description,
                    style: const TextStyle(
                      color: kTextGrey,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${formatTime(task.start)} – ${formatTime(task.end)}',
                    style: const TextStyle(color: kBlack, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(radius: 3.5, backgroundColor: task.color.dot),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    formatTime(task.start),
                    style: const TextStyle(color: kBlack, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key, required this.color});

  final TaskColor color;

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 10, minute: 0);
  late TaskColor _color = widget.color;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick(bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  void _save() {
    if (_title.text.trim().isEmpty) return;
    if (toMinutes(_end) <= toMinutes(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugash vaqti boshlanishdan keyin bo\'lsin')),
      );
      return;
    }
    Navigator.pop(
      context,
      Task(
        title: _title.text.trim(),
        description: _description.text.trim(),
        start: _start,
        end: _end,
        color: _color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'New task',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pick(true),
                  child: Text('Start: ${formatTime(_start)}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pick(false),
                  child: Text('End: ${formatTime(_end)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final color in kTaskColors)
                GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 36,
                    height: 36,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: color.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == color ? kBlack : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: kOrange,
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Add task'),
          ),
        ],
      ),
    );
  }
}

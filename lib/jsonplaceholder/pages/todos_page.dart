import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../network/api_service.dart';
import '../widgets.dart';

class TodosPage extends StatelessWidget {
  const TodosPage({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final api = context.read<JsonPlaceholderApi>();
    return Scaffold(
      appBar: AppBar(title: const Text('Todos')),
      body: AsyncView<List<Todo>>(
        load: () => api.getTodos(user.id),
        builder: (context, todos) => _TodoList(todos: todos),
      ),
    );
  }
}

class _TodoList extends StatefulWidget {
  const _TodoList({required this.todos});

  final List<Todo> todos;

  @override
  State<_TodoList> createState() => _TodoListState();
}

class _TodoListState extends State<_TodoList> {
  late List<Todo> _todos = widget.todos;

  @override
  void didUpdateWidget(covariant _TodoList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.todos != widget.todos) _todos = widget.todos;
  }

  void _toggle(int index) {
    setState(() {
      _todos = [
        for (var i = 0; i < _todos.length; i++)
          i == index
              ? _todos[i].copyWith(completed: !_todos[i].completed)
              : _todos[i],
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = _todos.where((todo) => todo.completed).length;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Bajarilgan: $done / ${_todos.length}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _todos.length; i++)
          ItemCard(
            leading: CircleBadge(text: '${_todos[i].id}'),
            title: _todos[i].title,
            onTap: () => _toggle(i),
            trailing: Checkbox(
              value: _todos[i].completed,
              activeColor: Colors.teal,
              onChanged: (_) => _toggle(i),
            ),
          ),
      ],
    );
  }
}

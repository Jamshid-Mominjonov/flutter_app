import 'package:flutter/material.dart';

import 'book_storage.dart';
import 'hive_repository.dart';
import 'isar_repository.dart';
import 'models.dart';
import 'secure_storage_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StorageDemoApp());
}

class StorageDemoApp extends StatelessWidget {
  const StorageDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Storage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const StorageHomePage(),
    );
  }
}

class StorageHomePage extends StatefulWidget {
  const StorageHomePage({super.key});

  @override
  State<StorageHomePage> createState() => _StorageHomePageState();
}

class _StorageHomePageState extends State<StorageHomePage> {
  final List<BookStorage> _storages = [
    SecureStorageRepository(),
    HiveRepository(),
    IsarRepository(),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _storages.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Local Storage'),
          bottom: TabBar(
            tabs: [for (final storage in _storages) Tab(text: storage.title)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final storage in _storages)
              StoragePage(key: ValueKey(storage.title), storage: storage),
          ],
        ),
      ),
    );
  }
}

class StoragePage extends StatefulWidget {
  const StoragePage({super.key, required this.storage});

  final BookStorage storage;

  @override
  State<StoragePage> createState() => _StoragePageState();
}

class _StoragePageState extends State<StoragePage>
    with AutomaticKeepAliveClientMixin {
  bool _ready = false;
  String? _error;
  List<Book> _books = [];
  String _objectResult = "Hali o'qilmagan";
  String _listResult = "Hali o'qilmagan";

  BookStorage get _storage => widget.storage;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await _storage.init();
      _books = await _storage.readAll();
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      final books = await _storage.readAll();
      if (mounted) setState(() => _books = books);
    } catch (e) {
      _show('Xatolik: $e');
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _create() async {
    final book = await showDialog<Book>(
      context: context,
      builder: (_) => const BookDialog(),
    );
    if (book == null) return;
    await _run(() => _storage.create(book));
    _show("Create: \"${book.title}\" qo'shildi");
  }

  Future<void> _read(Book book) async {
    final found = await _storage.read(book.id);
    _show('Read: ${found ?? 'topilmadi'}');
  }

  Future<void> _update(Book book) async {
    final updated = await showDialog<Book>(
      context: context,
      builder: (_) => BookDialog(book: book),
    );
    if (updated == null) return;
    await _run(() => _storage.update(updated));
    _show('Update: "${updated.title}" yangilandi');
  }

  Future<void> _delete(Book book) async {
    await _run(() => _storage.delete(book.id));
    _show('Delete: "${book.title}" o\'chirildi');
  }

  Future<void> _saveProfile() async {
    final profile = await showDialog<Profile>(
      context: context,
      builder: (_) => const ProfileDialog(),
    );
    if (profile == null) return;
    await _run(() => _storage.saveProfile(profile));
    _show('Object saqlandi');
  }

  Future<void> _readProfile() async {
    final profile = await _storage.readProfile();
    if (!mounted) return;
    setState(() => _objectResult = profile?.toString() ?? "Object yo'q");
  }

  Future<void> _saveList() async {
    final list = _books.isEmpty ? sampleBooks() : _books;
    await _run(() => _storage.saveBookList(list));
    _show('Object list saqlandi: ${list.length} ta kitob');
  }

  Future<void> _readList() async {
    final list = await _storage.readBookList();
    if (!mounted) return;
    setState(() {
      _listResult = list.isEmpty
          ? "Ro'yxat bo'sh"
          : list.map((book) => '• $book').join('\n');
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '${_storage.title} ishga tushmadi:\n$_error',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (!_ready) return const Center(child: CircularProgressIndicator());
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Section(
          title: 'CRUD — kitoblar',
          action: FilledButton.icon(
            onPressed: _create,
            icon: const Icon(Icons.add),
            label: const Text('Create'),
          ),
          child: _books.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text("Kitoblar yo'q. Create tugmasini bosing."),
                )
              : Column(
                  children: [
                    for (final book in _books)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.menu_book),
                        title: Text(book.title),
                        subtitle: Text('${book.author}, ${book.year}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Read',
                              icon: const Icon(Icons.visibility_outlined),
                              onPressed: () => _read(book),
                            ),
                            IconButton(
                              tooltip: 'Update',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _update(book),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _delete(book),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        _Section(
          title: 'Store / Read Object — Profile',
          action: Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: _saveProfile,
                child: const Text('Store'),
              ),
              FilledButton.tonal(
                onPressed: _readProfile,
                child: const Text('Read'),
              ),
            ],
          ),
          child: Text(_objectResult, style: theme.textTheme.bodyMedium),
        ),
        _Section(
          title: 'Store / Read Object List',
          action: Wrap(
            spacing: 8,
            children: [
              OutlinedButton(onPressed: _saveList, child: const Text('Store')),
              FilledButton.tonal(
                onPressed: _readList,
                child: const Text('Read'),
              ),
            ],
          ),
          child: Text(_listResult, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}

List<Book> sampleBooks() {
  final base = DateTime.now().millisecondsSinceEpoch;
  return [
    Book(
      id: base,
      title: "O'tkan kunlar",
      author: 'Abdulla Qodiriy',
      year: 1926,
    ),
    Book(
      id: base + 1,
      title: 'Sariq devni minib',
      author: "Xudoyberdi To'xtaboyev",
      year: 1968,
    ),
    Book(
      id: base + 2,
      title: 'Clean Code',
      author: 'Robert C. Martin',
      year: 2008,
    ),
  ];
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.action,
    required this.child,
  });

  final String title;
  final Widget action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            action,
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class BookDialog extends StatefulWidget {
  const BookDialog({super.key, this.book});

  final Book? book;

  @override
  State<BookDialog> createState() => _BookDialogState();
}

class _BookDialogState extends State<BookDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.book?.title);
  late final _author = TextEditingController(text: widget.book?.author);
  late final _year = TextEditingController(
    text: widget.book?.year.toString() ?? '${DateTime.now().year}',
  );

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _year.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? "Bo'sh bo'lmasin" : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Book(
        id: widget.book?.id ?? DateTime.now().millisecondsSinceEpoch,
        title: _title.text.trim(),
        author: _author.text.trim(),
        year: int.parse(_year.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.book == null ? 'Yangi kitob' : 'Kitobni tahrirlash'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Nomi'),
              validator: _required,
            ),
            TextFormField(
              controller: _author,
              decoration: const InputDecoration(labelText: 'Muallif'),
              validator: _required,
            ),
            TextFormField(
              controller: _year,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Yil'),
              validator: (value) => int.tryParse((value ?? '').trim()) == null
                  ? 'Yilni raqamda kiriting'
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Bekor qilish'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Saqlash')),
      ],
    );
  }
}

class ProfileDialog extends StatefulWidget {
  const ProfileDialog({super.key});

  @override
  State<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<ProfileDialog> {
  final _name = TextEditingController(text: 'Jamshid');
  final _email = TextEditingController(text: 'jamshid@mail.uz');
  bool _premium = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Profile'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Ism'),
          ),
          TextField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Premium'),
            value: _premium,
            onChanged: (value) => setState(() => _premium = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Bekor qilish'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            Profile(
              name: _name.text.trim(),
              email: _email.text.trim(),
              isPremium: _premium,
            ),
          ),
          child: const Text('Store'),
        ),
      ],
    );
  }
}

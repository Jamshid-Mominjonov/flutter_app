import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'contact.dart';

void main() {
  runApp(const ContactBookApp());
}

class ContactBookApp extends StatelessWidget {
  const ContactBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kontaktlar kitobi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const ContactBookPage(),
    );
  }
}

extension CategoryLabel on ContactCategory {
  String get label => switch (this) {
    ContactCategory.family => 'Oila',
    ContactCategory.friends => "Do'stlar",
    ContactCategory.work => 'Ish',
    ContactCategory.other => 'Boshqa',
  };

  IconData get icon => switch (this) {
    ContactCategory.family => Icons.family_restroom,
    ContactCategory.friends => Icons.people,
    ContactCategory.work => Icons.work,
    ContactCategory.other => Icons.label,
  };

  Color get color => switch (this) {
    ContactCategory.family => Colors.pink,
    ContactCategory.friends => Colors.blue,
    ContactCategory.work => Colors.deepPurple,
    ContactCategory.other => Colors.blueGrey,
  };
}

class ContactBookPage extends StatefulWidget {
  const ContactBookPage({super.key, this.store});

  final ContactStore? store;

  @override
  State<ContactBookPage> createState() => _ContactBookPageState();
}

class _ContactBookPageState extends State<ContactBookPage> {
  late final ContactStore _store = widget.store ?? ContactStore();
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (!_store.loaded) _store.load();
  }

  @override
  void dispose() {
    _search.dispose();
    if (widget.store == null) _store.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    _store.search('');
  }

  void _openEditor([Contact? contact]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContactEditorPage(store: _store, contact: contact),
      ),
    );
  }

  List<Object> _entries(List<Contact> contacts) {
    final entries = <Object>[];
    if (!_store.isFiltering) {
      final favorites = contacts.where((c) => c.favorite).toList();
      if (favorites.isNotEmpty) {
        entries
          ..add('Muhim kontaktlar')
          ..addAll(favorites);
      }
    }
    String? letter;
    for (final contact in contacts) {
      if (contact.firstLetter != letter) {
        letter = contact.firstLetter;
        entries.add(letter);
      }
      entries.add(contact);
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final contacts = _store.visible;
        final entries = _entries(contacts);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Kontaktlar kitobi'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(child: Text('${_store.total} ta')),
              ),
            ],
          ),
          body: !_store.loaded
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: SearchBar(
                        controller: _search,
                        hintText: 'Ism, telefon yoki email',
                        leading: const Icon(Icons.search),
                        elevation: const WidgetStatePropertyAll(0),
                        onChanged: _store.search,
                        trailing: [
                          if (_store.query.isNotEmpty)
                            IconButton(
                              tooltip: 'Tozalash',
                              icon: const Icon(Icons.close),
                              onPressed: _clearSearch,
                            ),
                        ],
                      ),
                    ),
                    _CategoryBar(store: _store),
                    Expanded(
                      child: entries.isEmpty
                          ? _EmptyState(searching: _store.isFiltering)
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 96),
                              itemCount: entries.length,
                              itemBuilder: (context, index) {
                                final entry = entries[index];
                                if (entry is String) {
                                  return _Header(text: entry);
                                }
                                final contact = entry as Contact;
                                return ContactTile(
                                  contact: contact,
                                  query: _store.query,
                                  onTap: () => _openEditor(contact),
                                  onFavorite: () =>
                                      _store.toggleFavorite(contact),
                                );
                              },
                            ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton(
            tooltip: "Kontakt qo'shish",
            onPressed: () => _openEditor(),
            child: const Icon(Icons.person_add),
          ),
        );
      },
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.store});

  final ContactStore store;

  @override
  Widget build(BuildContext context) {
    final noFilter = store.category == null && !store.favoritesOnly;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          ChoiceChip(
            label: Text('Hammasi (${store.total})'),
            selected: noFilter,
            onSelected: (_) => store.showAll(),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            avatar: const Icon(Icons.star, color: Colors.amber),
            label: Text('Muhim (${store.favoriteCount})'),
            selected: store.favoritesOnly,
            onSelected: (_) => store.showFavorites(),
          ),
          for (final category in ContactCategory.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: Icon(category.icon, color: category.color),
              label: Text('${category.label} (${store.countOf(category)})'),
              selected: store.category == category,
              onSelected: (_) => store.showCategory(category),
            ),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outline;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            searching ? Icons.search_off : Icons.contacts,
            size: 64,
            color: color,
          ),
          const SizedBox(height: 12),
          Text(
            searching ? 'Hech narsa topilmadi' : "Kontaktlar yo'q",
            style: TextStyle(color: color, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class HighlightText extends StatelessWidget {
  const HighlightText({
    super.key,
    required this.text,
    required this.query,
    this.style,
  });

  final String text;
  final String query;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final needle = query.trim().toLowerCase();
    final start = needle.isEmpty ? -1 : text.toLowerCase().indexOf(needle);
    final end = start + needle.length;
    if (start < 0 || end > text.length) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: text.substring(start, end),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              backgroundColor: Colors.amber.withValues(alpha: 0.4),
            ),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
    );
  }
}

class ContactTile extends StatelessWidget {
  const ContactTile({
    super.key,
    required this.contact,
    required this.query,
    required this.onTap,
    required this.onFavorite,
  });

  final Contact contact;
  final String query;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final category = contact.category;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: category.color.withValues(alpha: 0.15),
        foregroundColor: category.color,
        child: Text(contact.initials),
      ),
      title: HighlightText(text: contact.name, query: query),
      subtitle: Text('${contact.phone}  •  ${category.label}'),
      trailing: IconButton(
        tooltip: contact.favorite ? 'Muhimdan olish' : 'Muhim deb belgilash',
        onPressed: onFavorite,
        icon: Icon(
          contact.favorite ? Icons.star : Icons.star_border,
          color: contact.favorite ? Colors.amber : null,
        ),
      ),
    );
  }
}

class ContactEditorPage extends StatefulWidget {
  const ContactEditorPage({super.key, required this.store, this.contact});

  final ContactStore store;
  final Contact? contact;

  @override
  State<ContactEditorPage> createState() => _ContactEditorPageState();
}

class _ContactEditorPageState extends State<ContactEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.contact?.name);
  late final _phone = TextEditingController(
    text: widget.contact?.phone ?? '+998 ',
  );
  late final _email = TextEditingController(text: widget.contact?.email);
  late ContactCategory _category =
      widget.contact?.category ?? ContactCategory.friends;
  late bool _favorite = widget.contact?.favorite ?? false;

  bool get _isNew => widget.contact == null;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final contact = Contact(
      id: widget.contact?.id ?? ContactStore.newId(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      category: _category,
      favorite: _favorite,
    );
    if (_isNew) {
      widget.store.add(contact);
    } else {
      widget.store.update(contact);
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final contact = widget.contact!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Kontaktni o'chirish"),
        content: Text("${contact.name} o'chirilsinmi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final store = widget.store;
    final index = store.remove(contact);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text("${contact.name} o'chirildi"),
          action: SnackBarAction(
            label: 'Qaytarish',
            onPressed: () => store.restore(index, contact),
          ),
        ),
      );
    Navigator.pop(context);
  }

  String? _validateName(String? value) {
    return (value ?? '').trim().isEmpty ? 'Ismni kiriting' : null;
  }

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length < 7 ? "Telefon raqam noto'g'ri" : null;
  }

  String? _validateEmail(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
    return valid ? null : "Email noto'g'ri";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Yangi kontakt' : 'Kontaktni tahrirlash'),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: "O'chirish",
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: _category.color.withValues(alpha: 0.15),
                foregroundColor: _category.color,
                child: Icon(_category.icon, size: 36),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              autofocus: _isNew,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Ism',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: _validateName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()-]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Telefon',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              validator: _validatePhone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email (ixtiyoriy)',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              validator: _validateEmail,
            ),
            const SizedBox(height: 24),
            Text('Kategoriya', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in ContactCategory.values)
                  ChoiceChip(
                    avatar: Icon(category.icon, color: category.color),
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                _favorite ? Icons.star : Icons.star_border,
                color: _favorite ? Colors.amber : null,
              ),
              title: const Text('Muhim kontakt'),
              subtitle: const Text("Ro'yxat boshida ko'rsatiladi"),
              value: _favorite,
              onChanged: (value) => setState(() => _favorite = value),
            ),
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

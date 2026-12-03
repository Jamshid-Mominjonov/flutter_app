import 'package:flutter/material.dart';

void main() {
  runApp(const SelectMembersApp());
}

const Color kBlue = Color(0xFF1E6FFF);
const Color kTextDark = Color(0xFF1F2430);

ThemeData selectMembersTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kBlue),
  );
}

class SelectMembersApp extends StatelessWidget {
  const SelectMembersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Select members',
      debugShowCheckedModeBanner: false,
      theme: selectMembersTheme(),
      home: const SelectMembersScreen(),
    );
  }
}

class Member {
  const Member(this.name, this.color);

  final String name;
  final Color color;
}

const List<Member> kMembers = [
  Member('Robert Johnson', Color(0xFFF8BBD0)),
  Member('Emily Davis', Color(0xFFDADADA)),
  Member('Michael Thompson', Color(0xFFC8F2C9)),
  Member('Olivia Martinez', Color(0xFFC9CDF5)),
  Member('William Brown', Color(0xFFF2D46B)),
];

class SelectMembersScreen extends StatefulWidget {
  const SelectMembersScreen({super.key});

  @override
  State<SelectMembersScreen> createState() => _SelectMembersScreenState();
}

class _SelectMembersScreenState extends State<SelectMembersScreen> {
  final List<Member> _selected = [];

  @override
  Widget build(BuildContext context) {
    final available = kMembers.where((m) => !_selected.contains(m)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Select members')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<Member>(
                key: ValueKey(_selected.length),
                hint: const Text(
                  'Select members',
                  style: TextStyle(color: kTextDark, fontSize: 15),
                ),
                icon: const Icon(Icons.arrow_drop_down, color: Colors.black54),
                isExpanded: true,
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(6),
                elevation: 4,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFFBFC5D2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: kBlue, width: 1.5),
                  ),
                ),
                items: available
                    .map(
                      (member) => DropdownMenuItem(
                        value: member,
                        child: Row(
                          children: [
                            CircleAvatar(radius: 9, backgroundColor: member.color),
                            const SizedBox(width: 12),
                            Text(
                              member.name,
                              style: const TextStyle(
                                color: kTextDark,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: available.isEmpty
                    ? null
                    : (member) {
                        if (member != null) {
                          setState(() => _selected.add(member));
                        }
                      },
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selected
                  .map(
                    (member) => InputChip(
                      avatar: CircleAvatar(backgroundColor: member.color),
                      label: Text(member.name),
                      onDeleted: () => setState(() => _selected.remove(member)),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

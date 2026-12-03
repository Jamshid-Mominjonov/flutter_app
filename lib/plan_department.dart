import 'package:flutter/material.dart';

void main() {
  runApp(const PlanDepartmentApp());
}

const Color kIndigo = Color(0xFF4339F2);
const Color kGreenCheck = Color(0xFF22C55E);
const Color kTextDark = Color(0xFF1F2937);
const Color kTextGrey = Color(0xFF6B7280);
const Color kBorder = Color(0xFFE5E7EB);

ThemeData planTheme() {
  return ThemeData(
    scaffoldBackgroundColor: const Color(0xFFE9EAF0),
    colorScheme: ColorScheme.fromSeed(seedColor: kIndigo),
  );
}

class PlanDepartmentApp extends StatelessWidget {
  const PlanDepartmentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pro Plan',
      debugShowCheckedModeBanner: false,
      theme: planTheme(),
      home: const PlanDepartmentScreen(),
    );
  }
}

class Department {
  const Department(this.name, this.location, this.color, this.lightColor);

  final String name;
  final String location;
  final Color color;
  final Color lightColor;
}

const List<Department> kDepartments = [
  Department(
    'Trucville Pvt Ltd.',
    'California',
    Color(0xFF3DAA6B),
    Color(0xFF8FD9A8),
  ),
  Department(
    'Maxin Logistics',
    'Singapore',
    Color(0xFFC86DD7),
    Color(0xFFEBB6F3),
  ),
  Department(
    'Trucko Corp.',
    'India',
    Color(0xFFD9584A),
    Color(0xFFF2A398),
  ),
];

class PlanDepartmentScreen extends StatefulWidget {
  const PlanDepartmentScreen({super.key});

  @override
  State<PlanDepartmentScreen> createState() => _PlanDepartmentScreenState();
}

class _PlanDepartmentScreenState extends State<PlanDepartmentScreen> {
  Department? _selected = kDepartments[1];
  String _query = '';

  void _subscribe() {
    final text = _selected == null
        ? 'Avval bo\'limni tanlang'
        : 'Pro Plan: ${_selected!.name} uchun obuna bo\'lindi';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final filtered = kDepartments
        .where((d) => d.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _card(child: _planContent()),
            const SizedBox(height: 24),
            _card(child: _departmentContent(filtered)),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _planContent() {
    const features = [
      'Everything included in the Basic plan +',
      'Logistics assistant',
      'Unlimited miles per truck in a month',
      '24 / 7 help and support',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: AssetImage('assets/images/truck.jpg'),
            ),
            SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pro Plan',
                  style: TextStyle(color: kIndigo, fontSize: 18),
                ),
                SizedBox(height: 2),
                Text(
                  '\$240 / truck',
                  style: TextStyle(
                    color: kTextDark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Better suited for large companies',
          style: TextStyle(
            color: kTextDark,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        for (final feature in features)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: kGreenCheck, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    feature,
                    style: const TextStyle(color: kTextGrey, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: _subscribe,
            style: FilledButton.styleFrom(
              backgroundColor: kIndigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text('Subscribe'),
          ),
        ),
      ],
    );
  }

  Widget _departmentContent(List<Department> filtered) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose Department',
          style: TextStyle(
            color: kTextDark,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search for a department',
            hintStyle: const TextStyle(color: kTextGrey, fontSize: 14),
            prefixIcon: const Icon(Icons.search, size: 20, color: kTextDark),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: kBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: kIndigo),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text('Hech narsa topilmadi',
                  style: TextStyle(color: kTextGrey)),
            ),
          ),
        for (final dept in filtered) _departmentTile(dept),
      ],
    );
  }

  Widget _departmentTile(Department dept) {
    final selected = dept == _selected;
    return GestureDetector(
      onTap: () => setState(() => _selected = dept),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? kIndigo : Colors.transparent,
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            _radio(selected),
            const SizedBox(width: 14),
            _logo(dept),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dept.name,
                    style: const TextStyle(
                      color: kTextDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dept.location,
                    style: const TextStyle(color: kTextGrey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _radio(bool selected) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? kIndigo : Colors.white,
        border: Border.all(color: selected ? kIndigo : const Color(0xFFD1D5DB)),
      ),
      child: selected
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
    );
  }

  Widget _logo(Department dept) {
    return ClipOval(
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          children: [
            Container(color: dept.color),
            Positioned(
              right: 0,
              bottom: 0,
              width: 22,
              height: 22,
              child: Container(color: dept.lightColor),
            ),
          ],
        ),
      ),
    );
  }
}

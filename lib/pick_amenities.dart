import 'package:flutter/material.dart';

void main() {
  runApp(const PickAmenitiesApp());
}

const Color kBlue = Color(0xFF1F5FE0);

ThemeData amenitiesTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kBlue),
  );
}

class PickAmenitiesApp extends StatelessWidget {
  const PickAmenitiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pick Amenities',
      debugShowCheckedModeBanner: false,
      theme: amenitiesTheme(),
      home: const PickAmenitiesScreen(),
    );
  }
}

const List<String> kAmenities = [
  'Free airport shuttle',
  'Purchase Setproduct UI kits',
  'Breakfast included',
  'Spa',
  'Pool',
];

class PickAmenitiesScreen extends StatefulWidget {
  const PickAmenitiesScreen({super.key});

  @override
  State<PickAmenitiesScreen> createState() => _PickAmenitiesScreenState();
}

class _PickAmenitiesScreenState extends State<PickAmenitiesScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filters Dropdown')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownMenu<String>(
              expandedInsets: EdgeInsets.zero,
              label: const Text('Pick Amenities'),
              hintText: 'Filters Dropdown',
              trailingIcon: const Icon(Icons.arrow_drop_down),
              selectedTrailingIcon: const Icon(Icons.arrow_drop_up),
              inputDecorationTheme: InputDecorationTheme(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: kBlue, width: 1.5),
                ),
              ),
              menuStyle: MenuStyle(
                backgroundColor:
                    const WidgetStatePropertyAll(Color(0xFFF7F9FC)),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              onSelected: (value) => setState(() => _selected = value),
              dropdownMenuEntries: kAmenities
                  .map(
                    (amenity) => DropdownMenuEntry(
                      value: amenity,
                      label: amenity,
                      style: MenuItemButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        textStyle: const TextStyle(fontSize: 15),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            Text(
              _selected == null ? 'Hali tanlanmagan' : 'Tanlandi: $_selected',
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

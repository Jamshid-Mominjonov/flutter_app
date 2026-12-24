import 'package:flutter/material.dart';

const habitIcons = <IconData>[
  Icons.water_drop,
  Icons.directions_run,
  Icons.menu_book,
  Icons.self_improvement,
  Icons.bedtime,
  Icons.restaurant,
  Icons.code,
  Icons.fitness_center,
  Icons.language,
  Icons.savings,
];

const habitColors = <Color>[
  Colors.green,
  Colors.blue,
  Colors.orange,
  Colors.purple,
  Colors.pink,
  Colors.teal,
  Colors.indigo,
  Colors.red,
];

IconData habitIcon(int index) => habitIcons[index % habitIcons.length];

Color habitColor(int index) => habitColors[index % habitColors.length];

const weekdayNames = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];

const monthNames = [
  'yanvar',
  'fevral',
  'mart',
  'aprel',
  'may',
  'iyun',
  'iyul',
  'avgust',
  'sentabr',
  'oktabr',
  'noyabr',
  'dekabr',
];

String weekdayName(DateTime day) => weekdayNames[day.weekday - 1];

String formatDay(DateTime day) => '${day.day}-${monthNames[day.month - 1]}';

String percent(double value) => '${(value * 100).round()}%';

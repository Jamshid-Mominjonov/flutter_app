import 'package:flutter/material.dart';

void main() {
  runApp(const TwitterDrawerApp());
}

const Color kTwitterBlue = Color(0xFF1D9BF0);
const Color kTextBlack = Color(0xFF0F1419);
const Color kTextGrey = Color(0xFF536471);
const Color kDividerGrey = Color(0xFFEFF3F4);

ThemeData twitterTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kTwitterBlue),
    dividerColor: Colors.transparent,
  );
}

class TwitterDrawerApp extends StatelessWidget {
  const TwitterDrawerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Twitter Drawer',
      debugShowCheckedModeBanner: false,
      theme: twitterTheme(),
      home: const TwitterHomeScreen(),
    );
  }
}

class TwitterHomeScreen extends StatelessWidget {
  const TwitterHomeScreen({super.key});

  static const List<Color> _avatarColors = [
    Color(0xFFE57373),
    Color(0xFF64B5F6),
    Color(0xFF81C784),
    Color(0xFFFFB74D),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: kTextBlack,
        elevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Open navigation menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage('assets/images/vera.jpg'),
            ),
          ),
        ),
        title: const Icon(Icons.flutter_dash, color: kTwitterBlue, size: 30),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: kDividerGrey),
        ),
      ),
      drawer: const TwitterDrawer(),
      body: ListView.separated(
        itemCount: 8,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, color: kDividerGrey),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _avatarColors[index % _avatarColors.length],
                child: const Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User ${index + 1}',
                      style: const TextStyle(
                        color: kTextBlack,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Flutter bilan yangi ilova yozyapman 🚀',
                      style: TextStyle(color: kTextBlack, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TwitterDrawer extends StatelessWidget {
  const TwitterDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(),
      width: MediaQuery.of(context).size.width * 0.82,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            _profileHeader(),
            const SizedBox(height: 18),
            _menuItem(
              context,
              'Twitter Blue',
              icon: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: kTwitterBlue,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(
                  Icons.flutter_dash,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            _menuItem(
              context,
              'Topics',
              icon: const Icon(Icons.chat_bubble_outline, color: kTextBlack),
            ),
            _menuItem(
              context,
              'Bookmarks',
              icon: const Icon(Icons.bookmark_border, color: kTextBlack),
            ),
            _menuItem(
              context,
              'Lists',
              icon: const Icon(Icons.article_outlined, color: kTextBlack),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1, thickness: 1, color: kDividerGrey),
            ),
            _section(
              context,
              'Creator Studio',
              initiallyExpanded: true,
              children: [
                _subItem(context, 'Moments', Icons.bolt_outlined),
              ],
            ),
            _section(
              context,
              'Professional Tools',
              children: [
                _subItem(context, 'Twitter for Professionals', Icons.rocket_launch_outlined),
                _subItem(context, 'Twitter Ads', Icons.ads_click),
              ],
            ),
            _section(
              context,
              'Settings and Support',
              children: [
                _subItem(context, 'Settings and privacy', Icons.settings_outlined),
                _subItem(context, 'Help Center', Icons.help_outline),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage('assets/images/vera.jpg'),
            ),
            const Spacer(),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: kTextBlack, width: 1.5),
              ),
              child: const Icon(Icons.more_horiz, size: 18, color: kTextBlack),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Vera',
          style: TextStyle(
            color: kTextBlack,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          '@veracordeiro20 · Profile',
          style: TextStyle(color: kTextGrey, fontSize: 14),
        ),
        const SizedBox(height: 12),
        RichText(
          text: const TextSpan(
            style: TextStyle(color: kTextGrey, fontSize: 14),
            children: [
              TextSpan(
                text: '250',
                style: TextStyle(color: kTextBlack, fontWeight: FontWeight.w600),
              ),
              TextSpan(text: ' Following   '),
              TextSpan(
                text: '15K',
                style: TextStyle(color: kTextBlack, fontWeight: FontWeight.w600),
              ),
              TextSpan(text: ' Followers'),
            ],
          ),
        ),
      ],
    );
  }

  void _showTapped(BuildContext context, String title) {
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$title ochildi')));
  }

  Widget _menuItem(BuildContext context, String title, {required Widget icon}) {
    return InkWell(
      onTap: () => _showTapped(context, title),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(width: 24, child: Center(child: icon)),
            const SizedBox(width: 20),
            Text(
              title,
              style: const TextStyle(
                color: kTextBlack,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(
    BuildContext context,
    String title, {
    required List<Widget> children,
    bool initiallyExpanded = false,
  }) {
    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      shape: const Border(),
      collapsedShape: const Border(),
      iconColor: kTwitterBlue,
      collapsedIconColor: kTextBlack,
      title: Text(
        title,
        style: const TextStyle(
          color: kTextBlack,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      children: children,
    );
  }

  Widget _subItem(BuildContext context, String title, IconData icon) {
    return InkWell(
      onTap: () => _showTapped(context, title),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: kTextBlack),
            const SizedBox(width: 20),
            Text(
              title,
              style: const TextStyle(color: kTextBlack, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

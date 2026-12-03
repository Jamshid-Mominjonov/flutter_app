import 'package:flutter/material.dart';

void main() {
  runApp(const ContrastApp());
}

const Color kBlack = Color(0xFF111111);
const Color kRed = Color(0xFFF5475C);
const Color kCyan = Color(0xFFDDFBFD);
const Color kGreen = Color(0xFFE9FDD8);
const Color kPink = Color(0xFFFDE7E7);
const Color kPurple = Color(0xFFD9D8FC);
const Color kYellow = Color(0xFFFDF6C3);

ThemeData contrastTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kRed),
  );
}

class ContrastApp extends StatelessWidget {
  const ContrastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contrast',
      debugShowCheckedModeBanner: false,
      theme: contrastTheme(),
      home: const ContrastScreen(),
    );
  }
}

class Feature {
  const Feature(this.title, this.icon, this.color);

  final String title;
  final IconData icon;
  final Color color;
}

const List<Feature> kFeatures = [
  Feature('Branded emails', Icons.mark_email_read_outlined, kCyan),
  Feature('Brand kit', Icons.category_outlined, kGreen),
  Feature('Q&A', Icons.question_answer_outlined, kCyan),
  Feature('Automated\nreminders', Icons.alarm_on_outlined, kPink),
  Feature('Viewer\nengagement', Icons.bar_chart_outlined, kPink),
  Feature('CRM integrations', Icons.hub_outlined, kPurple),
  Feature('Polls', Icons.ballot_outlined, kYellow),
  Feature('Analytics', Icons.pie_chart_outline, kCyan),
];

class ContrastScreen extends StatelessWidget {
  const ContrastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 24,
        title: const ContrastLogo(),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.menu, color: kBlack, size: 30),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        children: const [
          HeroSection(),
          StorySection(),
          FeaturesSection(),
        ],
      ),
    );
  }
}

class ContrastLogo extends StatelessWidget {
  const ContrastLogo({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: kBlack,
      fontSize: 24,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
    );
    return RichText(
      text: const TextSpan(
        style: style,
        children: [
          TextSpan(text: 'c'),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(Icons.contrast, size: 20, color: kBlack),
          ),
          TextSpan(text: 'ntrast'),
        ],
      ),
    );
  }
}

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/contrast_hero.png',
              width: double.infinity,
              fit: BoxFit.fitWidth,
              filterQuality: FilterQuality.medium,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Engage your\naudience,\nuntil the end',
            style: TextStyle(
              color: kBlack,
              fontSize: 38,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Meet the new way to run webinars. Fun, engaging and '
            'authentically you.',
            style: TextStyle(color: kBlack, fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: kBlack,
                side: const BorderSide(color: kBlack, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Book a Demo', style: TextStyle(fontSize: 15)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: kRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Start for free', style: TextStyle(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

class StorySection extends StatelessWidget {
  const StorySection({super.key});

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      color: kBlack,
      fontSize: 26,
      fontWeight: FontWeight.w600,
      height: 1.5,
    );
    return Container(
      color: kCyan,
      padding: const EdgeInsets.fromLTRB(24, 56, 24, 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kBlack, width: 1.5),
              boxShadow: const [
                BoxShadow(color: kBlack, offset: Offset(3, 3)),
              ],
            ),
            child: const Text(
              'OUR STORY',
              style: TextStyle(
                color: kBlack,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 120),
          const Text(
            'The way we\ncreate and consume',
            textAlign: TextAlign.center,
            style: textStyle,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: kRed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('video', style: textStyle),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.videocam_outlined, color: kBlack, size: 34),
            ],
          ),
          const Text(
            'has changed a lot',
            textAlign: TextAlign.center,
            style: textStyle,
          ),
          const SizedBox(height: 120),
          Container(
            width: 50,
            height: 4,
            decoration: BoxDecoration(
              color: kRed,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class FeaturesSection extends StatelessWidget {
  const FeaturesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
      child: Column(
        children: [
          const Text(
            'More? Oh yes.\nWe\'ve got the boring\nbasics too.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: kBlack,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Everything you\'d expect. A to Z. Whether you\'re an expert '
            'or just getting started.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kBlack, fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 28),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kFeatures.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, index) =>
                FeatureCard(feature: kFeatures[index]),
          ),
        ],
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  const FeatureCard({super.key, required this.feature});

  final Feature feature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: feature.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBlack, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(feature.icon, color: kBlack, size: 30),
          const Spacer(),
          Text(
            feature.title,
            style: const TextStyle(color: kBlack, fontSize: 13, height: 1.2),
          ),
        ],
      ),
    );
  }
}

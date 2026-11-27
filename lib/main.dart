import 'package:flutter/material.dart';
import 'pages/home.dart';
import 'theme.dart';

void main() => runApp(const WeddingPlannerApp());

class WeddingPlannerApp extends StatelessWidget {
  const WeddingPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wedding Planner',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const HomePage(),
    );
  }
}

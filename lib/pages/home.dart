import 'package:flutter/material.dart';

import '../models/wedding_plan.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'details.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final plan = WeddingPlan();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wedding Planner')),
      body: PlannerBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 2.55,
                child: Image.asset(
                  'assets/wedding_reception.jpg',
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, 0.55),
                  semanticLabel: 'Candlelit wedding reception with flowers',
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Welcome to Wedding Planner',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Plan your wedding, compare service packages, and keep your budget in view.',
              style:
                  TextStyle(fontSize: 16, color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Start Planning',
              cream: true,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailsPage(plan: plan)),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Developed by Hussein Hraibi & Layal Abdul Khalek',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 4),
            const Text(
              'CSCI410 | Lebanese International University',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

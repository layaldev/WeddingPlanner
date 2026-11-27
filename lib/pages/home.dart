import 'package:flutter/material.dart';
import '../models/wedding_plan.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'details.dart';
import 'summary.dart';

/// Page 1: welcome screen with two buttons.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // In-memory data shared by all pages (no database).
  final WeddingPlan plan = WeddingPlan();

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wedding Planner')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              height: 190,
              decoration: BoxDecoration(
                color: AppColors.header,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border,
                          size: 52, color: AppColors.gold),
                      SizedBox(width: 14),
                      Icon(Icons.favorite_border,
                          size: 52, color: AppColors.gold),
                    ],
                  ),
                  SizedBox(height: 14),
                  Text('Plan your big day',
                      style: TextStyle(color: AppColors.muted, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Welcome to Wedding Planner',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Organize your wedding details and calculate your budget in one place.',
              style: TextStyle(fontSize: 15, color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Start Planning',
              cream: true,
              onPressed: () => _open(DetailsPage(plan: plan)),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'View Wedding Summary',
              onPressed: () => _open(SummaryPage(plan: plan)),
            ),
          ],
        ),
      ),
    );
  }
}

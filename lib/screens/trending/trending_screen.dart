import 'package:flutter/material.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class TrendingScreen extends StatelessWidget {
  const TrendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Trending',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Coming soon',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              ),
              const Expanded(
                child: EmptyState(
                  icon: Icons.trending_up,
                  title: 'Trending items coming in v2',
                  subtitle:
                      'For now, paste a Shein or Amazon link on the Home tab to place an order.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class TrendingScreen extends ConsumerWidget {
  const TrendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.trending,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.trendingComingSoon,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              ),
              Expanded(
                child: EmptyState(
                  icon: Icons.trending_up,
                  title: l10n.trendingV2Title,
                  subtitle: l10n.trendingV2Subtitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

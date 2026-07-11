import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/utils/link_utils.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _linkController = TextEditingController();
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null) {
      setState(() => _linkController.text = normalizeProductLinkInput(data!.text!));
    }
  }

  bool _isValidLink(String link) {
    return isSupportedProductLink(link);
  }

  void _submit() {
    final link = normalizeProductLinkInput(_linkController.text);
    if (link != _linkController.text) {
      _linkController.text = link;
    }
    if (!_isValidLink(link)) {
      setState(() => _error = 'Only Shein and Amazon links are supported for now.');
      return;
    }
    setState(() => _error = null);
    _showBatchDialog(link);
  }

  void _showBatchDialog(String link) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _BatchDialog(
        onSingle: () {
          Navigator.pop(ctx);
          _createSingleOrder(link);
        },
        onMultiple: () {
          Navigator.pop(ctx);
          context.push('/multi-order?link=${Uri.encodeComponent(link)}');
        },
      ),
    );
  }

  Future<void> _createSingleOrder(String link) async {
    setState(() => _isSubmitting = true);
    try {
      final order = await ref.read(orderRepositoryProvider).createOrder(link);
      for (final filter in OrderFilter.values) {
        ref.invalidate(ordersProvider(filter));
      }
      if (mounted) {
        context.push('/orders/${order.id}/confirm');
        _linkController.clear();
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(publicSettingsProvider);
    final hasLink = _linkController.text.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                const BrandLogoMark(),
                const SizedBox(width: 10),
                const Text(
                  'SUUQSADE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 28),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                  height: 1.2,
                ),
                children: [
                  TextSpan(text: 'Shop the world,\n'),
                  TextSpan(
                    text: 'delivered to you.',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Paste any Shein or Amazon link to get a quote.',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _linkController,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                hintText: 'Paste your Shein or Amazon link here',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.content_paste_outlined, size: 20),
                  onPressed: _paste,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              ErrorBanner(message: _error!),
            ],
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Submit Order',
              isLoading: _isSubmitting,
              onPressed: hasLink && !_isSubmitting ? _submit : null,
            ),
            const SizedBox(height: 24),
            Text(
              'WE DELIVER FROM',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade400,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _PlatformChip(label: 'Shein', color: const Color(0xFF111827)),
                const SizedBox(width: 8),
                _PlatformChip(label: 'Amazon', color: const Color(0xFFFF9900)),
              ],
            ),
            if (!hasLink) ...[
              const SizedBox(height: 40),
              EmptyState(
                icon: Icons.shopping_bag_outlined,
                title: 'Paste your first link to get started',
                subtitle: settings.maybeWhen(
                  data: (s) =>
                      'You\'ll get a quote within ${s.quoteResponseHours} hours.',
                  orElse: () => 'You\'ll get a quote within 24 hours.',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlatformChip extends StatelessWidget {
  const _PlatformChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF0F0F0)),
        ),
        child: Column(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BatchDialog extends StatelessWidget {
  const _BatchDialog({required this.onSingle, required this.onMultiple});

  final VoidCallback onSingle;
  final VoidCallback onMultiple;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 80),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.shopping_bag_outlined, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          const Text(
            'Is this your only order?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'You can submit multiple links together and we\'ll track them as a batch.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Yes, just this one', onPressed: onSingle),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onMultiple, child: const Text('No, I have more links')),
        ],
      ),
    );
  }
}

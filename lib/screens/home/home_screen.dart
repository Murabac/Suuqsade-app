import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/l10n/app_localizations.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/utils/link_utils.dart';
import 'package:suuqsade/utils/product_link_launcher.dart';
import 'package:suuqsade/widgets/common_widgets.dart';
import 'package:suuqsade/widgets/product_variant_sheet.dart';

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
    final l10n = ref.read(appLocalizationsProvider);
    final link = normalizeProductLinkInput(_linkController.text);
    if (link != _linkController.text) {
      _linkController.text = link;
    }
    if (!_isValidLink(link)) {
      setState(() => _error = l10n.onlySheinAmazon);
      return;
    }
    setState(() => _error = null);
    _showBatchDialog(link);
  }

  void _showBatchDialog(String link) {
    final l10n = ref.read(appLocalizationsProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _BatchDialog(
        l10n: l10n,
        onSingle: () async {
          Navigator.pop(ctx);
          await _createSingleOrder(link);
        },
        onMultiple: () {
          Navigator.pop(ctx);
          context.push('/multi-order?link=${Uri.encodeComponent(link)}');
        },
      ),
    );
  }

  Future<void> _createSingleOrder(String link) async {
    final l10n = ref.read(appLocalizationsProvider);
    final variant = await showProductVariantSheet(context: context, l10n: l10n);
    if (variant == null || !mounted) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final order = await ref.read(orderRepositoryProvider).createOrder(
            link,
            productNote: variant.toProductNoteOrNull(),
          );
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

  Future<void> _openSheinStore() async {
    final opened = await openSheinStore();
    if (!opened && mounted) {
      final l10n = ref.read(appLocalizationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldNotOpenLink)),
      );
    }
  }

  Future<void> _openAmazonStore() async {
    final opened = await openAmazonStore();
    if (!opened && mounted) {
      final l10n = ref.read(appLocalizationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldNotOpenLink)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);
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
                BrandWordmark(height: 22),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 28),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                  height: 1.2,
                ),
                children: [
                  TextSpan(text: l10n.homeHeadline1),
                  TextSpan(
                    text: l10n.homeHeadline2,
                    style: const TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.homeSubtitle,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _linkController,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                hintText: l10n.pasteLinkHint,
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
              label: l10n.submitOrder,
              isLoading: _isSubmitting,
              onPressed: hasLink && !_isSubmitting ? _submit : null,
            ),
            const SizedBox(height: 24),
            Text(
              l10n.weDeliverFrom,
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
                _PlatformChip(
                  assetPath: 'brand-assets/SHEIN LOGO.png',
                  label: 'Shein',
                  onTap: _openSheinStore,
                ),
                const SizedBox(width: 8),
                _PlatformChip(
                  assetPath: 'brand-assets/AMAZON LOGO.jpg',
                  label: 'Amazon',
                  onTap: _openAmazonStore,
                ),
              ],
            ),
            if (!hasLink) ...[
              const SizedBox(height: 40),
              EmptyState(
                icon: Icons.shopping_bag_outlined,
                title: l10n.pasteFirstLink,
                subtitle: settings.maybeWhen(
                  data: (s) => l10n.quoteWithinHours(s.quoteResponseHours),
                  orElse: () => l10n.quoteWithinHours('24'),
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
  const _PlatformChip({
    required this.assetPath,
    required this.label,
    required this.onTap,
  });

  final String assetPath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF0F0F0)),
          ),
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BatchDialog extends StatelessWidget {
  const _BatchDialog({
    required this.l10n,
    required this.onSingle,
    required this.onMultiple,
  });

  final AppLocalizations l10n;
  final Future<void> Function() onSingle;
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
          Text(
            l10n.batchOnlyOrder,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.batchMultipleHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: l10n.yesJustOne,
            onPressed: () async => onSingle(),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onMultiple, child: Text(l10n.noMoreLinks)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/models/product_variant.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/utils/link_utils.dart';
import 'package:suuqsade/widgets/common_widgets.dart';
import 'package:suuqsade/widgets/product_variant_sheet.dart';

class _OrderDraftItem {
  _OrderDraftItem({required this.link, required this.variant});

  final String link;
  ProductVariant variant;
}

class MultiOrderScreen extends ConsumerStatefulWidget {
  const MultiOrderScreen({super.key, this.initialLink});

  final String? initialLink;

  @override
  ConsumerState<MultiOrderScreen> createState() => _MultiOrderScreenState();
}

class _MultiOrderScreenState extends ConsumerState<MultiOrderScreen> {
  final _items = <_OrderDraftItem>[];
  final _inputController = TextEditingController();
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialLink != null && widget.initialLink!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _addInitialLink());
    }
  }

  Future<void> _addInitialLink() async {
    final l10n = ref.read(appLocalizationsProvider);
    final link = normalizeProductLinkInput(widget.initialLink!);
    if (!isSupportedProductLink(link)) {
      return;
    }

    final variant = await showProductVariantSheet(context: context, l10n: l10n);
    if (variant != null && mounted) {
      setState(() => _items.add(_OrderDraftItem(link: link, variant: variant)));
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null) {
      setState(() => _inputController.text = normalizeProductLinkInput(data!.text!));
    }
  }

  Future<void> _addLink() async {
    final l10n = ref.read(appLocalizationsProvider);
    final link = normalizeProductLinkInput(_inputController.text);
    if (!isSupportedProductLink(link)) {
      setState(() => _error = l10n.onlySheinAmazon);
      return;
    }

    final variant = await showProductVariantSheet(context: context, l10n: l10n);
    if (variant == null || !mounted) {
      return;
    }

    setState(() {
      _items.add(_OrderDraftItem(link: link, variant: variant));
      _inputController.clear();
      _error = null;
    });
  }

  Future<void> _editVariant(int index) async {
    final l10n = ref.read(appLocalizationsProvider);
    final updated = await showProductVariantSheet(
      context: context,
      l10n: l10n,
      initial: _items[index].variant,
    );
    if (updated != null && mounted) {
      setState(() => _items[index].variant = updated);
    }
  }

  Future<void> _submitAll() async {
    if (_items.isEmpty) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await ref.read(orderRepositoryProvider).createBatch(
            _items.map((item) => item.link).toList(),
            notes: _items.map((item) => item.variant.toProductNoteOrNull()).toList(),
          );
      for (final filter in OrderFilter.values) {
        ref.invalidate(ordersProvider(filter));
      }
      if (mounted) context.go('/my-orders');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.batchTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Text(
                  l10n.batchItemsAdded(_items.length),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.batchOrderLabel,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _items.length + 1,
              itemBuilder: (context, index) {
                if (index == _items.length) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        l10n.addAnotherLink,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _inputController,
                              decoration: InputDecoration(
                                hintText: l10n.addLinkHint,
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.content_paste_outlined, size: 18),
                                  onPressed: _paste,
                                ),
                                isDense: true,
                              ),
                              onSubmitted: (_) => _addLink(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: _inputController.text.trim().isEmpty ? null : _addLink,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            child: Text(l10n.addButton),
                          ),
                        ],
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        ErrorBanner(message: _error!),
                      ],
                    ],
                  );
                }

                final item = _items[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFF0F0F0)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.link,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => setState(() => _items.removeAt(index)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      VariantSummaryChip(
                        variant: item.variant,
                        l10n: l10n,
                        onEdit: () => _editVariant(index),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: PrimaryButton(
              label: l10n.submitAllOrders(_items.length),
              isLoading: _isSubmitting,
              onPressed: _items.isEmpty || _isSubmitting ? null : _submitAll,
            ),
          ),
        ],
      ),
    );
  }
}

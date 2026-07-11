import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/l10n/app_localizations.dart';
import 'package:suuqsade/models/order.dart';
import 'package:suuqsade/models/product_variant.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/utils/product_link_launcher.dart';
import 'package:suuqsade/widgets/product_variant_sheet.dart';

class ProductDetailSection extends ConsumerStatefulWidget {
  const ProductDetailSection({
    super.key,
    required this.order,
    required this.l10n,
  });

  final Order order;
  final AppLocalizations l10n;

  @override
  ConsumerState<ProductDetailSection> createState() => _ProductDetailSectionState();
}

class _ProductDetailSectionState extends ConsumerState<ProductDetailSection> {
  final PageController _pageController = PageController();
  int _currentImage = 0;
  bool _isSavingVariant = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _editVariant() async {
    final order = widget.order;
    if (!order.canEditVariant || _isSavingVariant) {
      return;
    }

    final updated = await showProductVariantSheet(
      context: context,
      l10n: widget.l10n,
      initial: ProductVariant.fromProductNote(order.productNote),
    );
    if (updated == null || !mounted) {
      return;
    }

    setState(() => _isSavingVariant = true);
    try {
      await ref.read(orderRepositoryProvider).updateProductNote(
            order.id,
            productNote: updated.toProductNoteOrNull(),
          );
      // ignore: unused_result
      ref.refresh(orderDetailProvider(order.id));
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingVariant = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final l10n = widget.l10n;
    final images = order.productImages;
    final isLoading = order.isProductMetadataLoading;
    final title = order.productTitle?.trim();
    final linkLabel = _linkLabel(l10n, order);
    final variant = ProductVariant.fromProductNote(order.productNote);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFF0F0F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.productDetails,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const _ImageLoadingPlaceholder()
          else if (images.isNotEmpty)
            _ImageCarousel(
              images: images,
              pageController: _pageController,
              currentIndex: _currentImage,
              onPageChanged: (index) => setState(() => _currentImage = index),
            )
          else
            const _ImageLoadingPlaceholder(showSpinner: false),
          if (title != null && title.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
          if (order.productDescription != null &&
              order.productDescription!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              order.productDescription!,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
            ),
          ],
          const SizedBox(height: 12),
          VariantSummaryChip(
            variant: variant,
            l10n: l10n,
            onEdit: order.canEditVariant && !_isSavingVariant ? _editVariant : null,
          ),
          if (_isSavingVariant) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(minHeight: 2),
          ],
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () async {
              final opened = await openProductLink(order.productLink);
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.couldNotOpenLink)),
                );
              }
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(linkLabel),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  String _linkLabel(AppLocalizations l10n, Order order) {
    final platform = order.productPlatform?.toLowerCase();
    if (platform == 'shein' || isSheinLink(order.productLink)) {
      return l10n.viewOnShein;
    }
    if (platform == 'amazon' || isAmazonLink(order.productLink)) {
      return l10n.viewOnAmazon;
    }
    return l10n.viewProductLink;
  }
}

class _ImageCarousel extends StatelessWidget {
  const _ImageCarousel({
    required this.images,
    required this.pageController,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<String> images;
  final PageController pageController;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 220,
            width: double.infinity,
            child: PageView.builder(
              controller: pageController,
              itemCount: images.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                return _NetworkProductImage(url: images[index]);
              },
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (index) {
              final active = index == currentIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 18 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8),
                ),
              );
            }),
          ),
          const SizedBox(height: 4),
          Text(
            '${currentIndex + 1} / ${images.length}',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ],
    );
  }
}

class _NetworkProductImage extends StatelessWidget {
  const _NetworkProductImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppColors.primarySoft,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _ImageLoadingPlaceholder extends StatelessWidget {
  const _ImageLoadingPlaceholder({this.showSpinner = true});

  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: showSpinner
            ? const CircularProgressIndicator(strokeWidth: 2)
            : Icon(Icons.image_outlined, size: 40, color: Colors.grey.shade400),
      ),
    );
  }
}

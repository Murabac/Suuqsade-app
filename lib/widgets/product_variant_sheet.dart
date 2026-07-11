import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/l10n/app_localizations.dart';
import 'package:suuqsade/models/product_variant.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

Future<ProductVariant?> showProductVariantSheet({
  required BuildContext context,
  required AppLocalizations l10n,
  ProductVariant? initial,
}) {
  return showModalBottomSheet<ProductVariant>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _ProductVariantSheet(
      l10n: l10n,
      initial: initial,
    ),
  );
}

class _ProductVariantSheet extends StatefulWidget {
  const _ProductVariantSheet({
    required this.l10n,
    this.initial,
  });

  final AppLocalizations l10n;
  final ProductVariant? initial;

  @override
  State<_ProductVariantSheet> createState() => _ProductVariantSheetState();
}

class _ProductVariantSheetState extends State<_ProductVariantSheet> {
  late final TextEditingController _sizeController;
  late final TextEditingController _colorController;
  late final TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _sizeController = TextEditingController(text: widget.initial?.size ?? '');
    _colorController = TextEditingController(text: widget.initial?.color ?? '');
    _quantityController = TextEditingController(
      text: '${widget.initial?.quantity ?? 1}',
    );
  }

  @override
  void dispose() {
    _sizeController.dispose();
    _colorController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  ProductVariant _buildVariant() {
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    return ProductVariant(
      size: _sizeController.text,
      color: _colorController.text,
      quantity: quantity,
    );
  }

  void _save() {
    Navigator.pop(context, _buildVariant());
  }

  void _skip() {
    Navigator.pop(context, ProductVariant.empty);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.variantDetails,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.variantDetailsHint,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500, height: 1.4),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _sizeController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.sizeLabel,
              hintText: l10n.sizeHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _colorController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.colorLabel,
              hintText: l10n.colorHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.quantityLabel,
              hintText: '1',
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: l10n.saveVariants, onPressed: _save),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _skip,
            child: Text(l10n.skipVariants),
          ),
        ],
      ),
    );
  }
}

class VariantSummaryChip extends StatelessWidget {
  const VariantSummaryChip({
    super.key,
    required this.variant,
    required this.l10n,
    this.onEdit,
  });

  final ProductVariant variant;
  final AppLocalizations l10n;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final summary = variant.hasValues
        ? variant.summary(l10n.sizeLabel, l10n.colorLabel, l10n.quantityLabel)
        : l10n.variantsNotSet;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              summary,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: variant.hasValues ? null : Colors.grey.shade600,
              ),
            ),
          ),
          if (onEdit != null)
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                variant.hasValues ? l10n.editVariants : l10n.addVariants,
              ),
            ),
        ],
      ),
    );
  }
}

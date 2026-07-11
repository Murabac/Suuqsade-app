class ProductVariant {
  const ProductVariant({
    required this.size,
    required this.color,
    required this.quantity,
  });

  final String size;
  final String color;
  final int quantity;

  static const empty = ProductVariant(size: '', color: '', quantity: 1);

  bool get hasValues =>
      size.trim().isNotEmpty || color.trim().isNotEmpty;

  String? toProductNoteOrNull() {
    if (!hasValues) {
      return null;
    }

    final qty = quantity >= 1 ? quantity : 1;
    return 'Size: ${size.trim()}\nColor: ${color.trim()}\nQuantity: $qty';
  }

  String summary(String sizeLabel, String colorLabel, String quantityLabel) {
    if (!hasValues) {
      return '';
    }

    final qty = quantity >= 1 ? quantity : 1;
    return '$sizeLabel: ${size.trim()} · $colorLabel: ${color.trim()} · $quantityLabel: $qty';
  }

  factory ProductVariant.fromProductNote(String? note) {
    if (note == null || note.trim().isEmpty) {
      return ProductVariant.empty;
    }

    var size = '';
    var color = '';
    var quantity = 1;

    for (final line in note.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('Size: ')) {
        size = trimmed.substring(6).trim();
      } else if (trimmed.startsWith('Color: ')) {
        color = trimmed.substring(7).trim();
      } else if (trimmed.startsWith('Quantity: ')) {
        quantity = int.tryParse(trimmed.substring(10).trim()) ?? 1;
      }
    }

    return ProductVariant(size: size, color: color, quantity: quantity);
  }
}

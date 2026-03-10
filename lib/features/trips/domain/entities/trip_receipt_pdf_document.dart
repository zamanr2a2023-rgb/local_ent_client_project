class TripReceiptPdfDocument {
  const TripReceiptPdfDocument({
    required this.title,
    required this.referenceLabel,
    required this.referenceValue,
    required this.dateLabel,
    required this.pickupLabel,
    required this.pickupValue,
    required this.destinationLabel,
    required this.destinationValue,
    required this.lineItems,
    this.note,
  });

  final String title;
  final String referenceLabel;
  final String referenceValue;
  final String dateLabel;
  final String pickupLabel;
  final String pickupValue;
  final String destinationLabel;
  final String destinationValue;
  final List<TripReceiptPdfLineItem> lineItems;
  final String? note;
}

class TripReceiptPdfLineItem {
  const TripReceiptPdfLineItem({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  final String label;
  final String value;
  final bool isHighlighted;
}

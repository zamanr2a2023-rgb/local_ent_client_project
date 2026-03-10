class TripReceiptContent {
  const TripReceiptContent({
    required this.lines,
    this.note,
  });

  final List<TripReceiptContentLine> lines;
  final String? note;
}

class TripReceiptContentLine {
  const TripReceiptContentLine({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  final String label;
  final String value;
  final bool isHighlighted;
}

class TripReceiptLabels {
  const TripReceiptLabels({
    required this.base,
    required this.distance,
    required this.time,
    required this.waiting,
    required this.penalties,
    required this.surcharge,
    required this.multiplier,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.noMetering,
  });

  final String base;
  final String distance;
  final String time;
  final String waiting;
  final String penalties;
  final String surcharge;
  final String multiplier;
  final String subtotal;
  final String discount;
  final String total;
  final String noMetering;
}

class CarrierRate {
  final int id;
  final int carrierId;
  final String carrier; // carrier name (display)
  final String type;
  final double cost;
  final String effectiveDate;
  final bool isDefault;
  final bool wholeMonth;

  CarrierRate({
    required this.id,
    required this.carrierId,
    required this.carrier,
    required this.type,
    required this.cost,
    required this.effectiveDate,
    required this.isDefault,
    required this.wholeMonth,
  });

  CarrierRate copyWith({
    int? id,
    int? carrierId,
    String? carrier,
    String? type,
    double? cost,
    String? effectiveDate,
    bool? isDefault,
    bool? wholeMonth,
  }) {
    return CarrierRate(
      id: id ?? this.id,
      carrierId: carrierId ?? this.carrierId,
      carrier: carrier ?? this.carrier,
      type: type ?? this.type,
      cost: cost ?? this.cost,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      isDefault: isDefault ?? this.isDefault,
      wholeMonth: wholeMonth ?? this.wholeMonth,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CarrierRate &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          carrier == other.carrier;

  @override
  int get hashCode => id.hashCode ^ carrier.hashCode;
}

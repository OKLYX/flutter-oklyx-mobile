class UpdateCarrierRateParams {
  final int id;
  final int carrierId;
  final String type;
  final double cost;
  final String effectiveDate; // YYYY-MM-DD
  final bool isDefault;
  final bool wholeMonth;

  UpdateCarrierRateParams({
    required this.id,
    required this.carrierId,
    required this.type,
    required this.cost,
    required this.effectiveDate,
    required this.isDefault,
    required this.wholeMonth,
  });

  Map<String, dynamic> toJson() => {
    'carrierId': carrierId,
    'type': type,
    'cost': cost,
    // Omit a blank date instead of sending "": the server fills the default.
    if (effectiveDate.isNotEmpty) 'effectiveDate': effectiveDate,
    'isDefault': isDefault,
    'wholeMonth': wholeMonth,
  };
}

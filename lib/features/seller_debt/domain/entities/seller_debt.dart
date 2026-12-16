// Seller debt · shipping cost setting entities (FEATURE_2612_10 PLAN §3-2 ~
// §3-4) — the server counts every value; the app only shows them.

/// The tenant's VAT switches (S1 · S2).
class ShippingCostSetting {
  /// 「택배비에 부가세 10% 더하기」.
  final bool carrierVat;

  /// 「상자비에 부가세 10% 더하기」.
  final bool boxVat;

  /// At least one 「배송비 대납」 history row exists (R15).
  final bool payerDesignated;

  const ShippingCostSetting({
    required this.carrierVat,
    required this.boxVat,
    required this.payerDesignated,
  });
}

/// One 「배송비 대납」 history row of a seller (P1 ~ P3).
class ShippingPayer {
  final int id;

  /// `YYYY-MM`.
  final String startMonth;

  /// null = 「본인 부담」.
  final int? payerSellerId;
  final String? payerSellerName;

  const ShippingPayer({
    required this.id,
    required this.startMonth,
    required this.payerSellerId,
    required this.payerSellerName,
  });
}

/// One seller pair of the seller debt list.
class SellerDebtPair {
  final int sellerAId;
  final String sellerAName;
  final int sellerBId;
  final String sellerBName;

  /// Who owes [balance]; null = balance 0.
  final int? debtorId;
  final num balance;
  final int unknownCount;

  /// 「배송비 금액 모름」 count (R10).
  final int shippingUnknownCount;

  const SellerDebtPair({
    required this.sellerAId,
    required this.sellerAName,
    required this.sellerBId,
    required this.sellerBName,
    required this.debtorId,
    required this.balance,
    required this.unknownCount,
    required this.shippingUnknownCount,
  });
}

/// One box of a `SHIPPING` month line.
class ShippingDebtBox {
  final int parcelId;

  /// `YYYY-MM-DD` (KST).
  final String packedOn;
  final List<String> orderNumbers;
  final String? carrierName;
  final String invoiceNumber;

  /// null = 「금액 모름」.
  final num? deliveryCharge;
  final num boxCharge;

  /// Sellers sharing the box; 1 = alone.
  final int sellerCount;

  const ShippingDebtBox({
    required this.parcelId,
    required this.packedOn,
    required this.orderNumbers,
    required this.carrierName,
    required this.invoiceNumber,
    required this.deliveryCharge,
    required this.boxCharge,
    required this.sellerCount,
  });
}

/// One cause line of a seller pair.
class SellerDebtEntry {
  static const String kindBorrow = 'BORROW';
  static const String kindSettlement = 'SETTLEMENT';
  static const String kindShipping = 'SHIPPING';

  /// [kindBorrow] · [kindSettlement] · [kindShipping].
  final String kind;

  /// null for [kindShipping].
  final int? id;
  final String date;
  final int fromSellerId;
  final String fromSellerName;
  final int toSellerId;
  final String toSellerName;
  final String? orderNumber;
  final String? productName;
  final int? quantity;
  final num? unitPrice;
  final num? amount;
  final bool canFillPrice;
  final bool canEditPrice;
  final String? memo;
  final bool cancelled;

  /// `YYYY-MM` — [kindShipping] only (as are the fields below).
  final String? month;
  final int? soloBoxCount;
  final int? combinedBoxCount;
  final int? shippingUnknownCount;

  /// Empty when the server sends null.
  final List<ShippingDebtBox> boxes;

  const SellerDebtEntry({
    required this.kind,
    required this.id,
    required this.date,
    required this.fromSellerId,
    required this.fromSellerName,
    required this.toSellerId,
    required this.toSellerName,
    required this.orderNumber,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
    required this.canFillPrice,
    required this.canEditPrice,
    required this.memo,
    required this.cancelled,
    required this.month,
    required this.soloBoxCount,
    required this.combinedBoxCount,
    required this.shippingUnknownCount,
    required this.boxes,
  });
}

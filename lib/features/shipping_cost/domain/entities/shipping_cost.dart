// 「택배비 내역」 entities (FEATURE_2611_35 / D20 · D23 · D25) — the server
// counts every value; the app only shows them.

/// The four counts of one row.
class ShippingCostCounts {
  /// Packed parcels, unknown-amount ones included.
  final int packedCount;

  /// Sum of the rounded registered cost of the packed parcels (won) — with
  /// VAT while 「택배비에 부가세 10% 더하기」 is on (FEATURE_2612_10 D9).
  final num amount;

  /// Packed parcels whose amount could not be picked (D7).
  final int unknownAmountCount;

  /// Parcels that never went through packing (D25).
  final int unpackedCount;

  const ShippingCostCounts({
    required this.packedCount,
    required this.amount,
    required this.unknownAmountCount,
    required this.unpackedCount,
  });
}

/// One channel (marketplace account) row under a seller.
class ShippingCostChannelRow {
  final int accountId;
  final String platform;
  final String? accountAlias;
  final ShippingCostCounts counts;

  const ShippingCostChannelRow({
    required this.accountId,
    required this.platform,
    required this.accountAlias,
    required this.counts,
  });
}

/// One seller row with its channels.
class ShippingCostSellerRow {
  final int sellerId;
  final String sellerName;
  final ShippingCostCounts counts;
  final List<ShippingCostChannelRow> channels;

  const ShippingCostSellerRow({
    required this.sellerId,
    required this.sellerName,
    required this.counts,
    required this.channels,
  });
}

/// The seller · channel view: the period total and the seller rows.
class ShippingCostByChannel {
  final ShippingCostCounts total;
  final List<ShippingCostSellerRow> sellers;

  const ShippingCostByChannel({
    required this.total,
    required this.sellers,
  });
}

/// One date row — `period` = `yyyy-MM-dd` (DAY) or `yyyy-MM` (MONTH).
class ShippingCostDateRow {
  final String period;
  final ShippingCostCounts counts;

  const ShippingCostDateRow({
    required this.period,
    required this.counts,
  });
}

/// Date view unit (D24).
enum ShippingCostUnit {
  day,
  month;

  String get apiValue => this == ShippingCostUnit.day ? 'DAY' : 'MONTH';
}

/// Sums each of the four counts — the 「전체」 card of the date view.
ShippingCostCounts sumShippingCostCounts(Iterable<ShippingCostCounts> rows) {
  var packedCount = 0;
  num amount = 0;
  var unknownAmountCount = 0;
  var unpackedCount = 0;
  for (final row in rows) {
    packedCount += row.packedCount;
    amount += row.amount;
    unknownAmountCount += row.unknownAmountCount;
    unpackedCount += row.unpackedCount;
  }
  return ShippingCostCounts(
    packedCount: packedCount,
    amount: amount,
    unknownAmountCount: unknownAmountCount,
    unpackedCount: unpackedCount,
  );
}

/// Range of one tapped 「금액 모름」 number (FEATURE_2612_01 R8).
class ShippingCostUnknownQuery {
  final String from;
  final String to;
  final int? sellerId;
  final int? accountId;

  const ShippingCostUnknownQuery({
    required this.from,
    required this.to,
    this.sellerId,
    this.accountId,
  });
}

/// One 「금액 모름」 parcel (FEATURE_2612_01 §3-4).
class ShippingCostUnknownRow {
  final int parcelId;
  final String packedDate;
  final String sellerName;
  final String platform;
  final String? accountAlias;
  final String externalOrderId;
  final String invoiceNumber;
  final String? carrierCode;
  final String? carrierName;
  final String reason;
  final String reasonText;
  final bool carrierPickable;

  const ShippingCostUnknownRow({
    required this.parcelId,
    required this.packedDate,
    required this.sellerName,
    required this.platform,
    required this.accountAlias,
    required this.externalOrderId,
    required this.invoiceNumber,
    required this.carrierCode,
    required this.carrierName,
    required this.reason,
    required this.reasonText,
    required this.carrierPickable,
  });
}

/// The day or the month (cut to the period) of a date card (FEATURE_2612_01
/// R8).
ShippingCostUnknownQuery unknownPeriodQuery({
  required String period,
  required ShippingCostUnit unit,
  required String from,
  required String to,
  int? sellerId,
  int? accountId,
}) {
  if (unit == ShippingCostUnit.day) {
    return ShippingCostUnknownQuery(
        from: period, to: period, sellerId: sellerId, accountId: accountId);
  }
  final parts = period.split('-');
  final year = int.parse(parts[0]);
  final month = int.parse(parts[1]);
  // Day 0 of the next month = the last day of this month (leap years too).
  final lastDay = DateTime(year, month + 1, 0).day;
  final monthStart = '$period-01';
  final monthEnd = '$period-${lastDay.toString().padLeft(2, '0')}';
  return ShippingCostUnknownQuery(
    from: monthStart.compareTo(from) > 0 ? monthStart : from,
    to: monthEnd.compareTo(to) < 0 ? monthEnd : to,
    sellerId: sellerId,
    accountId: accountId,
  );
}

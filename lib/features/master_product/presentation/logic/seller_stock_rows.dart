import 'package:flutter_oklyn_mobile/features/seller/domain/entities/seller.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/entities/stock_balance.dart';

/// One seller line of the product detail stock card (FEATURE_2612_14 / D14).
class SellerStockRow {
  final int sellerId;
  final String sellerName;

  /// Ledger balance as sent — may be negative.
  final int onHand;

  const SellerStockRow({
    required this.sellerId,
    required this.sellerName,
    required this.onHand,
  });

  /// The 「판매자 미정」 line — `StockBalanceModel` reads no seller as 0.
  bool get undecided => sellerId == 0;
}

/// One row per seller in the [sellers] order (no balance = 0), then the
/// 「판매자 미정」 row last, only when [balances] has one (R3).
List<SellerStockRow> sellerStockRows(
  List<Seller> sellers,
  List<StockBalance> balances,
) {
  final onHandBySeller = {for (final b in balances) b.sellerId: b.onHand};
  return [
    for (final s in sellers)
      SellerStockRow(
        sellerId: s.id,
        sellerName: s.sellerName,
        onHand: onHandBySeller[s.id] ?? 0,
      ),
    for (final b in balances)
      if (b.sellerId == 0)
        SellerStockRow(
          sellerId: b.sellerId,
          sellerName: b.sellerName,
          onHand: b.onHand,
        ),
  ];
}

/// 「전체 재고」 — the sum of the lines shown, the 「판매자 미정」 line included
/// (FEATURE_2612_15 / D3).
int sellerStockTotal(List<SellerStockRow> rows) =>
    rows.fold(0, (sum, row) => sum + row.onHand);

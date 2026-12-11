import 'stock_enums.dart';

/// 실물 재고 원장 1행 (PLAN 2609_28 D5).
///
/// [quantity] 는 **저장된 부호 그대로**다 — 폐기·출고는 음수로 온다.
/// 화면에서 다시 뒤집지 않는다(부호는 서버가 정한다, D6).
class StockMovement {
  final int id;
  final int productId;
  final String productName;

  /// 누구의 재고가 움직였는지 (PLAN 2609_29 D4) — 항상 채워져 온다.
  final int sellerId;
  final String sellerName;

  final StockMovementType? movementType;
  final int quantity;
  final StockReason? reason;
  final String? reasonNote;
  final double? unitPrice;
  final int? orderLineId;
  final int? orderClaimId;
  final int? purchaseRecordId;

  /// YYYY-MM-DD
  final String movedOn;
  final String? createdBy;

  /// Outbound confirm only: 「○○ 재고 N개 사용(채무 ₩M)」 lines
  /// (FEATURE_2610_19 D49 · D137). Empty elsewhere.
  final List<String> notices;

  /// In a history filtered by a seller: how much that
  /// seller's stock moved, corrections included (D45).
  final int? ownQuantity;

  /// In a history filtered by a seller: what an order
  /// outbound row borrowed or lent, from the server (D46).
  final String? shareNote;

  /// In a history filtered by a seller: the order number
  /// and the order's whole count, from the server (D45).
  final String? orderNote;

  /// The ledger rows this row merged — itself and its
  /// corrections, each on its own day (D49).
  final List<StockMergedRow> mergedRows;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.sellerId,
    required this.sellerName,
    required this.movementType,
    required this.quantity,
    this.reason,
    this.reasonNote,
    this.unitPrice,
    this.orderLineId,
    this.orderClaimId,
    this.purchaseRecordId,
    required this.movedOn,
    this.createdBy,
    this.notices = const [],
    this.ownQuantity,
    this.shareNote,
    this.orderNote,
    this.mergedRows = const [],
  });
}

/// One ledger row inside a merged history row (FEATURE_2612_06 D49).
class StockMergedRow {
  final int movementId;
  final String movedOn;
  final String movementType;
  final String? reason;
  final int quantity;

  const StockMergedRow({
    required this.movementId,
    required this.movedOn,
    required this.movementType,
    required this.reason,
    required this.quantity,
  });
}

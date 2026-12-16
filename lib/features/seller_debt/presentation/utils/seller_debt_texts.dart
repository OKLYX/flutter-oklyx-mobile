/// Screen texts of 「배송비 대납」 · the VAT switches · the seller debt screen
/// — the one place of these screen texts (FEATURE_2612_10 R12).
///
/// ❌ Do not write these texts again inside a widget — add them here.
library;

import 'package:flutter_oklyn_mobile/features/stock_daily/domain/entities/'
    'stock_daily.dart' show formatWonOrUnknown;

import '../../domain/entities/seller_debt.dart';

/// One 「배송비 대납」 history row: 「{YYYY-MM}부터 · {name}」, or
/// 「{YYYY-MM}부터 · 본인 부담」 when nobody pays for the seller.
String shippingPayerLabel(ShippingPayer payer) =>
    payer.payerSellerId == null
        ? '${payer.startMonth}부터 · 본인 부담'
        : '${payer.startMonth}부터 · ${payer.payerSellerName ?? ''}';

/// The 「택배비 내역」 description — the rate is multiplied by 1.1 only when
/// [carrierVat] is on (R16).
// ignore: avoid_positional_boolean_parameters
String shippingCostRuleText(bool carrierVat) => carrierVat
    ? '택배사에 낼 금액은 포장 완료한 송장만 셉니다 '
        '(등록 단가 × 1.1, 원 단위 반올림).'
    : '택배사에 낼 금액은 포장 완료한 송장만 셉니다 '
        '(등록 단가, 원 단위 반올림).';

/// Shown on 「택배비 내역」 while any 「배송비 대납」 row exists (D32 ②).
const String shippingCostDiffNotice =
    '사업자 간 채무의 배송비는 합친 상자를 판매자끼리 나누고 '
    '상자비를 더하므로 이 금액과 다를 수 있습니다';

/// The kind column of a cause line.
String sellerDebtKindLabel(String kind) => switch (kind) {
      SellerDebtEntry.kindBorrow => '출고 차용',
      SellerDebtEntry.kindSettlement => '돈 정리',
      SellerDebtEntry.kindShipping => '배송비',
      _ => kind,
    };

/// One seller pair: who owes whom and how much (web `pairText`).
String sellerDebtPairText(SellerDebtPair pair) {
  if (pair.debtorId == null) {
    return '${pair.sellerAName} · ${pair.sellerBName} 잔액 없음';
  }
  final aOwes = pair.debtorId == pair.sellerAId;
  final debtor = aOwes ? pair.sellerAName : pair.sellerBName;
  final creditor = aOwes ? pair.sellerBName : pair.sellerAName;
  final balance = formatWonOrUnknown(pair.balance.toDouble());
  return '$debtor → $creditor $balance';
}

/// The content column of a cause line (web cause table).
String sellerDebtEntryText(SellerDebtEntry entry) {
  if (entry.kind == SellerDebtEntry.kindShipping) {
    return shippingMonthLabel(entry);
  }
  if (entry.kind == SellerDebtEntry.kindBorrow) {
    final order = entry.orderNumber ?? '-';
    return '${entry.fromSellerName} ← ${entry.toSellerName} · '
        '주문 $order · ${entry.productName} ${entry.quantity}개';
  }
  final memo = entry.memo;
  final memoText = memo != null && memo.isNotEmpty ? ' · $memo' : '';
  final cancelText = entry.cancelled ? ' · 취소됨' : '';
  return '${entry.fromSellerName} → ${entry.toSellerName}'
      '$memoText$cancelText';
}

/// One `SHIPPING` month line: 「{from} → {to} · {M}월 배송비 · 상자 {N}개」
/// plus the combined box and unknown charge counts when above 0.
String shippingMonthLabel(SellerDebtEntry entry) {
  final month = int.parse((entry.month ?? '').substring(5));
  final solo = entry.soloBoxCount ?? 0;
  final combined = entry.combinedBoxCount ?? 0;
  final unknown = entry.shippingUnknownCount ?? 0;
  final combinedText = combined > 0 ? ' · 합친 상자 $combined개' : '';
  final unknownText = unknown > 0 ? ' · 택배비 금액 모름 $unknown건' : '';
  return '${entry.fromSellerName} → ${entry.toSellerName} · '
      '$month월 배송비 · 상자 $solo개$combinedText$unknownText';
}

/// Shown above the boxes of an open `SHIPPING` month line.
const String shippingMonthNotice =
    '합친 상자는 판매자끼리 나눠 잡아 택배비 내역과 다를 수 있습니다';

/// One box of an open `SHIPPING` month line.
String shippingBoxLine(ShippingDebtBox box) {
  final delivery = box.deliveryCharge == null
      ? '금액 모름'
      : formatWonOrUnknown(box.deliveryCharge?.toDouble());
  return [
    box.packedOn,
    '주문 ${box.orderNumbers.join(', ')}',
    box.carrierName ?? '-',
    box.invoiceNumber,
    '택배비 $delivery',
    '상자비 ${formatWonOrUnknown(box.boxCharge.toDouble())}',
    if (box.sellerCount >= 2) '합친 상자 · ${box.sellerCount}곳 중 1',
  ].join(' · ');
}

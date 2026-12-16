/// Screen texts of 「배송비 대납」 · the VAT switches · the seller debt screen
/// — the one place of these screen texts (FEATURE_2612_10 R12).
///
/// ❌ Do not write these texts again inside a widget — add them here.
library;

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

// FEATURE_2612_03 — the one place for sold-out state, mode labels and result
// lines (mobile); web twin = master-products/masterStock.ts.
// Same text and order as the web. ❌ Do not compute these on a screen.

import 'package:flutter_oklyn_mobile/core/utils/platform_display.dart';

import '../../domain/entities/master_product.dart';

/// Sold-out state of a master's options (R2).
enum MasterSoldOutState { soldOut, partial }

/// R2 — no options = null · all `stockQuantity == 0` = soldOut ·
/// at least one `== 0` = partial · otherwise null.
MasterSoldOutState? soldOutStateOf(List<MasterOption> options) {
  if (options.isEmpty) {
    return null;
  }
  final zero = options.where((o) => o.stockQuantity == 0).length;
  if (zero == options.length) {
    return MasterSoldOutState.soldOut;
  }
  if (zero > 0) {
    return MasterSoldOutState.partial;
  }
  return null;
}

/// Short mode name (badge).
String stockModeLabel(MasterStockMode mode) => switch (mode) {
      MasterStockMode.alwaysStocked => '상시 입고',
      MasterStockMode.actual => '실제 재고',
    };

/// Long mode name.
String stockModeLongLabel(MasterStockMode mode) => switch (mode) {
      MasterStockMode.alwaysStocked => '상시 입고 모드',
      MasterStockMode.actual => '실제 재고 모드',
    };

/// R23 — shortage badge text when [units] > 0, otherwise null
/// (web `shortageLabel`; list badge and detail card share it).
String? shortageLabel(int units) => units > 0 ? '재고 부족 $units개' : null;

/// Confirm dialog message for [품절 처리] (D12 · D19 · D21).
String soldOutConfirmMessage(List<MasterProduct> masters) {
  final optionCount =
      masters.fold<int>(0, (sum, m) => sum + m.options.length);
  final buffer = StringBuffer(
      '고른 마스터 ${masters.length}개 · 옵션 $optionCount개를 '
      '품절로 바꾸고 마켓에 바로 보냅니다');
  final hasAlways =
      masters.any((m) => m.stockMode == MasterStockMode.alwaysStocked);
  final hasActual = masters.any((m) => m.stockMode == MasterStockMode.actual);
  if (hasAlways) {
    buffer
      ..write('\n\n• ')
      ..write('상시 입고 모드 마스터는 [품절 해제] 한 번으로 9999개로 돌아갑니다');
  }
  if (hasActual) {
    buffer
      ..write(hasAlways ? '\n• ' : '\n\n• ')
      ..write('실제 재고 모드 마스터는 낱개 재고가 0 으로 바뀌고, '
          '풀 때 낱개 재고를 다시 입력해야 합니다');
  }
  return buffer.toString();
}

/// Result lines per master (D13) — same text and order as web
/// `masterStockResultLines`: a notice line alone, or the count line followed
/// by one line per failure.
List<String> masterStockResultLines(List<MasterStockResult> results) {
  final lines = <String>[];
  for (final r in results) {
    final notice = r.notice;
    if (notice != null) {
      lines.add('${r.masterName}: $notice');
      continue;
    }
    lines.add('${r.masterName}: 마켓 반영 ${r.pushedCount}건 · '
        '저장만 ${r.savedOnlyCount}건 · '
        '실패 ${r.failedCount}건(저장은 됨)');
    for (final f in r.failures) {
      final platform = f.platform;
      final head = [
        f.sellerName,
        if (platform != null) platformName(platform),
        f.optionName,
      ].whereType<String>().join(' · ');
      final message = f.message;
      lines.add(message == null ? head : '$head — $message');
    }
  }
  return lines;
}

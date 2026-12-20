// FEATURE_2612_03 — the one place for sold-out state, mode labels, actual
// stock texts and result lines (FEATURE_2612_03 · 2612_13) (mobile); web
// twin = master-products/masterStock.ts.
// Same text and order as the web. ❌ Do not compute these on a screen.

import 'package:flutter_oklyn_mobile/core/error/failure.dart';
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
      ..write('실제 재고 마스터는 장부 재고는 그대로 두고 마켓에만 0 으로 보냅니다');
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
      lines.add(_failureLine(f));
    }
  }
  return lines;
}

/// FEATURE_2612_12 / R2: the order detail re-read or the master read failed.
const String kOrderCancelSoldOutReadFailed =
    '마스터 품절 여부를 불러오지 못했습니다.';

/// FEATURE_2612_12 / R2: the sold-out request failed (fallback text).
const String kSoldOutFailedMessage = '품절 처리에 실패했습니다.';

/// FEATURE_2612_12 / D3 (T1): the question on top of the sold-out sheet
/// opened from the order detail.
String orderCancelSoldOutQuestion(String masterName) =>
    '「$masterName」 전체를 품절로 할까요?';

/// FEATURE_2612_12 / D9 (T3): result lines of the sold-out asked from the
/// order detail — a notice line alone, or the count line (the saved-only
/// part only when > 0) followed by one line per failure.
List<String> orderCancelSoldOutResultLines(List<MasterStockResult> results) {
  final lines = <String>[];
  for (final r in results) {
    final notice = r.notice;
    if (notice != null) {
      lines.add('${r.masterName}: $notice');
      continue;
    }
    final head = '${r.masterName}: 마켓 반영 완료 ${r.pushedCount}건 · '
        '마켓 반영 실패 ${r.failedCount}건';
    lines.add(r.savedOnlyCount > 0
        ? '$head · 마켓에 없는 옵션 ${r.savedOnlyCount}건(저장만)'
        : head);
    for (final f in r.failures) {
      lines.add(_failureLine(f));
    }
  }
  return lines;
}

/// One failure line — seller · platform · option, then the market text.
String _failureLine(MasterStockFailure f) {
  final platform = f.platform;
  final head = [
    f.sellerName,
    if (platform != null) platformName(platform),
    f.optionName,
  ].whereType<String>().join(' · ');
  final message = f.message;
  return message == null ? head : '$head — $message';
}

/// FEATURE_2612_04 / D1 · D16: stock tab order — null = 「전체」.
const List<MasterStockState?> kStockTabs = [
  null,
  MasterStockState.inStock,
  MasterStockState.partial,
  MasterStockState.soldOut,
  MasterStockState.stopped,
];

/// FEATURE_2612_04 / D13: tab text — 「전체 (12)」 once counts are read,
/// the name alone otherwise.
String stockTabLabel(MasterStockState? state, MasterStockStateCounts? counts) {
  final name = switch (state) {
    null => '전체',
    MasterStockState.inStock => '판매 중',
    MasterStockState.partial => '일부 품절',
    MasterStockState.soldOut => '품절',
    MasterStockState.stopped => '판매 중지',
  };
  if (counts == null) {
    return name;
  }
  final count = switch (state) {
    null => counts.all,
    MasterStockState.inStock => counts.inStock,
    MasterStockState.partial => counts.partial,
    MasterStockState.soldOut => counts.soldOut,
    MasterStockState.stopped => counts.stopped,
  };
  return '$name ($count)';
}

/// FEATURE_2612_13 / D52 (T16): message of the release confirm sheet —
/// [turnOffActualProducts] counts every master as ALWAYS_STOCKED. [resume] =
/// the sale resume (FEATURE_2612_17 / D14) — only the first line differs.
String releaseConfirmMessage(List<MasterProduct> masters,
    {required bool turnOffActualProducts, required bool resume}) {
  final actual = turnOffActualProducts
      ? 0
      : masters.where((m) => m.stockMode == MasterStockMode.actual).length;
  final always = masters.length - actual;
  final buffer = StringBuffer(resume
      ? '고른 마스터 ${masters.length}개를 다시 팔고 마켓에 바로 보냅니다'
      : '고른 마스터 ${masters.length}개의 품절을 풀고 마켓에 바로 보냅니다');
  if (always > 0) {
    buffer
      ..write('\n\n• ')
      ..write('상시 입고 마스터 $always개는 9999개로 나갑니다');
  }
  if (actual > 0) {
    buffer
      ..write(always > 0 ? '\n• ' : '\n\n• ')
      ..write('실제 재고 마스터 $actual개는 장부 재고로 다시 팝니다');
  }
  return buffer.toString();
}

/// FEATURE_2612_17 / D14: title and button text of a release ([resume] =
/// the sale resume).
String releaseActionLabel({required bool resume}) =>
    resume ? '판매 재개' : '품절 해제';

/// FEATURE_2612_17 / D14: message of the sale-stop confirm sheet.
String saleStopConfirmMessage(int count) =>
    '고른 마스터 $count개의 판매를 중지하고 마켓에 재고 0 을 바로 보냅니다. '
    '[판매 재개] 를 누를 때까지 다시 팔리지 않습니다.';

/// FEATURE_2612_17 / D12: the note of a stopped master.
const String kSaleStoppedMessage =
    '판매 중지된 상품입니다. [판매 재개] 를 먼저 누르세요.';

/// FEATURE_2612_17 / D16: the alert after a stop or resume refused with 409.
const String kSaleStatusChangedMessage =
    '그 사이 판매 상태가 바뀐 마스터가 있어 아무것도 바꾸지 않았습니다. '
    '새로 불러온 뒤 다시 골라 주세요.';

/// FEATURE_2612_04 / D25: the alert after a sold-out release refused with 409
/// (stop and resume = [kSaleStatusChangedMessage]).
const String kStockStateChangedMessage =
    '그 사이 품절 상태가 바뀐 마스터가 있어 아무것도 바꾸지 않았습니다. 새로 불러온 뒤 다시 골라 주세요.';

/// FEATURE_2612_04 / R5 · FEATURE_2612_17 / D16: a release, stop or resume
/// refused because the state moved (409).
bool isStockStateChanged(Failure failure) =>
    failure is ServerFailure && failure.statusCode == 409;

/// FEATURE_2612_04 / D18 · D23: the channel page shows [품절 해제] — every
/// active channel stock is 0, or the master is sold out.
// ignore: avoid_positional_boolean_parameters
bool channelSoldOut(bool masterSoldOut, List<int?> activeStocks) =>
    masterSoldOut ||
    (activeStocks.isNotEmpty && activeStocks.every((s) => s == 0));

/// FEATURE_2612_13 / D73 · D23: master state text (null = 「판매 중」).
String stockStateLabel(MasterStockState? s) => switch (s) {
      null => '판매 중',
      MasterStockState.inStock => '판매 중',
      MasterStockState.partial => '일부 품절',
      MasterStockState.soldOut => '품절',
      MasterStockState.stopped => '판매 중지',
    };

/// FEATURE_2612_13 / D75 (T3): state of a channel option from the server
/// `salePause` text (null = 「판매 중」).
String salePauseLabel(String? wire) {
  SalePause? pause;
  for (final p in SalePause.values) {
    if (p.wire == wire) {
      pause = p;
    }
  }
  return switch (pause) {
    null => '판매 중',
    SalePause.masterSoldOut => '마스터 품절',
    SalePause.channel => '이 채널 일시 정지',
  };
}

/// FEATURE_2612_13 / D79 (T11): stock mode of one component.
String componentStockModeLabel(MasterComponent c) {
  if (!c.actualStock) {
    return '상시 입고';
  }
  return c.perSeller ? '실제 재고 · 판매자별' : '실제 재고 · 판매자 통합';
}

/// FEATURE_2612_13 / D32 · D39 (T18): the number of an actual component —
/// null when not actual.
String? componentStockText(MasterComponent c) {
  if (!c.actualStock) {
    return null;
  }
  if (!c.perSeller) {
    return '${c.unitStock ?? 0}개';
  }
  if (c.sellerStocks.isEmpty) {
    return '0개';
  }
  return c.sellerStocks
      .map((s) => '${s.sellerName} ${s.unitStock}개')
      .join(' · ');
}

/// FEATURE_2612_13 / D48 (T2): the warning above the sold-out confirm, or
/// the sale-stop confirm with [saleStop] — null when nothing is left.
String? stockWarningText(List<StockWarningLine> lines,
    {bool saleStop = false}) {
  if (lines.isEmpty) {
    return null;
  }
  final parts = lines.map((l) {
    final seller = l.sellerName;
    return seller == null
        ? '${l.productName} ${l.unitStock}개'
        : '${l.productName} ($seller) ${l.unitStock}개';
  }).join(' · ');
  final question = saleStop ? '그래도 판매를 중지할까요?' : '그래도 품절할까요?';
  return '재고가 남아 있습니다 — $parts $question';
}

/// FEATURE_2612_13 / D67 (T5): the revive question — null when no channel
/// was paused before.
String? channelPauseQuestion(List<ChannelPauseLine> lines) {
  if (lines.isEmpty) {
    return null;
  }
  final names = lines
      .map((l) => '${l.sellerName} · ${platformName(l.platform)}')
      .join(', ');
  return '그 전부터 정지돼 있던 판매채널($names)도 되살릴까요?';
}

/// FEATURE_2612_16 / D6: the sold-out channels of a list row — null when there
/// is none (web soldOutChannelsText).
String? soldOutChannelsText(List<SoldOutChannelLine> lines) {
  if (lines.isEmpty) {
    return null;
  }
  final channels = lines
      .map((l) => '${platformName(l.platform)} · ${l.sellerName} '
          '(옵션 ${l.optionCount}개 중 ${l.soldOutOptionCount}개)')
      .join(', ');
  return '품절 채널: $channels';
}

/// FEATURE_2612_13 / D66 (T6): the question of the resume dialog.
String pausedOptionsQuestion(List<PausedOptionView> options) {
  final names = options
      .map((o) => [
            o.masterName,
            o.sellerName,
            platformName(o.platform),
            o.optionName,
          ].join(' · '))
      .join(', ');
  return '이 물품을 쓰는 옵션 중 정지된 것: $names — 다시 팔까요?';
}

/// FEATURE_2612_12 / D30 · T7: the tag on a master detail account row with
/// a seller cancel the order sync has not read yet.
const String kOrderCancelRequestedTag = '주문 취소 요청 완료';

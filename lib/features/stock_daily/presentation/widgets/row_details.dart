import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/core/utils/date_format.dart';
import '../../domain/entities/stock_daily.dart';

/// The opened details of one daily row (FEATURE_2612_06 D2 · D30 · D44), in
/// this order: [correctionsTitle] with one line per correction row ·
/// [allocationsTitle] with [allocationText] · [lotUsesTitle] with one
/// [lotUseText] line per outgoing row that used this lot.
///
/// **File**: lib/features/stock_daily/presentation/widgets/row_details.dart
/// **Used by**: the card of `StockDailyPage` (under [expandLabel]), the row
/// sheet and the 「날짜 바꾸기」 sheet.
///
/// ⚠️ An empty part is left out; nothing is drawn when all three are empty.
/// ❌ Do not build the allocation or lot-use texts here — call the functions
/// of `stock_daily.dart`. Only the correction line is built here (PLAN §3-6).
class RowDetails extends StatelessWidget {
  final StockDailyRow row;

  const RowDetails({required this.row, super.key});

  @override
  Widget build(BuildContext context) {
    if (!hasRowDetails(row)) {
      return const SizedBox.shrink();
    }
    final style = TextStyle(
      fontSize: 12,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    const title = TextStyle(fontWeight: FontWeight.w500);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (row.corrections.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(correctionsTitle, style: title),
          for (final correction in row.corrections)
            Text(
              '${formatOrderDateTime(correction.correctedAt)} · '
              '${correction.correctedBy ?? '-'} · '
              '${correction.quantity > 0 ? '+' : ''}${correction.quantity}개'
              '${correction.note != null ? ' · ${correction.note}' : ''}',
              style: style,
            ),
        ],
        if (row.allocations.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(allocationsTitle, style: title),
          Text(allocationText(row), style: style),
        ],
        if (row.lotUses.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(lotUsesTitle, style: title),
          for (final use in row.lotUses) Text(lotUseText(use), style: style),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../domain/entities/master_product.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';

/// Opens the release-mode chooser of the detail header [품절 해제]
/// (FEATURE_2612_04 / D6 · D19 · R10).
///
/// **Purpose**: pick the stock mode a sold-out master is released with —
/// always-stocked (E2) or actual stock (unit stock sheet → E4).
/// **File**: lib/features/master_product/presentation/widgets/
///   release_mode_sheet.dart
///
/// Returns the chosen mode, or `null` when closed.
///
/// **Usage**:
/// ```dart
/// final mode = await showReleaseModeSheet(context,
///     current: master.stockMode);
/// if (mode == MasterStockMode.alwaysStocked) { /* E2 */ }
/// ```
///
/// ⚠️ A button returns its mode at once — there is no second confirm.
/// ❌ Do not call the server here — the caller runs E2 or the unit stock sheet.
Future<MasterStockMode?> showReleaseModeSheet(
  BuildContext context, {
  required MasterStockMode current,
}) =>
    showAppSheet<MasterStockMode>(
      context,
      builder: (_) => ReleaseModeSheet(current: current),
    );

const List<({MasterStockMode mode, String label})> _choices = [
  (mode: MasterStockMode.alwaysStocked, label: '상시 입고 — 바로 9999개로 풀기'),
  (mode: MasterStockMode.actual, label: '실제 재고 — 낱개 재고 넣고 풀기'),
];

/// Body of [showReleaseModeSheet] — open it through that function.
class ReleaseModeSheet extends StatelessWidget {
  final MasterStockMode current;

  const ReleaseModeSheet({required this.current, super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '품절 해제',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('어떤 재고 관리 방식으로 다시 팔까요?'),
              const SizedBox(height: 16),
              for (final c in _choices) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(c.mode),
                        child: Text(c.label),
                      ),
                    ),
                    if (c.mode == current) ...[
                      const SizedBox(width: 8),
                      const Text('지금'),
                    ],
                  ],
                ),
                if (c.mode != current)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '재고 관리 방식이 바뀝니다',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

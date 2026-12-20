import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';

import '../logic/master_stock_format.dart';

/// FEATURE_2612_13 / D51: how an ACTUAL master is released — 「실제 재고」
/// (E2) or 「상시 입고」 (turn its actual products off, E11).
enum ReleaseModeChoice { actual, turnOff }

/// Opens the release-mode chooser of the detail header [품절 해제] ·
/// [판매 재개]
/// (FEATURE_2612_04 / D6 · D19 · R10 · FEATURE_2612_13 / D51 · R16).
///
/// **Purpose**: pick how a sold-out or stopped ACTUAL master is released —
/// sell from the ledger stock again, or turn its actual products off and
/// release at 9999. An ALWAYS_STOCKED master never opens this (R16).
/// **File**: lib/features/master_product/presentation/widgets/
///   release_mode_sheet.dart
///
/// Returns the choice, or `null` when closed.
///
/// **Usage**:
/// ```dart
/// final choice = await showReleaseModeSheet(context, resume: false);
/// if (choice == ReleaseModeChoice.turnOff) { /* E11 */ }
/// ```
///
/// ⚠️ A button returns its choice at once — the release confirm sheet
///    follows.
/// ❌ Do not call the server here — the caller opens the release sheet.
Future<ReleaseModeChoice?> showReleaseModeSheet(
  BuildContext context, {
  required bool resume,
}) =>
    showAppSheet<ReleaseModeChoice>(
      context,
      builder: (_) => ReleaseModeSheet(resume: resume),
    );

const List<({ReleaseModeChoice choice, String label})> _choices = [
  (choice: ReleaseModeChoice.actual, label: '실제 재고 — 장부 재고로 다시 팔기'),
  (
    choice: ReleaseModeChoice.turnOff,
    label: '상시 입고 — 실제 재고 물품을 끄고 9999개로 풀기',
  ),
];

/// Body of [showReleaseModeSheet] — open it through that function.
class ReleaseModeSheet extends StatelessWidget {
  /// FEATURE_2612_17 / D19: the master is stopped (sale resume title).
  final bool resume;

  const ReleaseModeSheet({required this.resume, super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            releaseActionLabel(resume: resume),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(c.choice),
                  child: Text(c.label),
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

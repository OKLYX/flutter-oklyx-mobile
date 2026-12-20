import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import '../../domain/entities/master_product.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../utils/failure_text.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';

/// Opens the release confirm sheet (FEATURE_2612_13 / D51 · D52 · D67) —
/// web twin `ReleaseConfirmDialog`.
///
/// **Purpose**: summarize the release, list the masters that become
/// always-stocked when [turnOffActualProducts]
/// (「함께 상시 입고가 되는 마스터」) and ask whether channels paused
/// before are revived too.
/// **File**: lib/features/master_product/presentation/widgets/
///   release_confirm_sheet.dart
///
/// Returns `reviveChannelPauses` ([되살리기] = true · [그대로 두기] /
/// [품절 해제] · [판매 재개] = false), or `null` when closed. The caller runs
/// E2, the sale resume ([resume]) or E11.
///
/// **Usage**:
/// ```dart
/// final revive = await showReleaseConfirmSheet(context,
///     masters: chosen, turnOffActualProducts: false, resume: false);
/// if (revive != null) { /* releaseSoldOut(ids, …: revive) */ }
/// ```
///
/// ⚠️ [turnOffActualProducts] reads the first master's actual components.
/// ⚠️ [resume] = stopped masters: the same flow, 「판매 재개」 texts
///    (FEATURE_2612_17 / D19).
/// ❌ Do not call E2 / the sale resume / E11 here — the caller saves and
///    handles 409.
Future<bool?> showReleaseConfirmSheet(
  BuildContext context, {
  required List<MasterProduct> masters,
  required bool turnOffActualProducts,
  required bool resume,
}) =>
    showAppSheet<bool>(
      context,
      builder: (_) => ReleaseConfirmSheet(
        masters: masters,
        turnOffActualProducts: turnOffActualProducts,
        resume: resume,
      ),
    );

/// Body of [showReleaseConfirmSheet] — open it through that function.
class ReleaseConfirmSheet extends StatefulWidget {
  final List<MasterProduct> masters;
  final bool turnOffActualProducts;

  /// FEATURE_2612_17 / D19: the masters are stopped (sale resume texts).
  final bool resume;

  const ReleaseConfirmSheet({
    required this.masters,
    required this.turnOffActualProducts,
    required this.resume,
    super.key,
  });

  @override
  State<ReleaseConfirmSheet> createState() => _ReleaseConfirmSheetState();
}

class _ReleaseConfirmSheetState extends State<ReleaseConfirmSheet> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();

  List<ChannelPauseLine> _pauses = const [];
  List<ActualStockMasterLine> _becomeAlways = const [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final ids = [for (final m in widget.masters) m.id];
    final release = await _useCase.releasePreview(ids);
    var error = '';
    var pauses = const <ChannelPauseLine>[];
    release.fold(
      (f) => error = failureText(f, '불러오지 못했습니다.'),
      (p) => pauses = p.channelPauses,
    );
    var becomeAlways = const <ActualStockMasterLine>[];
    if (widget.turnOffActualProducts && widget.masters.isNotEmpty) {
      final first = widget.masters.first;
      final off = await _useCase.actualStockOffPreview([
        for (final c in first.components)
          if (c.actualStock) c.productId,
      ]);
      off.fold(
        (f) => error = failureText(f, '불러오지 못했습니다.'),
        (p) => becomeAlways = p.masters
            .where((m) => m.becomesAlwaysStocked && m.masterId != first.id)
            .toList(),
      );
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _pauses = pauses;
      _becomeAlways = becomeAlways;
      _error = error;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final question = channelPauseQuestion(_pauses);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            releaseActionLabel(resume: widget.resume),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(releaseConfirmMessage(
                widget.masters,
                turnOffActualProducts: widget.turnOffActualProducts,
                resume: widget.resume,
              )),
              if (_isLoading) ...[
                const SizedBox(height: 16),
                const AppBusyLabel('불러오는 중...'),
              ],
              if (_becomeAlways.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  '함께 상시 입고가 되는 마스터',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                for (final m in _becomeAlways)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${m.masterName} · ${stockStateLabel(m.stockState)}',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
              ],
              if (question != null) ...[
                const SizedBox(height: 16),
                Text(question),
              ],
              if (_error.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(_error, style: TextStyle(color: scheme.error)),
              ],
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('취소'),
              ),
              if (_pauses.isEmpty)
                FilledButton(
                  onPressed: _isLoading
                      ? null
                      : () => Navigator.of(context).pop(false),
                  child: Text(releaseActionLabel(resume: widget.resume)),
                )
              else ...[
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('그대로 두기'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('되살리기'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

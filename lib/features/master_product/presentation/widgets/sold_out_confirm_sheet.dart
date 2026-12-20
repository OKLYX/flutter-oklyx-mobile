import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import '../../domain/entities/master_product.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../utils/failure_text.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';

/// Opens the sold-out confirm sheet (FEATURE_2612_13 / D48 · D74 · D22) —
/// web twin `SoldOutConfirmDialog`.
///
/// **Purpose**: warn about stock still left (D48), summarize the sold-out
/// and, on the master detail and the order detail (FEATURE_2612_12 / D28),
/// offer the other masters sharing the actual
/// products (「이 상품들도 품절할까요?」).
/// **File**: lib/features/master_product/presentation/widgets/
///   sold_out_confirm_sheet.dart
///
/// Returns the master ids to sell out ([masters] + checked), or `null` when
/// closed. The caller runs E1.
///
/// **Usage**:
/// ```dart
/// final ids = await showSoldOutConfirmSheet(context,
///     masters: [master], showRelated: true);
/// final bulk = await showSoldOutConfirmSheet(context,
///     masters: chosen, showRelated: false);
/// final ask = await showSoldOutConfirmSheet(context,
///     masters: [master], showRelated: true, question: q);
/// if (ids != null) { /* soldOut(ids) */ }
/// ```
///
/// ⚠️ A master already sold out or stopped cannot be checked (D74 ·
///    FEATURE_2612_17 / D12).
/// ⚠️ The order detail passes [question] (FEATURE_2612_12 / D3 · D28).
/// ❌ Do not call E1 here — the caller saves and shows the result.
Future<List<int>?> showSoldOutConfirmSheet(
  BuildContext context, {
  required List<MasterProduct> masters,
  required bool showRelated,
  String? question,
}) =>
    showAppSheet<List<int>>(
      context,
      builder: (_) => SoldOutConfirmSheet(
        masters: masters,
        showRelated: showRelated,
        question: question,
      ),
    );

/// Body of [showSoldOutConfirmSheet] — open it through that function.
class SoldOutConfirmSheet extends StatefulWidget {
  final List<MasterProduct> masters;
  final bool showRelated;

  /// FEATURE_2612_12 / D3 · D28: the question line on top; set = opened
  /// from the order detail (the buttons stay 「취소」 · 「품절 처리」).
  final String? question;

  const SoldOutConfirmSheet({
    required this.masters,
    required this.showRelated,
    this.question,
    super.key,
  });

  @override
  State<SoldOutConfirmSheet> createState() => _SoldOutConfirmSheetState();
}

class _SoldOutConfirmSheetState extends State<SoldOutConfirmSheet> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();
  final Set<int> _checked = {};

  List<StockWarningLine> _warnings = const [];
  List<RelatedMasterLine> _related = const [];
  bool _isLoading = true;
  String _error = '';
  // Latest preview request — an older answer is dropped.
  int _request = 0;

  List<int> get _ids => [
        for (final m in widget.masters) m.id,
        ..._checked,
      ];

  @override
  void initState() {
    super.initState();
    unawaited(_load(first: true));
  }

  Future<void> _load({required bool first}) async {
    final request = ++_request;
    final res = await _useCase.soldOutPreview(_ids);
    if (!mounted || request != _request) {
      return;
    }
    setState(() {
      res.fold(
        (f) => _error = failureText(f, '불러오지 못했습니다.'),
        (preview) {
          _error = '';
          _warnings = preview.stockWarnings;
          if (first) {
            _related = preview.relatedMasters;
          }
        },
      );
      _isLoading = false;
    });
  }

  void _toggle(int masterId, {required bool on}) {
    setState(() {
      if (on) {
        _checked.add(masterId);
      } else {
        _checked.remove(masterId);
      }
    });
    unawaited(_load(first: false));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warning = stockWarningText(_warnings);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '품절 처리',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (widget.question != null) ...[
                Text(
                  widget.question!,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
              ],
              if (warning != null) ...[
                Text(warning, style: TextStyle(color: scheme.error)),
                const SizedBox(height: 12),
              ],
              Text(soldOutConfirmMessage(widget.masters)),
              if (_isLoading) ...[
                const SizedBox(height: 16),
                const AppBusyLabel('불러오는 중...'),
              ],
              if (widget.showRelated && _related.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  '이 상품들도 품절할까요?',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                for (final r in _related) _relatedRow(context, r),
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('취소'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                onPressed: () => Navigator.of(context).pop(_ids),
                child: const Text('품절 처리'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _relatedRow(BuildContext context, RelatedMasterLine r) {
    final scheme = Theme.of(context).colorScheme;
    final locked = r.stockState == MasterStockState.soldOut ||
        r.stockState == MasterStockState.stopped;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _checked.contains(r.masterId),
          onChanged:
              locked ? null : (v) => _toggle(r.masterId, on: v ?? false),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text.rich(
              TextSpan(
                text: r.masterName,
                children: [
                  TextSpan(
                    text: ' · ${stockModeLabel(r.stockMode)} · '
                        '${r.sharedProductNames.join(', ')} · '
                        '${stockStateLabel(r.stockState)}',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

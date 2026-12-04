import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import '../../domain/entities/master_product.dart';
import '../../domain/usecases/master_product_usecase.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_state_views.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/name_text.dart';

/// Opens the unit stock input sheet (FEATURE_2612_03 / R14).
///
/// **Purpose**: one number per component product of an actual-stock master.
/// Used by the detail header release, the mode card and the channel stock
/// page.
/// **File**: lib/features/master_product/presentation/widgets/
///   unit_stock_sheet.dart
///
/// Returns the entered lines, or `null` when closed. The caller saves them.
///
/// **Usage**:
/// ```dart
/// final units = await showUnitStockSheet(context,
///     masterId: id, submitLabel: label);
/// if (units != null) { /* saveUnitStocks(id, units, release: true) */ }
/// ```
///
/// ⚠️ Prefill = the stock-in balance when stock link is on and it is > 0,
///    otherwise blank (R14).
/// ❌ Do not save to the server inside this sheet.
Future<List<MasterUnitInput>?> showUnitStockSheet(
  BuildContext context, {
  required int masterId,
  required String submitLabel,
}) =>
    showAppSheet<List<MasterUnitInput>>(
      context,
      builder: (_) =>
          UnitStockSheet(masterId: masterId, submitLabel: submitLabel),
    );

/// Body of [showUnitStockSheet] — open it through that function.
class UnitStockSheet extends StatefulWidget {
  final int masterId;
  final String submitLabel;

  const UnitStockSheet({
    required this.masterId,
    required this.submitLabel,
    super.key,
  });

  @override
  State<UnitStockSheet> createState() => _UnitStockSheetState();
}

class _UnitStockSheetState extends State<UnitStockSheet> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();
  // One controller per component product id.
  final Map<int, TextEditingController> _controllers = {};

  List<MasterUnitStockLine> _lines = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final res = await _useCase.getUnitStocks(widget.masterId);
    if (!mounted) {
      return;
    }
    setState(() {
      res.fold(
        (_) => _error = '낱개 재고를 불러오지 못했습니다.',
        (stocks) {
          _lines = stocks.components;
          for (final l in stocks.components) {
            final balance = l.balance;
            _controllers[l.productId] = TextEditingController(
              text: stocks.stockLinked && balance != null && balance > 0
                  ? '$balance'
                  : '',
            );
          }
        },
      );
      _isLoading = false;
    });
  }

  bool get _complete =>
      _lines.isNotEmpty &&
      _lines.every((l) => _controllers[l.productId]!.text.isNotEmpty);

  void _submit() => Navigator.of(context).pop([
        for (final l in _lines)
          MasterUnitInput(
            productId: l.productId,
            unitStock: int.parse(_controllers[l.productId]!.text),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '낱개 재고 입력',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_error.isNotEmpty) ...[
                AppErrorBox(message: _error),
                const SizedBox(height: 12),
              ],
              if (_isLoading)
                const SizedBox(
                  height: 128,
                  child: Center(child: AppBusyLabel('불러오는 중...', size: 24)),
                ),
              for (final l in _lines) ...[
                _row(context, l),
                const SizedBox(height: 12),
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
                onPressed: _complete ? _submit : null,
                child: Text(widget.submitLabel),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, MasterUnitStockLine l) {
    final scheme = Theme.of(context).colorScheme;
    final balance = l.balance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: NameText(
                name: l.productName ?? '물품 #${l.productId}',
                kind: NameKind.product,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 96,
              child: TextField(
                controller: _controllers[l.productId],
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ],
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '지금 ${l.unitStock ?? 0}개'
          '${balance != null ? ' · 입고 잔량 $balance개' : ''}',
          style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

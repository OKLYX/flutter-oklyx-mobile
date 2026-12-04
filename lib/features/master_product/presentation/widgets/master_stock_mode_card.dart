import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../../domain/entities/master_product.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../utils/failure_text.dart';
import 'unit_stock_sheet.dart';
import 'package:flutter_oklyn_mobile/shared/themes/app_colors.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_confirm_dialog.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_state_views.dart';

// Button keys (which one shows the busy label).
const String _keyUnits = 'units';
const String _keyToActual = 'to-actual';
const String _keyToAlways = 'to-always';

/// Stock mode card of the master detail option block (FEATURE_2612_03 /
/// D24 · D38 · D44 · D47 ②) — web twin `MasterStockPanel`.
///
/// **File**: lib/features/master_product/presentation/widgets/
///   master_stock_mode_card.dart
///
/// Shows the mode, the component lines (unit stock for actual, shortage
/// only for always-stocked) and the mode buttons. Success = result dialog,
/// then [onChanged] (the page reloads the master).
///
/// ⚠️ Shortage text comes from `shortageLabel` only (R23).
/// ❌ Do not compute the sold-out state here — `soldOutStateOf` only.
class MasterStockModeCard extends StatefulWidget {
  final MasterProduct master;
  final Future<void> Function() onChanged;

  const MasterStockModeCard({
    required this.master,
    required this.onChanged,
    super.key,
  });

  @override
  State<MasterStockModeCard> createState() => _MasterStockModeCardState();
}

class _MasterStockModeCardState extends State<MasterStockModeCard> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();

  bool _busy = false;
  String? _pressed;
  String _error = '';

  Future<void> _run(
    String key,
    Future<Either<Failure, MasterStockResult>> Function() call,
  ) async {
    setState(() {
      _busy = true;
      _pressed = key;
      _error = '';
    });
    final res = await call();
    if (!mounted) {
      return;
    }
    final failure = res.fold((f) => f, (_) => null);
    if (failure != null) {
      setState(() {
        _error = failureText(failure, '저장에 실패했습니다.');
        _busy = false;
        _pressed = null;
      });
      return;
    }
    final result = res.toNullable()!;
    setState(() {
      _busy = false;
      _pressed = null;
    });
    await showAppConfirmDialog(
      context,
      title: '처리 결과',
      message: masterStockResultLines([result]).join('\n'),
      showCancel: false,
    );
    if (!mounted) {
      return;
    }
    await widget.onChanged();
  }

  Future<void> _handleUnits() async {
    final master = widget.master;
    final units = await showUnitStockSheet(
      context,
      masterId: master.id,
      submitLabel: '저장',
    );
    if (units == null || !mounted) {
      return;
    }
    await _run(
      _keyUnits,
      () => _useCase.saveUnitStocks(master.id, units, release: false),
    );
  }

  Future<void> _handleToActual() async {
    final master = widget.master;
    if (soldOutStateOf(master.options) == MasterSoldOutState.soldOut) {
      final ok = await showAppConfirmDialog(
        context,
        title: '재고 관리 방식',
        message: '품절 중인 마스터라 낱개 재고를 0 으로 두고 실제 재고 모드로 바꿉니다. '
            '풀 때 낱개 재고를 입력하세요.',
        confirmText: '실제 재고 모드로 바꾸기',
      );
      if (!ok || !mounted) {
        return;
      }
      await _run(
        _keyToActual,
        () => _useCase.changeStockMode(master.id, MasterStockMode.actual),
      );
      return;
    }
    final units = await showUnitStockSheet(
      context,
      masterId: master.id,
      submitLabel: '실제 재고 모드로 바꾸기',
    );
    if (units == null || !mounted) {
      return;
    }
    await _run(
      _keyToActual,
      () => _useCase.changeStockMode(
        master.id,
        MasterStockMode.actual,
        units: units,
      ),
    );
  }

  Future<void> _handleToAlways() async {
    final master = widget.master;
    final ok = await showAppConfirmDialog(
      context,
      title: '재고 관리 방식',
      message: '상시 입고 모드로 바꾸면 품절이 아닌 옵션은 '
          '9999개로 바로 마켓에 나갑니다.',
      confirmText: '상시 입고 모드로 바꾸기',
    );
    if (!ok || !mounted) {
      return;
    }
    await _run(
      _keyToAlways,
      () => _useCase.changeStockMode(master.id, MasterStockMode.alwaysStocked),
    );
  }

  Widget _button(String key, String label, VoidCallback onPressed) =>
      OutlinedButton(
        onPressed: _busy ? null : onPressed,
        style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
        child: _pressed == key
            ? const AppBusyLabel('처리 중...')
            : Text(label),
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final master = widget.master;
    final actual = master.stockMode == MasterStockMode.actual;
    final lines = <Widget>[];
    for (final c in master.components) {
      final shortage = shortageLabel(c.shortUnits);
      if (!actual && shortage == null) {
        continue;
      }
      lines.add(Text.rich(
        TextSpan(
          text: actual
              ? '${c.productName} 낱개 ${c.unitStock ?? 0}개'
              : c.productName,
          children: [
            if (shortage != null)
              TextSpan(
                text: ' · $shortage',
                style: const TextStyle(
                  color: AppColors.cancelBadgeForeground,
                ),
              ),
          ],
        ),
        style: const TextStyle(fontSize: 14),
      ));
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: '재고 관리 방식: ',
              children: [
                TextSpan(
                  text: stockModeLongLabel(master.stockMode),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 14),
          ),
          for (final line in lines) ...[
            const SizedBox(height: 4),
            line,
          ],
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 8),
            AppErrorBox(message: _error),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: actual
                ? [
                    _button(_keyUnits, '낱개 재고 고치기', _handleUnits),
                    _button(_keyToAlways, '상시 입고 모드로 바꾸기', _handleToAlways),
                  ]
                : [
                    _button(_keyToActual, '실제 재고 모드로 바꾸기', _handleToActual),
                  ],
          ),
        ],
      ),
    );
  }
}

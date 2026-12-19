import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';

import 'package:flutter_oklyn_mobile/config/router/routes.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import '../../domain/entities/master_product.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../master_route_args.dart';
import '../utils/failure_text.dart';
import 'actual_stock_on_sheet.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_card.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_confirm_dialog.dart';

/// Product detail 「실제 재고」 card — turn on (E8 · E9), switch method
/// (E13), turn off (E10 · E11) (FEATURE_2612_13 / D29 · D31 · D34).
///
/// **Purpose**: shows whether the product is actual stock, its number
/// (one total or one line per seller), the masters using it, and turns it
/// on, switches the method or turns it off — web twin of the product detail
/// actual stock card.
/// **File**: lib/features/master_product/presentation/widgets/
///   product_actual_stock_card.dart
///
/// **Usage**:
/// ```dart
/// ProductActualStockCard(productId: product.id)
/// ```
///
/// ⚠️ Loads on its own — a failed load hides only this card's body, not the
///    product detail.
/// ❌ Do not compute stock numbers here — show ProductActualStock as sent.
class ProductActualStockCard extends StatefulWidget {
  final int productId;

  const ProductActualStockCard({required this.productId, super.key});

  @override
  State<ProductActualStockCard> createState() =>
      _ProductActualStockCardState();
}

class _ProductActualStockCardState extends State<ProductActualStockCard> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();

  ProductActualStock? _data;
  bool _busy = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final res = await _useCase.getProductActualStock(widget.productId);
    if (!mounted) {
      return;
    }
    setState(() {
      res.fold(
        (f) => _error = failureText(f, '실제 재고를 불러오지 못했습니다.'),
        (data) {
          _data = data;
          _error = '';
        },
      );
    });
  }

  /// One master line — name · mode · sold-out state (T13).
  static String _masterLine(ActualStockMasterLine m) =>
      '${m.masterName} · ${stockModeLabel(m.stockMode)} · '
      '${stockStateLabel(m.stockState)}';

  Future<void> _showResults(List<MasterStockResult> results) async {
    await showAppConfirmDialog(
      context,
      title: '처리 결과',
      message: masterStockResultLines(results).join('\n'),
      showCancel: false,
    );
    if (!mounted) {
      return;
    }
    await _load();
  }

  Future<void> _handleTurnOn() async {
    final results = await showActualStockOnSheet(
      context,
      productIds: [widget.productId],
    );
    if (results == null || !mounted) {
      return;
    }
    await _showResults(results);
  }

  Future<void> _handleMethod(
    ProductActualStock data, {
    required bool perSeller,
  }) async {
    if (perSeller == data.perSeller) {
      return;
    }
    final confirmed = await showAppConfirmDialog(
      context,
      title: '실제 재고',
      message: [
        '함께 바뀌는 마스터',
        for (final m in data.masters) _masterLine(m),
      ].join('\n'),
      confirmText: perSeller ? '판매자별' : '판매자 통합',
    );
    if (!confirmed || !mounted) {
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    final res = await _useCase.changeActualStockMethod(
      widget.productId,
      perSeller: perSeller,
    );
    await _afterSave(res);
  }

  Future<void> _handleTurnOff() async {
    setState(() {
      _busy = true;
      _error = '';
    });
    final preview =
        await _useCase.actualStockOffPreview([widget.productId]);
    if (!mounted) {
      return;
    }
    final masters = preview.fold<List<ActualStockMasterLine>?>(
      (f) {
        setState(() {
          _error = failureText(f, '저장에 실패했습니다.');
          _busy = false;
        });
        return null;
      },
      (p) => p.masters,
    );
    if (masters == null) {
      return;
    }
    final confirmed = await showAppConfirmDialog(
      context,
      title: '실제 재고',
      message: [
        '함께 바뀌는 마스터',
        for (final m in masters)
          if (m.becomesAlwaysStocked)
            '${_masterLine(m)} (상시 입고가 됨)'
          else
            _masterLine(m),
      ].join('\n'),
      confirmText: '실제 재고 끄기',
      isDangerous: true,
    );
    if (!mounted) {
      return;
    }
    if (!confirmed) {
      setState(() => _busy = false);
      return;
    }
    final res = await _useCase.turnOffActualStock(
      [widget.productId],
      reviveChannelPauses: false,
    );
    await _afterSave(res);
  }

  /// Shows the save failure in the card, or the result dialog then reloads.
  Future<void> _afterSave(
    Either<Failure, List<MasterStockResult>> res,
  ) async {
    if (!mounted) {
      return;
    }
    final results = res.fold<List<MasterStockResult>?>(
      (f) {
        _error = failureText(f, '저장에 실패했습니다.');
        return null;
      },
      (r) => r,
    );
    setState(() => _busy = false);
    if (results != null) {
      await _showResults(results);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final data = _data;
    const titleStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('실제 재고', style: titleStyle),
          const SizedBox(height: 8),
          if (data == null && _error.isEmpty)
            const AppBusyLabel('불러오는 중...'),
          if (data != null && !data.actualStock)
            OutlinedButton(
              onPressed: _busy ? null : _handleTurnOn,
              child: const Text('실제 재고로 관리'),
            ),
          if (data != null && data.actualStock) ..._onBody(context, data),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(_error, style: TextStyle(color: scheme.error)),
          ],
        ],
      ),
    );
  }

  List<Widget> _onBody(BuildContext context, ProductActualStock data) {
    final scheme = Theme.of(context).colorScheme;
    final hintStyle = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    const subTitleStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    return [
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('판매자 통합')),
          ButtonSegment(value: true, label: Text('판매자별')),
        ],
        selected: {data.perSeller},
        onSelectionChanged: _busy
            ? null
            : (v) => _handleMethod(data, perSeller: v.first),
      ),
      const SizedBox(height: 12),
      if (!data.perSeller) Text('${data.unitStock ?? 0}개'),
      if (data.perSeller && data.sellerStocks.isEmpty) const Text('0개'),
      if (data.perSeller)
        for (final l in data.sellerStocks)
          Text('${l.sellerName} ${l.unitStock}개'),
      const SizedBox(height: 4),
      Text('입출고 화면의 조정으로 고칩니다', style: hintStyle),
      if (data.masters.isNotEmpty) ...[
        const SizedBox(height: 12),
        const Text('함께 쓰는 마스터', style: subTitleStyle),
        const SizedBox(height: 4),
        for (final m in data.masters)
          InkWell(
            onTap: () => context.goNamed(
              Routes.masterProductDetail,
              pathParameters: {'id': '${m.masterId}'},
              extra: const MasterDetailArgs(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(_masterLine(m)),
            ),
          ),
      ],
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _busy ? null : _handleTurnOff,
        child: const Text('실제 재고 끄기'),
      ),
    ];
  }
}

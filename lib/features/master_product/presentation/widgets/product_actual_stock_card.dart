import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';

import 'package:flutter_oklyn_mobile/config/router/routes.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/get_sellers_usecase.dart';
import 'package:flutter_oklyn_mobile/features/settlement/presentation/utils/settlement_format.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/presentation/widgets/fill_flow_sheet.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/entities/stock_enums.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/entities/stock_movement.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/get_balances_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/record_movement_usecase.dart';
import '../../domain/entities/master_product.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../logic/seller_stock_rows.dart';
import '../master_route_args.dart';
import '../utils/failure_text.dart';
import 'actual_stock_on_sheet.dart';
import 'product_seller_stock_list.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_card.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_confirm_dialog.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';

/// Product detail 「재고」 card — the stock mode with the button to the other
/// mode (FEATURE_2612_15 / D1 · D2), the total and the ledger balance per
/// seller with [조정] (FEATURE_2612_14 / D1 · D3 · D14), and actual stock: turn
/// on (E8 · E9), switch method (E13), turn off (E10 · E11) (FEATURE_2612_13 /
/// D29 · D31 · D34).
///
/// **Purpose**: names the stock mode of the product and puts the button to the
/// other mode next to it; shows the ledger balance of every seller — for every
/// product, actual stock or not — and records an adjustment (+n / -n) on a
/// seller line. For an actual stock product it also shows 「팔 수 있는 수량」 (one
/// total or one line per seller) and the masters using it, and it turns
/// actual stock on, switches the method or turns it off — web twin of the
/// product detail stock card.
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
/// ⚠️ The mode shown is the product's own actualStock, not a master's
///    stockMode.
/// ❌ Do not compute stock numbers here — show ProductActualStock as sent, and
///    the seller lines as the ledger balance (StockBalance) as sent.
///    「전체 재고」 is only the sum of the lines shown (sellerStockTotal).
class ProductActualStockCard extends StatefulWidget {
  final int productId;

  const ProductActualStockCard({required this.productId, super.key});

  @override
  State<ProductActualStockCard> createState() =>
      _ProductActualStockCardState();
}

class _ProductActualStockCardState extends State<ProductActualStockCard> {
  /// The turn-off button and its confirm button (FEATURE_2612_15 / D2).
  static const String _turnOffLabel = '상시 입고 모드로 관리';

  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();
  final GetBalancesUseCase _balancesUseCase = getIt<GetBalancesUseCase>();
  final GetSellersUseCase _sellersUseCase = getIt<GetSellersUseCase>();
  final RecordMovementUseCase _recordUseCase = getIt<RecordMovementUseCase>();

  ProductActualStock? _data;
  List<SellerStockRow> _rows = const [];
  int? _openSellerId;
  bool _busy = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final (stockRes, balancesRes, sellersRes) = await (
      _useCase.getProductActualStock(widget.productId),
      _balancesUseCase(productId: widget.productId),
      _sellersUseCase(),
    ).wait;
    if (!mounted) {
      return;
    }
    final loaded = stockRes.flatMap(
      (data) => balancesRes.flatMap(
        (balances) => sellersRes.map(
          (sellers) => (data, sellerStockRows(sellers, balances)),
        ),
      ),
    );
    setState(() {
      loaded.fold(
        (f) => _error = failureText(f, '재고를 불러오지 못했습니다.'),
        (r) {
          _data = r.$1;
          _rows = r.$2;
          _error = '';
        },
      );
    });
  }

  /// One form at a time — the same line closes, another line opens (R4).
  void _handleAdjustToggle(int sellerId) {
    setState(() {
      _openSellerId = _openSellerId == sellerId ? null : sellerId;
    });
  }

  /// Records one adjustment dated today, then reloads and runs the
  /// 「채울까요?」 flow. A failure keeps the form and its typed values.
  Future<void> _handleAdjust(
    int sellerId,
    int quantity,
    StockReason? reason,
    String reasonNote,
  ) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final res = await _recordUseCase(
      productId: widget.productId,
      sellerId: sellerId,
      movementType: StockMovementType.adjust,
      quantity: quantity,
      reason: reason,
      reasonNote: reasonNote,
      movedOn: toDateText(DateTime.now()),
    );
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    final movement = res.fold<StockMovement?>(
      (f) {
        showErrorToast(context, failureText(f, '재고 반영에 실패했습니다.'));
        return null;
      },
      (m) => m,
    );
    if (movement == null) {
      return;
    }
    setState(() => _openSellerId = null);
    showSuccessToast(context, '조정 반영했습니다');
    await _load();
    if (!mounted) {
      return;
    }
    await showFillFlow(context, [movement.id]);
    if (!mounted) {
      return;
    }
    // Filling moves balances between sellers (R6).
    await _load();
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
      confirmText: _turnOffLabel,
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
          const Text('재고', style: titleStyle),
          const SizedBox(height: 8),
          if (data == null && _error.isEmpty)
            const AppBusyLabel('불러오는 중...'),
          if (data != null) ...[
            _buildModeRow(data),
            const SizedBox(height: 12),
            ProductSellerStockList(
              rows: _rows,
              openSellerId: _openSellerId,
              busy: _busy,
              onToggle: _handleAdjustToggle,
              onSubmit: _handleAdjust,
            ),
          ],
          if (data != null && data.actualStock) ..._onBody(context, data),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(_error, style: TextStyle(color: scheme.error)),
          ],
        ],
      ),
    );
  }

  Widget _buildModeRow(ProductActualStock data) => Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            data.actualStock
                ? '재고 관리 모드 : 실재고 관리중'
                : '재고 관리 모드 : 상시 입고 가능',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          if (data.actualStock)
            OutlinedButton(
              onPressed: _busy ? null : _handleTurnOff,
              child: const Text(_turnOffLabel),
            )
          else
            OutlinedButton(
              onPressed: _busy ? null : _handleTurnOn,
              child: const Text('실제 재고로 관리'),
            ),
        ],
      );

  List<Widget> _onBody(BuildContext context, ProductActualStock data) {
    const subTitleStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    return [
      const SizedBox(height: 12),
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
      if (!data.perSeller) Text('팔 수 있는 수량 ${data.unitStock ?? 0}개'),
      if (data.perSeller && data.sellerStocks.isEmpty)
        const Text('팔 수 있는 수량 0개'),
      if (data.perSeller && data.sellerStocks.isNotEmpty) ...[
        const Text('팔 수 있는 수량'),
        for (final l in data.sellerStocks)
          Text('${l.sellerName} ${l.unitStock}개'),
      ],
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
    ];
  }
}

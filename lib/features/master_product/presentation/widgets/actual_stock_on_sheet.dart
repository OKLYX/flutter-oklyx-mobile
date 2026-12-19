import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import '../../domain/entities/master_product.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../utils/failure_text.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';

/// Opens the turn-on sheet of actual stock (FEATURE_2612_13 / D28 ~ D30 ·
/// D45 · D79 · D80 ①) — web twin `ActualStockOnDialog`.
///
/// **Purpose**: turn the given products on as actual stock — pick
/// 「판매자 통합」 / 「판매자별」, see the masters that change with them and,
/// when stock link is off, enter a counted number per seller.
/// **File**: lib/features/master_product/presentation/widgets/
///   actual_stock_on_sheet.dart
///
/// Returns the results of E9, or `null` when closed. Used by the master
/// detail header and the product detail card.
///
/// **Usage**:
/// ```dart
/// final results = await showActualStockOnSheet(context,
///     productIds: checked, currentMasterId: master.id);
/// final fromProduct = await showActualStockOnSheet(context,
///     productIds: [productId]);
/// if (results != null) { /* show result lines, reload */ }
/// ```
///
/// ⚠️ Only changed seller numbers are sent as `counts` (D45 · D80 ①).
/// ❌ Do not add a turn-off or method switch here — product screen only.
Future<List<MasterStockResult>?> showActualStockOnSheet(
  BuildContext context, {
  required List<int> productIds,
  int? currentMasterId,
}) =>
    showAppSheet<List<MasterStockResult>>(
      context,
      builder: (_) => ActualStockOnSheet(
        productIds: productIds,
        currentMasterId: currentMasterId,
      ),
    );

/// Body of [showActualStockOnSheet] — open it through that function.
class ActualStockOnSheet extends StatefulWidget {
  final List<int> productIds;
  final int? currentMasterId;

  const ActualStockOnSheet({
    required this.productIds,
    this.currentMasterId,
    super.key,
  });

  @override
  State<ActualStockOnSheet> createState() => _ActualStockOnSheetState();
}

class _ActualStockOnSheetState extends State<ActualStockOnSheet> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();
  // One controller per seller line ('sellerId:productId').
  final Map<String, TextEditingController> _controllers = {};

  ActualStockOnPreview? _preview;
  bool _isLoading = true;
  bool _perSeller = false;
  bool _saving = false;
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

  static String _key(SellerBalanceLine l) => '${l.sellerId}:${l.productId}';

  Future<void> _load() async {
    final res = await _useCase.actualStockOnPreview(widget.productIds);
    if (!mounted) {
      return;
    }
    setState(() {
      res.fold(
        (f) => _error = failureText(f, '불러오지 못했습니다.'),
        (preview) {
          _preview = preview;
          for (final l in preview.sellers) {
            _controllers[_key(l)] =
                TextEditingController(text: l.onHand.toString());
          }
        },
      );
      _isLoading = false;
    });
  }

  /// Counted lines that differ from the ledger balance (stock link off).
  List<ActualStockCount> get _counts {
    final preview = _preview;
    if (preview == null || preview.stockLinked) {
      return const [];
    }
    final counts = <ActualStockCount>[];
    for (final l in preview.sellers) {
      final quantity = int.tryParse(_controllers[_key(l)]!.text);
      if (quantity != null && quantity != l.onHand) {
        counts.add(ActualStockCount(
          productId: l.productId,
          sellerId: l.sellerId,
          quantity: quantity,
        ));
      }
    }
    return counts;
  }

  bool get _complete {
    final preview = _preview;
    if (preview == null) {
      return false;
    }
    if (preview.stockLinked) {
      return true;
    }
    return preview.sellers
        .every((l) => int.tryParse(_controllers[_key(l)]!.text) != null);
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _error = '';
    });
    final res = await _useCase.turnOnActualStock(
      widget.productIds,
      perSeller: _perSeller,
      counts: _counts,
    );
    if (!mounted) {
      return;
    }
    res.fold(
      (f) => setState(() {
        _error = failureText(f, '저장에 실패했습니다.');
        _saving = false;
      }),
      (results) => Navigator.of(context).pop(results),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final preview = _preview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '실제 재고로 관리',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_isLoading)
                const SizedBox(
                  height: 128,
                  child: Center(child: AppBusyLabel('불러오는 중...', size: 24)),
                ),
              if (preview != null) ..._body(context, preview),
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
                onPressed: _complete && !_saving ? _submit : null,
                child: _saving
                    ? const AppBusyLabel('켜기')
                    : const Text('켜기'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _body(BuildContext context, ActualStockOnPreview preview) {
    final scheme = Theme.of(context).colorScheme;
    final others = preview.masters
        .where((m) => m.masterId != widget.currentMasterId)
        .toList();
    final changed = _counts.length;
    const titleStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    return [
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('판매자 통합')),
          ButtonSegment(value: true, label: Text('판매자별')),
        ],
        selected: {_perSeller},
        onSelectionChanged: _saving
            ? null
            : (v) => setState(() => _perSeller = v.first),
      ),
      const SizedBox(height: 16),
      for (final p in preview.products)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(p.productName),
        ),
      if (others.isNotEmpty) ...[
        const SizedBox(height: 16),
        const Text('함께 바뀌는 상품', style: titleStyle),
        const SizedBox(height: 4),
        for (final m in others)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${m.masterName} · ${stockModeLabel(m.stockMode)} · '
              '${stockStateLabel(m.stockState)}',
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
          ),
      ],
      if (!preview.stockLinked && preview.sellers.isNotEmpty) ...[
        const SizedBox(height: 16),
        for (final l in preview.sellers) ...[
          _sellerRow(preview, l),
          const SizedBox(height: 8),
        ],
        if (changed > 0)
          Text(
            '입출고 장부에 조정 $changed개로 기록됩니다',
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
      ],
    ];
  }

  Widget _sellerRow(ActualStockOnPreview preview, SellerBalanceLine l) {
    final product = preview.products
        .where((p) => p.productId == l.productId)
        .map((p) => p.productName)
        .firstOrNull;
    return Row(
      children: [
        Expanded(
          child: Text(
            product == null ? l.sellerName : '${l.sellerName} · $product',
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 96,
          child: TextField(
            controller: _controllers[_key(l)],
            enabled: !_saving,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/entities/stock_enums.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';
import '../logic/seller_stock_rows.dart';

/// Submits one adjustment — [quantity] keeps its sign.
typedef SellerStockAdjustCallback = void Function(
  int sellerId,
  int quantity,
  StockReason? reason,
  String reasonNote,
);

/// 「전체 재고」 and, indented under it, the seller lines of the product detail
/// 「재고」 card, each with an [조정] form (FEATURE_2612_14 / D1 · D3 · D14 ·
/// FEATURE_2612_15 / D3 · D5).
///
/// **Purpose**: shows the stock ledger balance of every seller and opens the
/// adjustment form right under the line whose [조정] was pressed. It calls no
/// API — the parent loads the rows and records the adjustment.
/// **File**: lib/features/master_product/presentation/widgets/
///   product_seller_stock_list.dart
///
/// **Usage**:
/// ```dart
/// ProductSellerStockList(
///   rows: _rows,
///   openSellerId: _openSellerId,
///   busy: _busy,
///   onToggle: _handleAdjustToggle,
///   onSubmit: _handleAdjust,
/// )
/// ```
///
/// ⚠️ The number is the ledger balance, and the typed value is the change
///    (+n / -n), not the new balance.
/// ⚠️ The 「판매자 미정」 line has no [조정] button.
/// ❌ Do not add a field for the current count.
class ProductSellerStockList extends StatelessWidget {
  final List<SellerStockRow> rows;
  final int? openSellerId;
  final bool busy;
  final ValueChanged<int> onToggle;
  final SellerStockAdjustCallback onSubmit;

  const ProductSellerStockList({
    required this.rows,
    required this.openSellerId,
    required this.busy,
    required this.onToggle,
    required this.onSubmit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = sellerStockTotal(rows);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            '전체 재고 $total개',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: total < 0 ? scheme.error : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final row in rows) ...[
                _buildRow(context, row),
                if (!row.undecided && row.sellerId == openSellerId)
                  _AdjustForm(
                    key: ValueKey(row.sellerId),
                    sellerId: row.sellerId,
                    busy: busy,
                    onClose: () => onToggle(row.sellerId),
                    onSubmit: onSubmit,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, SellerStockRow row) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${row.sellerName} ${row.onHand}개',
              style: row.onHand < 0 ? TextStyle(color: scheme.error) : null,
            ),
          ),
          if (!row.undecided) ...[
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: busy ? null : () => onToggle(row.sellerId),
              child: const Text('조정'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Quantity · reason · note · [반영] · [닫기] of one seller line, in a gray box.
/// [닫기] drops the typed values without asking (FEATURE_2612_15 / D5).
class _AdjustForm extends StatefulWidget {
  final int sellerId;
  final bool busy;
  final VoidCallback onClose;
  final SellerStockAdjustCallback onSubmit;

  const _AdjustForm({
    required this.sellerId,
    required this.busy,
    required this.onClose,
    required this.onSubmit,
    super.key,
  });

  @override
  State<_AdjustForm> createState() => _AdjustFormState();
}

class _AdjustFormState extends State<_AdjustForm> {
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  StockReason? _reason;

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleReasonChanged(StockReason? value) {
    setState(() {
      _reason = value;
      if (value != StockReason.etc) {
        _noteController.clear();
      }
    });
  }

  /// Only the quantity is checked here — the server refuses a missing reason
  /// or note and its text is shown as sent (R5).
  void _handleSubmit() {
    final quantity = int.tryParse(_qtyController.text.trim());
    if (quantity == null || quantity == 0) {
      showInputNoticeToast(context, '수량을 입력하세요.');
      return;
    }
    widget.onSubmit(
      widget.sellerId,
      quantity,
      _reason,
      _reason == StockReason.etc ? _noteController.text.trim() : '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = widget.busy;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _qtyController,
            autofocus: true,
            enabled: !busy,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
            ],
            decoration: const InputDecoration(
              labelText: '수량',
              helperText: '실사 차이는 음수로 입력할 수 있습니다',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<StockReason>(
            initialValue: _reason,
            isExpanded: true,
            hint: const Text('선택'),
            decoration: const InputDecoration(labelText: '사유'),
            items: [
              for (final r in StockReason.forType(StockMovementType.adjust))
                DropdownMenuItem(value: r, child: Text(r.label)),
            ],
            onChanged: busy ? null : _handleReasonChanged,
          ),
          if (_reason == StockReason.etc) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              enabled: !busy,
              decoration: const InputDecoration(labelText: '메모 (필수)'),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: busy ? null : _handleSubmit,
                  child: busy
                      ? const AppBusyLabel('반영 중...')
                      : const Text('반영'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: busy ? null : widget.onClose,
                child: const Text('닫기'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

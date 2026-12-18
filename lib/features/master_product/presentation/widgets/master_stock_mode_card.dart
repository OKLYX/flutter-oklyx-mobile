import 'package:flutter/material.dart';

import '../../domain/entities/master_product.dart';
import '../logic/master_stock_format.dart';
import 'actual_stock_on_sheet.dart';
import 'package:flutter_oklyn_mobile/shared/themes/app_colors.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_confirm_dialog.dart';

/// Actual stock card of the master detail option block (FEATURE_2612_13 /
/// D79 ① · D35 · D39 · D28) — web twin `MasterStockPanel`.
///
/// **Purpose**: shows each component's stock mode (「실제 재고 · 판매자 통합」 ·
/// 「실제 재고 · 판매자별」 · 「상시 입고」), its actual stock and shortage,
/// and turns checked products on.
/// **File**: lib/features/master_product/presentation/widgets/
///   master_stock_mode_card.dart
///
/// **Usage**:
/// ```dart
/// MasterStockModeCard(master: master, onChanged: _load)
/// ```
///
/// Success = result dialog, then [onChanged] (the page reloads the master).
///
/// ⚠️ An actual product has no checkbox and no number input — fixed through
///    the stock ledger, turned off on the product screen (D35 · D39).
/// ❌ Do not add a master-level stock mode switch (D35).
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
  Set<int> _checked = {};

  @override
  void initState() {
    super.initState();
    _checked = _initialChecks(widget.master);
  }

  @override
  void didUpdateWidget(covariant MasterStockModeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.master.id != widget.master.id) {
      _checked = _initialChecks(widget.master);
    }
  }

  /// D28: an always-stocked master starts with every off product checked;
  /// an actual master starts with none.
  static Set<int> _initialChecks(MasterProduct master) =>
      master.stockMode == MasterStockMode.alwaysStocked
          ? {
              for (final c in master.components)
                if (!c.actualStock) c.productId,
            }
          : <int>{};

  Future<void> _handleTurnOn() async {
    final results = await showActualStockOnSheet(
      context,
      productIds: [
        for (final c in widget.master.components)
          if (!c.actualStock && _checked.contains(c.productId)) c.productId,
      ],
      currentMasterId: widget.master.id,
    );
    if (results == null || !mounted) {
      return;
    }
    await showAppConfirmDialog(
      context,
      title: '처리 결과',
      message: masterStockResultLines(results).join('\n'),
      showCancel: false,
    );
    if (!mounted) {
      return;
    }
    await widget.onChanged();
  }

  Widget _line(MasterComponent c) {
    final shortage = shortageLabel(c.shortUnits);
    final stock = componentStockText(c);
    final text = Text.rich(
      TextSpan(
        text: c.productName,
        children: [
          TextSpan(text: ' · ${componentStockModeLabel(c)}'),
          if (stock != null) TextSpan(text: ' · $stock'),
          if (shortage != null)
            TextSpan(
              text: ' · $shortage',
              style: const TextStyle(color: AppColors.cancelBadgeForeground),
            ),
        ],
      ),
      style: const TextStyle(fontSize: 14),
    );
    if (c.actualStock) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: text,
      );
    }
    return Row(
      children: [
        Checkbox(
          value: _checked.contains(c.productId),
          onChanged: (v) => setState(() {
            if (v ?? false) {
              _checked.add(c.productId);
            } else {
              _checked.remove(c.productId);
            }
          }),
        ),
        Expanded(child: text),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final master = widget.master;
    final hasOn = master.components.any((c) => c.actualStock);
    final hasOff = master.components.any((c) => !c.actualStock);
    final anyChecked = master.components
        .any((c) => !c.actualStock && _checked.contains(c.productId));
    final hintStyle = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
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
          const SizedBox(height: 4),
          for (final c in master.components) _line(c),
          if (hasOn) ...[
            const SizedBox(height: 8),
            Text('입출고 화면의 조정으로 고칩니다', style: hintStyle),
            Text('끄기는 물품 화면에서', style: hintStyle),
          ],
          if (hasOff) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: anyChecked ? _handleTurnOn : null,
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('실제 재고로 관리'),
            ),
          ],
        ],
      ),
    );
  }
}

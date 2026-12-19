import 'package:flutter/material.dart';

import '../../domain/entities/master_product.dart';
import '../logic/master_stock_format.dart';
import 'package:flutter_oklyn_mobile/shared/themes/app_colors.dart';

/// Actual stock card of the master detail option block (FEATURE_2612_13 /
/// D79 ① · D35 · D39 · D28) — web twin `MasterStockPanel`.
///
/// **Purpose**: shows each component's stock mode (「실제 재고 · 판매자 통합」 ·
/// 「실제 재고 · 판매자별」 · 「상시 입고」), its actual stock and shortage.
/// The turn-on button sits in the detail header (FEATURE_2612_12 / D12 ·
/// D13).
/// **File**: lib/features/master_product/presentation/widgets/
///   master_stock_mode_card.dart
///
/// **Usage**:
/// ```dart
/// MasterStockModeCard(master: master)
/// ```
///
/// ⚠️ No checkbox and no number input — the header picks products to turn
///    on, the stock ledger fixes numbers, the product screen turns them off
///    (D35 · D39).
/// ❌ Do not add a master-level stock mode switch (D35).
class MasterStockModeCard extends StatelessWidget {
  final MasterProduct master;

  const MasterStockModeCard({required this.master, super.key});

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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasOn = master.components.any((c) => c.actualStock);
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
        ],
      ),
    );
  }
}

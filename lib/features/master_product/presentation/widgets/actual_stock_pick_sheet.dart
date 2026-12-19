import 'package:flutter/material.dart';

import '../../domain/entities/master_product.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';

/// Opens the off-product picker of the master detail header
/// [실제 재고로 관리] (FEATURE_2612_12 / D12) — web twin
/// `ActualStockPickDialog`.
///
/// **Purpose**: pick the always-stocked products of the master to turn on
/// as actual stock. Returns the checked product ids, or `null` when closed.
/// **File**: lib/features/master_product/presentation/widgets/
///   actual_stock_pick_sheet.dart
///
/// **Usage**:
/// ```dart
/// final ids = await showActualStockPickSheet(context, master: master);
/// if (ids != null) { /* showActualStockOnSheet(productIds: ids) */ }
/// ```
///
/// ⚠️ Shows only off products; the first checks follow D28 · D79.
/// ❌ Do not call an API here — the caller opens showActualStockOnSheet.
Future<List<int>?> showActualStockPickSheet(
  BuildContext context, {
  required MasterProduct master,
}) =>
    showAppSheet<List<int>>(
      context,
      builder: (_) => ActualStockPickSheet(master: master),
    );

/// Body of [showActualStockPickSheet] — open it through that function.
class ActualStockPickSheet extends StatefulWidget {
  final MasterProduct master;

  const ActualStockPickSheet({required this.master, super.key});

  @override
  State<ActualStockPickSheet> createState() => _ActualStockPickSheetState();
}

class _ActualStockPickSheetState extends State<ActualStockPickSheet> {
  Set<int> _checked = {};

  @override
  void initState() {
    super.initState();
    _checked = _initialChecks(widget.master);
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
              for (final c in widget.master.components)
                if (!c.actualStock)
                  Row(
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
                      Expanded(child: Text(c.productName)),
                    ],
                  ),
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
                onPressed: _checked.isEmpty
                    ? null
                    : () => Navigator.of(context).pop([
                          for (final c in widget.master.components)
                            if (!c.actualStock &&
                                _checked.contains(c.productId))
                              c.productId,
                        ]),
                child: const Text('다음'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

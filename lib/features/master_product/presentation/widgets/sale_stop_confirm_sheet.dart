import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import '../../domain/entities/master_product.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../utils/failure_text.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';

/// Opens the sale-stop confirm sheet (FEATURE_2612_17 / D14 · D15) — web
/// twin `SaleStopConfirmDialog`.
///
/// **Purpose**: warn about stock still left (D15) and summarize the sale
/// stop of [masters].
/// **File**: lib/features/master_product/presentation/widgets/
///   sale_stop_confirm_sheet.dart
///
/// Returns `true` for [판매 중지], or `null` when closed.
///
/// **Usage**:
/// ```dart
/// final ok = await showSaleStopConfirmSheet(context, masters: chosen);
/// if (ok == true) { /* stopSale(ids) */ }
/// ```
///
/// ⚠️ No related-master question — stopping is decided per master
///    (FEATURE_2612_17 / D15).
/// ❌ Do not call the server here — the caller saves and handles 409.
Future<bool?> showSaleStopConfirmSheet(
  BuildContext context, {
  required List<MasterProduct> masters,
}) =>
    showAppSheet<bool>(
      context,
      builder: (_) => SaleStopConfirmSheet(masters: masters),
    );

/// Body of [showSaleStopConfirmSheet] — open it through that function.
class SaleStopConfirmSheet extends StatefulWidget {
  final List<MasterProduct> masters;

  const SaleStopConfirmSheet({required this.masters, super.key});

  @override
  State<SaleStopConfirmSheet> createState() => _SaleStopConfirmSheetState();
}

class _SaleStopConfirmSheetState extends State<SaleStopConfirmSheet> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();

  List<StockWarningLine> _warnings = const [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final res =
        await _useCase.soldOutPreview([for (final m in widget.masters) m.id]);
    if (!mounted) {
      return;
    }
    setState(() {
      res.fold(
        (f) => _error = failureText(f, '불러오지 못했습니다.'),
        (preview) => _warnings = preview.stockWarnings,
      );
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warning = stockWarningText(_warnings, saleStop: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '판매 중지',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (warning != null) ...[
                Text(warning, style: TextStyle(color: scheme.error)),
                const SizedBox(height: 12),
              ],
              Text(saleStopConfirmMessage(widget.masters.length)),
              if (_isLoading) ...[
                const SizedBox(height: 16),
                const AppBusyLabel('불러오는 중...'),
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
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('판매 중지'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

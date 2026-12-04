import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/shared/themes/app_colors.dart';

import '../../domain/entities/master_product.dart';
import '../logic/master_stock_format.dart';

/// Stock badges of one master — FEATURE_2612_03 (web `MasterStockBadges.tsx`).
///
/// **Purpose**: up to three badges in this order — stock mode, sold-out state
/// (all options 0 / some options 0) and the shortage count (R23).
/// The list and detail both use this.
/// **File**: lib/features/master_product/presentation/widgets/
/// master_stock_badges.dart
///
/// **Usage**:
/// ```dart
/// MasterStockBadges(
///   stockMode: m.stockMode,
///   options: m.options,
///   shortageUnits: m.shortageUnits,
/// )
/// ```
///
/// ⚠️ Labels and the sold-out decision come from `master_stock_format.dart`.
/// ❌ Do not draw the same badges separately on a screen.
class MasterStockBadges extends StatelessWidget {
  final MasterStockMode stockMode;
  final List<MasterOption> options;
  final int shortageUnits;

  const MasterStockBadges({
    required this.stockMode,
    required this.options,
    required this.shortageUnits,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final state = soldOutStateOf(options);
    final shortage = shortageLabel(shortageUnits);
    final actual = stockMode == MasterStockMode.actual;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        _Badge(
          text: stockModeLabel(stockMode),
          background: actual ? AppColors.infoSurface : AppColors.gray100,
          foreground:
              actual ? AppColors.infoForeground : AppColors.textSecondary,
        ),
        if (state == MasterSoldOutState.soldOut)
          const _Badge(
            text: '품절',
            background: AppColors.cancelBadgeSurface,
            foreground: AppColors.cancelBadgeForeground,
          ),
        if (state == MasterSoldOutState.partial)
          const _Badge(
            text: '일부 품절',
            background: AppColors.warningSurface,
            foreground: AppColors.warningForeground,
          ),
        if (shortage != null)
          _Badge(
            text: shortage,
            background: AppColors.cancelBadgeSurface,
            foreground: AppColors.cancelBadgeForeground,
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;

  const _Badge({
    required this.text,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: foreground,
          ),
        ),
      );
}

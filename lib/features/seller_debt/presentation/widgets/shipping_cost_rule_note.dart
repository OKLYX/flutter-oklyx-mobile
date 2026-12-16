import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/shared/themes/app_colors.dart';

import '../bloc/shipping_vat_cubit.dart';
import '../utils/seller_debt_texts.dart';

/// The 「택배비 내역」 description (FEATURE_2612_10 R16 · D32 ②) — the
/// rate rule follows the carrier VAT switch, and a warning line shows while
/// any 「배송비 대납」 row exists.
///
/// **Use**: under the period filter of the 「택배비 내역」 screen.
/// **Used on**: `shipping_cost_page.dart`.
/// **File**: `lib/features/seller_debt/presentation/widgets/`
/// `shipping_cost_rule_note.dart`
///
/// **Examples**:
/// ```dart
/// const ShippingCostRuleNote()
/// ```
/// ```dart
/// Column(children: const [ShippingCostRuleNote(), SizedBox(height: 12)])
/// ```
///
/// ⚠️ A failed read (USER 403) shows the switch-on text (default, D9) and
/// no warning.
/// ❌ Do not write this description again on a screen — use this one.
class ShippingCostRuleNote extends StatelessWidget {
  const ShippingCostRuleNote({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<ShippingVatCubit>()..load(),
        child: BlocBuilder<ShippingVatCubit, ShippingVatState>(
          builder: (context, state) {
            final setting = state.setting;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shippingCostRuleText(setting?.carrierVat ?? true),
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                if (setting?.payerDesignated == true) ...[
                  const SizedBox(height: 4),
                  const Text(
                    shippingCostDiffNotice,
                    style: TextStyle(
                        fontSize: 12, color: AppColors.warningForeground),
                  ),
                ],
              ],
            );
          },
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_card.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';

import '../bloc/shipping_vat_cubit.dart';

/// One VAT switch card — 「택배비에 부가세 10% 더하기」 or
/// 「상자비에 부가세 10% 더하기」 (FEATURE_2612_10 D9 · D22).
///
/// **Use**: the top of a list screen whose cost the switch changes. The
/// card reads the setting itself and saves on every tap; a failed save shows
/// the server text (or 「부가세 설정을 저장하지 못했습니다.」).
/// **Used on**: `carrier_rate_search_page.dart` (carrierVat) ·
/// `package_search_page.dart` (boxVat).
/// **File**: `lib/features/seller_debt/presentation/widgets/`
/// `shipping_vat_switch.dart`
///
/// **Examples**:
/// ```dart
/// const SliverToBoxAdapter(
///   child: ShippingVatSwitch(field: ShippingVatField.carrierVat),
/// ),
/// ```
/// ```dart
/// const ShippingVatSwitch(field: ShippingVatField.boxVat)
/// ```
///
/// ⚠️ A failed read (USER 403) draws nothing.
/// ❌ Do not build another VAT switch on a screen — use this one.
class ShippingVatSwitch extends StatelessWidget {
  final ShippingVatField field;

  // ignore: always_put_required_named_parameters_first
  const ShippingVatSwitch({super.key, required this.field});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<ShippingVatCubit>()..load(),
        child: BlocConsumer<ShippingVatCubit, ShippingVatState>(
          listenWhen: (p, c) => c.error.isNotEmpty && p.error != c.error,
          listener: (context, state) => showErrorToast(context, state.error),
          builder: (context, state) {
            final setting = state.setting;
            if (setting == null) {
              return const SizedBox.shrink();
            }
            final isCarrier = field == ShippingVatField.carrierVat;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(isCarrier
                      ? '택배비에 부가세 10% 더하기'
                      : '상자비에 부가세 10% 더하기'),
                  value: isCarrier ? setting.carrierVat : setting.boxVat,
                  onChanged: state.saving
                      ? null
                      : (v) => context
                          .read<ShippingVatCubit>()
                          .toggle(field, v ?? false),
                ),
              ),
            );
          },
        ),
      );
}

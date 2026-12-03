import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_oklyn_mobile/config/router/routes.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/core/utils/platform_display.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_card.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_page_body.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_state_views.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/scaffold_with_nav_bar.dart';

import '../../../order/presentation/widgets/parcel_carrier_sheet.dart';
import '../../domain/entities/shipping_cost.dart';
import '../bloc/shipping_cost_unknown_cubit.dart';

/// 「금액 모름 송장」 — the parcels behind one tapped 「금액 모름」 number.
///
/// **Purpose**: list the parcels whose amount could not be picked, let the
/// user pick the carrier of several rows at once and open one parcel's order
/// detail (FEATURE_2612_01 D1 · D2 · D10 ① · R10).
/// **File**: lib/features/shipping_cost/presentation/pages/
/// shipping_cost_unknown_page.dart
///
/// ⚠️ reasonText and carrierPickable are the server's — never recomputed.
/// ⚠️ Rows of two markets cannot be set together (R9).
class ShippingCostUnknownPage extends StatelessWidget {
  final ShippingCostUnknownQuery? query;

  const ShippingCostUnknownPage({required this.query, super.key});

  @override
  Widget build(BuildContext context) {
    final range = query;
    return ScaffoldWithNavBar(
      title: '금액 모름 송장',
      navBarIndex: 2,
      showBottomNavBar: false,
      onBackPressed: () => context.canPop()
          ? context.pop()
          : context.goNamed(Routes.shippingCosts),
      body: range == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('목록 범위를 찾을 수 없습니다.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.goNamed(Routes.shippingCosts),
                    child: const Text('택배비 내역으로'),
                  ),
                ],
              ),
            )
          : BlocProvider(
              create: (_) => getIt<ShippingCostUnknownCubit>()..load(range),
              child: _UnknownView(query: range),
            ),
    );
  }
}

class _UnknownView extends StatelessWidget {
  final ShippingCostUnknownQuery query;

  const _UnknownView({required this.query});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ShippingCostUnknownCubit, ShippingCostUnknownState>(
        builder: (context, state) => AppPageBody(
          children: [
            Text(
              '${query.from} ~ ${query.to}',
              style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            if (state.selected.isNotEmpty) ...[
              _toolRow(context, state),
              const SizedBox(height: 12),
            ],
            ..._body(context, state),
          ],
        ),
      );

  /// Count of the checked rows and the save button (R9).
  static Widget _toolRow(
      BuildContext context, ShippingCostUnknownState state) {
    final platforms = state.selectedPlatforms;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('${state.selected.length}건 선택'),
        if (platforms.length == 1)
          FilledButton(
            onPressed: state.acting ? null : () => _assign(context),
            child: Text('택배사 지정 (${state.selected.length}건)'),
          )
        else if (platforms.length > 1)
          const Text('같은 마켓의 송장만 함께 지정할 수 있습니다.'),
      ],
    );
  }

  /// Loading · failure · empty text, otherwise the cards.
  static List<Widget> _body(
      BuildContext context, ShippingCostUnknownState state) {
    if (state.loading) {
      return const [Center(child: CircularProgressIndicator())];
    }
    if (state.error.isNotEmpty) {
      return [AppErrorBox(message: state.error)];
    }
    if (state.rows.isEmpty) {
      return const [AppEmpty('금액 모름 송장이 없습니다.')];
    }
    return [
      for (var i = 0; i < state.rows.length; i++) ...[
        if (i > 0) const AppRowGap(),
        _card(context, state, state.rows[i]),
      ],
    ];
  }

  static Widget _card(BuildContext context, ShippingCostUnknownState state,
      ShippingCostUnknownRow row) {
    final cubit = context.read<ShippingCostUnknownCubit>();
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: state.selected.contains(row.parcelId),
            onChanged: row.carrierPickable && !state.acting
                ? (_) => cubit.toggle(row.parcelId)
                : null,
          ),
          Expanded(
            child: InkWell(
              onTap: () => _openDetail(context, row.parcelId),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${row.packedDate} · ${row.sellerName}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(salesChannelLabel(row.platform, row.accountAlias)),
                  Text('주문번호 ${row.externalOrderId}'),
                  Text('송장번호 ${row.invoiceNumber}'),
                  Text('택배사 ${row.carrierName ?? row.carrierCode ?? '-'}'),
                  Text(row.reasonText,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Picks one carrier for every checked row (D10 ① · R13).
  static Future<void> _assign(BuildContext context) async {
    final cubit = context.read<ShippingCostUnknownCubit>();
    final choice = await showParcelCarrierSheet(
      context,
      platform: cubit.state.selectedPlatforms.single,
      currentCode: cubit.state.sharedCarrierCode,
    );
    if (choice == null || !context.mounted) {
      return;
    }
    final error = await cubit.assign(choice.carrierCode);
    if (!context.mounted) {
      return;
    }
    if (error == null) {
      showSuccessToast(context, kParcelCarrierSaved);
    } else {
      showErrorToast(context, error);
    }
  }

  /// Opens the order detail of one parcel; the list is read again on the
  /// way back (R10 · R12).
  static Future<void> _openDetail(BuildContext context, int parcelId) async {
    final cubit = context.read<ShippingCostUnknownCubit>();
    await context.pushNamed(Routes.shippingCostUnknownOrderDetail,
        extra: parcelId);
    if (context.mounted) {
      await cubit.reload();
    }
  }
}

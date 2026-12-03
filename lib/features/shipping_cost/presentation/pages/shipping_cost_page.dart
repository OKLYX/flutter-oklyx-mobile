import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_oklyn_mobile/config/router/routes.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/core/utils/platform_display.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_card.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_filter_chip.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_page_body.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_state_views.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/scaffold_with_nav_bar.dart';

import '../../../sales/presentation/utils/sales_format.dart';
import '../../../sales/presentation/widgets/sales_period_filter.dart';
import '../../../settlement/presentation/utils/settlement_format.dart';
import '../../domain/entities/shipping_cost.dart';
import '../bloc/shipping_cost_cubit.dart';

/// 「정산관리」 > 「택배비 내역」 (FEATURE_2611_35 / D8 · D20 · D23 · D25) —
/// the mobile twin of the web shipping cost screen.
///
/// Two views: seller · channel (「전체」 → seller → its channels) and date
/// (「전체」 → one card per day or month). Every number is the server's; the
/// date view 「전체」 card only adds the rows up.
/// A non-zero 「금액 모름」 line opens its parcel list (FEATURE_2612_01 D2
/// · R8); the counts are read again on the way back.
class ShippingCostPage extends StatelessWidget {
  const ShippingCostPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<ShippingCostCubit>()..load(),
        child: const _ShippingCostView(),
      );
}

class _ShippingCostView extends StatelessWidget {
  const _ShippingCostView();

  @override
  Widget build(BuildContext context) => ScaffoldWithNavBar(
        title: '택배비 내역',
        navBarIndex: 2,
        showAppBarDrawerButton: false,
        body: BlocBuilder<ShippingCostCubit, ShippingCostState>(
          builder: (context, state) {
            final cubit = context.read<ShippingCostCubit>();
            if (state.forbidden) {
              return const AppPageBody(
                  children: [AppEmpty('관리자만 볼 수 있습니다.')]);
            }
            return AppPageBody(
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('판매자 · 채널별'),
                      selected: !state.byDate,
                      onSelected: state.loading || !state.byDate
                          ? null
                          : (_) => cubit.showByDate(false),
                    ),
                    ChoiceChip(
                      label: const Text('날짜별'),
                      selected: state.byDate,
                      onSelected: state.loading || state.byDate
                          ? null
                          : (_) => cubit.showByDate(true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SalesPeriodFilter(
                  from: state.from,
                  to: state.to,
                  disabled: state.loading,
                  onChanged: cubit.changePeriod,
                  axisLabel: '기간',
                  extra: state.byDate
                      ? _dateFilters(state, cubit)
                      : const [],
                ),
                const SizedBox(height: 8),
                Text(
                  '택배사에 낼 금액은 포장 완료한 송장만 셉니다 '
                  '(등록 단가 × 1.1, 원 단위 반올림).',
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                ..._body(context, state),
              ],
            );
          },
        ),
      );

  /// Unit · seller · channel chips of the date view.
  static List<Widget> _dateFilters(
      ShippingCostState state, ShippingCostCubit cubit) {
    final sellers =
        state.byChannel?.sellers ?? const <ShippingCostSellerRow>[];
    ShippingCostSellerRow? seller;
    for (final row in sellers) {
      if (row.sellerId == state.sellerId) {
        seller = row;
      }
    }
    final channels = state.sellerId == null
        ? [for (final row in sellers) ...row.channels]
        : seller?.channels ?? const <ShippingCostChannelRow>[];
    ShippingCostChannelRow? channel;
    for (final row in channels) {
      if (row.accountId == state.accountId) {
        channel = row;
      }
    }
    return [
      AppFilterChip<ShippingCostUnit>(
        label: state.unit == ShippingCostUnit.day ? '일별' : '월별',
        value: state.unit,
        options: const [
          AppFilterOption(ShippingCostUnit.day, '일별'),
          AppFilterOption(ShippingCostUnit.month, '월별'),
        ],
        highlighted: state.unit != ShippingCostUnit.day,
        onSelected: state.loading ? null : cubit.changeUnit,
      ),
      AppFilterChip<int?>(
        label: seller == null ? '전체 판매자' : seller.sellerName,
        value: state.sellerId,
        options: [
          const AppFilterOption<int?>(null, '전체 판매자'),
          for (final row in sellers)
            AppFilterOption<int?>(row.sellerId, row.sellerName),
        ],
        highlighted: state.sellerId != null,
        onSelected: state.loading ? null : cubit.changeSeller,
      ),
      AppFilterChip<int?>(
        label: channel == null
            ? '전체 채널'
            : salesChannelLabel(channel.platform, channel.accountAlias),
        value: state.accountId,
        options: [
          const AppFilterOption<int?>(null, '전체 채널'),
          for (final row in channels)
            AppFilterOption<int?>(row.accountId,
                salesChannelLabel(row.platform, row.accountAlias)),
        ],
        highlighted: state.accountId != null,
        onSelected: state.loading ? null : cubit.changeAccount,
      ),
    ];
  }

  /// Loading · failure · empty text, otherwise the cards.
  static List<Widget> _body(BuildContext context, ShippingCostState state) {
    VoidCallback open(ShippingCostUnknownQuery q) => () async {
          await context.pushNamed(Routes.shippingCostUnknowns, extra: q);
          if (context.mounted) {
            await context.read<ShippingCostCubit>().load();
          }
        };
    if (state.loading) {
      return const [Center(child: CircularProgressIndicator())];
    }
    if (state.error.isNotEmpty) {
      return [AppErrorBox(message: state.error)];
    }
    final byChannel = state.byChannel;
    if (state.byDate) {
      final total = sumShippingCostCounts(state.dateRows.map((r) => r.counts));
      return _separated([
        _CountsCard(
            title: '전체',
            counts: total,
            onUnknownTap: open(ShippingCostUnknownQuery(
                from: state.from,
                to: state.to,
                sellerId: state.sellerId,
                accountId: state.accountId))),
        for (final row in state.dateRows)
          _CountsCard(
              title: row.period,
              counts: row.counts,
              onUnknownTap: open(unknownPeriodQuery(
                  period: row.period,
                  unit: state.unit,
                  from: state.from,
                  to: state.to,
                  sellerId: state.sellerId,
                  accountId: state.accountId))),
      ]);
    }
    if (byChannel == null || byChannel.sellers.isEmpty) {
      return const [AppEmpty('이 기간에 센 송장이 없습니다.')];
    }
    return _separated([
      _CountsCard(
          title: '전체',
          counts: byChannel.total,
          onUnknownTap: open(
              ShippingCostUnknownQuery(from: state.from, to: state.to))),
      for (final seller in byChannel.sellers) ...[
        _CountsCard(
            title: seller.sellerName,
            counts: seller.counts,
            onUnknownTap: open(ShippingCostUnknownQuery(
                from: state.from,
                to: state.to,
                sellerId: seller.sellerId))),
        for (final channel in seller.channels)
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: _CountsCard(
                title: salesChannelLabel(
                    channel.platform, channel.accountAlias),
                counts: channel.counts,
                onUnknownTap: open(ShippingCostUnknownQuery(
                    from: state.from,
                    to: state.to,
                    sellerId: seller.sellerId,
                    accountId: channel.accountId))),
          ),
      ],
    ]);
  }

  static List<Widget> _separated(List<Widget> cards) => [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const AppRowGap(),
          cards[i],
        ],
      ];
}

/// One card: title, then the four counts.
class _CountsCard extends StatelessWidget {
  final String title;
  final ShippingCostCounts counts;
  final VoidCallback? onUnknownTap;

  const _CountsCard(
      {required this.title, required this.counts, this.onUnknownTap});

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('송장 건수 ${formatParcelCount(counts.packedCount)}건'),
            Text('택배사에 낼 금액(부가세 포함) '
                '${formatMoney(counts.amount)}원'),
            if (counts.unknownAmountCount > 0 && onUnknownTap != null)
              InkWell(
                onTap: onUnknownTap,
                child: Text(
                    '금액 모름 ${formatParcelCount(counts.unknownAmountCount)}건',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        decoration: TextDecoration.underline)),
              )
            else
              Text('금액 모름 ${formatParcelCount(counts.unknownAmountCount)}건'),
            Text('포장 작업 안 거친 송장 '
                '${formatParcelCount(counts.unpackedCount)}건'),
          ],
        ),
      );
}

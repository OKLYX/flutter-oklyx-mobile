import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/entities/'
    'stock_daily.dart' show formatWonOrUnknown;
import 'package:flutter_oklyn_mobile/shared/themes/app_colors.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_card.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_confirm_dialog.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_page_body.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_state_views.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/scaffold_with_nav_bar.dart';

import '../../domain/entities/seller_debt.dart';
import '../bloc/seller_debt_cubit.dart';
import '../utils/seller_debt_texts.dart';
import '../widgets/settlement_sheet.dart';
import '../widgets/shipping_payer_settings_sheet.dart';
import '../widgets/unit_price_sheet.dart';

/// 「정산관리」 > 「사업자 간 채무」 (FEATURE_2612_10 D11 · D16 · D29 · D35)
/// — the mobile twin of the web `SellerDebtContainer`.
///
/// One card per seller pair; a tap opens its cause lines (borrow ·
/// settlement · shipping). A shipping month line opens its boxes.
/// [배송비 대납 설정] at the top opens the payer sheet; the pairs are read
/// again when it closes.
class SellerDebtPage extends StatelessWidget {
  const SellerDebtPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<SellerDebtCubit>()..load(),
        child: ScaffoldWithNavBar(
          title: '사업자 간 채무',
          navBarIndex: 2,
          showAppBarDrawerButton: false,
          body: BlocBuilder<SellerDebtCubit, SellerDebtState>(
            builder: (context, state) {
              if (state.forbidden) {
                return const AppPageBody(
                    children: [AppEmpty('관리자만 볼 수 있습니다.')]);
              }
              return AppPageBody(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonal(
                      onPressed: () => _openPayerSettings(context),
                      child: const Text('배송비 대납 설정'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._body(context, state),
                ],
              );
            },
          ),
        ),
      );

  static Future<void> _openPayerSettings(BuildContext context) async {
    final cubit = context.read<SellerDebtCubit>();
    await showAppSheet(context,
        builder: (_) => const ShippingPayerSettingsSheet());
    await cubit.load();
  }

  static List<Widget> _body(BuildContext context, SellerDebtState state) {
    if (state.loading) {
      return const [AppLoading()];
    }
    if (state.error.isNotEmpty) {
      return [AppErrorBox(message: state.error)];
    }
    if (state.pairs.isEmpty) {
      return const [AppEmpty('판매자 사이의 채무가 없습니다.')];
    }
    return [
      for (var i = 0; i < state.pairs.length; i++) ...[
        if (i > 0) const AppRowGap(),
        _PairCard(pair: state.pairs[i], state: state, pageContext: context),
      ],
    ];
  }
}

/// Opens [단가 입력] · [단가 수정] — the one way to [UnitPriceSheet].
Future<void> _openUnitPrice(BuildContext context, SellerDebtEntry entry) {
  final cubit = context.read<SellerDebtCubit>();
  return showAppSheet(
    context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: UnitPriceSheet(entry: entry),
    ),
  );
}

/// One seller pair; open = its cause lines under it.
///
/// [pageContext] outlives the rows (a reload swaps them for the spinner), so
/// dialogs and toasts after a write use it.
class _PairCard extends StatelessWidget {
  final SellerDebtPair pair;
  final SellerDebtState state;
  final BuildContext pageContext;

  const _PairCard(
      {required this.pair, required this.state, required this.pageContext});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SellerDebtCubit>();
    final open = state.openKey == '${pair.sellerAId}:${pair.sellerBId}';
    return AppCard.row(
      onTap: () => cubit.togglePair(pair),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${open ? '▾' : '▸'} ${sellerDebtPairText(pair)}'),
              ),
              TextButton(
                onPressed: () => showAppSheet(
                  context,
                  builder: (_) => BlocProvider.value(
                    value: cubit,
                    child: SettlementSheet(pair: pair),
                  ),
                ),
                child: const Text('돈으로 정리'),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (pair.unknownCount > 0)
                _Badge('미기입 ${pair.unknownCount}건'),
              if (pair.shippingUnknownCount > 0)
                _Badge('배송비 금액 모름 ${pair.shippingUnknownCount}건'),
            ],
          ),
          if (open) ...[
            const SizedBox(height: 8),
            if (state.entriesError.isNotEmpty)
              Text(state.entriesError)
            else
              for (final entry in state.entries)
                _EntryRow(
                    entry: entry,
                    openMonths: state.openMonths,
                    pageContext: pageContext),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;

  const _Badge(this.text);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.warningSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12, color: AppColors.warningForeground)),
      );
}

/// One cause line: date · kind, content, amount and its button.
class _EntryRow extends StatelessWidget {
  final SellerDebtEntry entry;
  final Set<String> openMonths;
  final BuildContext pageContext;

  const _EntryRow(
      {required this.entry,
      required this.openMonths,
      required this.pageContext});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SellerDebtCubit>();
    final shipping = entry.kind == SellerDebtEntry.kindShipping;
    final monthKey = 'SHIPPING:${entry.fromSellerId}:${entry.month}';
    final monthOpen = shipping && openMonths.contains(monthKey);
    final color = entry.cancelled
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : null;
    final content = shipping
        ? '${monthOpen ? '▾' : '▸'} ${sellerDebtEntryText(entry)}'
        : sellerDebtEntryText(entry);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${entry.date} · ${sellerDebtKindLabel(entry.kind)}',
                    style: TextStyle(fontSize: 12, color: color)),
                Text(content, style: TextStyle(color: color)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(formatWonOrUnknown(entry.amount?.toDouble()),
              style: TextStyle(color: color)),
          ..._buttons(cubit),
        ],
      ),
    );
    if (!shipping) {
      return row;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(onTap: () => cubit.toggleMonth(monthKey), child: row),
        if (monthOpen) ...[
          const Text(shippingMonthNotice,
              style: TextStyle(
                  fontSize: 12, color: AppColors.warningForeground)),
          for (final box in entry.boxes)
            Text(shippingBoxLine(box), style: const TextStyle(fontSize: 12)),
        ],
      ],
    );
  }

  List<Widget> _buttons(SellerDebtCubit cubit) {
    if (entry.kind == SellerDebtEntry.kindBorrow && entry.canFillPrice) {
      return [
        TextButton(
          onPressed: () => _openUnitPrice(pageContext, entry),
          child: const Text('단가 입력'),
        ),
      ];
    }
    if (entry.kind == SellerDebtEntry.kindBorrow &&
        !entry.canFillPrice &&
        entry.canEditPrice) {
      return [
        TextButton(
          onPressed: () => _openUnitPrice(pageContext, entry),
          child: const Text('단가 수정'),
        ),
      ];
    }
    if (entry.kind == SellerDebtEntry.kindSettlement && !entry.cancelled) {
      return [
        TextButton(
          onPressed: () => _cancel(pageContext, cubit),
          child: const Text('취소'),
        ),
      ];
    }
    return const [];
  }

  Future<void> _cancel(BuildContext context, SellerDebtCubit cubit) async {
    final ok = await showAppConfirmDialog(
      context,
      title: '돈 정리 취소',
      message: '이 돈 정리 기록을 취소합니다. 기록은 남고 잔액 계산에서 빠집니다.',
      confirmText: '취소하기',
      cancelText: '닫기',
      isDangerous: true,
    );
    if (!ok) {
      return;
    }
    final error = await cubit.cancelSettlement(entry.id!);
    if (!context.mounted) {
      return;
    }
    if (error == null) {
      showSuccessToast(context, '돈 정리 기록을 취소했습니다.');
    } else {
      showErrorToast(context, error);
    }
  }
}

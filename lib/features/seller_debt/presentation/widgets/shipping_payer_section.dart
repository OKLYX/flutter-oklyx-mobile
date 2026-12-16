import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_card.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';

import '../bloc/shipping_payer_cubit.dart';
import '../utils/seller_debt_texts.dart';

/// The 「배송비 대납」 card of one seller (FEATURE_2612_10 D11 · D22) —
/// the history rows with [삭제] and an add form (「시작 월」 ·
/// 「대신 내 주는 판매자」 · [추가]).
///
/// **Use**: the seller detail screen, under the details card. The card reads
/// and saves by itself; a failed save shows the server text (or
/// 「배송비 대납을 저장하지 못했습니다.」).
/// **Used on**: `seller_detail_page.dart`.
/// **File**: `lib/features/seller_debt/presentation/widgets/`
/// `shipping_payer_section.dart`
///
/// **Examples**:
/// ```dart
/// ShippingPayerSection(sellerId: seller.id),
/// const SizedBox(height: 12),
/// ```
/// ```dart
/// const ShippingPayerSection(sellerId: 3)
/// ```
///
/// ⚠️ A failed read (USER 403) draws nothing.
/// ❌ Do not build another 「배송비 대납」 form on a screen — use this one.
class ShippingPayerSection extends StatelessWidget {
  final int sellerId;

  // ignore: always_put_required_named_parameters_first
  const ShippingPayerSection({super.key, required this.sellerId});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<ShippingPayerCubit>()..load(sellerId),
        child: BlocConsumer<ShippingPayerCubit, ShippingPayerState>(
          listenWhen: (p, c) => c.error.isNotEmpty && p.error != c.error,
          listener: (context, state) => showErrorToast(context, state.error),
          builder: (context, state) {
            if (state.loading || state.hidden) {
              return const SizedBox.shrink();
            }
            final cubit = context.read<ShippingPayerCubit>();
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('배송비 대납',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  for (final payer in state.payers)
                    Row(
                      children: [
                        Expanded(child: Text(shippingPayerLabel(payer))),
                        TextButton(
                          onPressed: () => cubit.remove(sellerId, payer.id),
                          child: const Text('삭제'),
                        ),
                      ],
                    ),
                  if (state.payers.isEmpty) const Text('지정 없음 — 본인 부담'),
                  const SizedBox(height: 12),
                  TextField(
                    key: ValueKey('month-${state.formVersion}'),
                    decoration: const InputDecoration(
                        labelText: '시작 월', hintText: 'YYYY-MM'),
                    onChanged: cubit.changeStartMonth,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    key: ValueKey('payer-${state.formVersion}'),
                    initialValue: state.payerSellerId,
                    decoration:
                        const InputDecoration(labelText: '대신 내 주는 판매자'),
                    items: [
                      const DropdownMenuItem<int?>(child: Text('본인 부담')),
                      for (final seller in state.sellers)
                        if (seller.id != sellerId)
                          DropdownMenuItem<int?>(
                            value: seller.id,
                            child: Text(seller.sellerName),
                          ),
                    ],
                    onChanged: cubit.selectPayer,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: state.startMonth.isEmpty || state.saving
                        ? null
                        : () => cubit.add(sellerId),
                    child: const Text('추가'),
                  ),
                ],
              ),
            );
          },
        ),
      );
}

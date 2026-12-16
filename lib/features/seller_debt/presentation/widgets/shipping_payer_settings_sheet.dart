import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/entities/'
    'seller.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/'
    'get_sellers_usecase.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_state_views.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';

import 'shipping_payer_section.dart';

/// [배송비 대납 설정] sheet of the 「사업자 간 채무」 screen
/// (FEATURE_2612_10 D29) — pick a seller, then that seller's
/// `ShippingPayerSection`.
///
/// ⚠️ A failed seller read shows one toast and draws nothing.
class ShippingPayerSettingsSheet extends StatefulWidget {
  const ShippingPayerSettingsSheet({super.key});

  @override
  State<ShippingPayerSettingsSheet> createState() =>
      _ShippingPayerSettingsSheetState();
}

class _ShippingPayerSettingsSheetState
    extends State<ShippingPayerSettingsSheet> {
  final ValueNotifier<int?> _selected = ValueNotifier<int?>(null);
  Future<Either<Failure, List<Seller>>>? _sellers;

  @override
  void initState() {
    super.initState();
    _sellers = getIt<GetSellersUseCase>()();
    _sellers!.then((r) {
      if (r.isLeft() && mounted) {
        showErrorToast(context, '판매자 목록을 불러오지 못했습니다.');
      }
    });
  }

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '배송비 대납 설정',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          FutureBuilder<Either<Failure, List<Seller>>>(
            future: _sellers,
            builder: (context, snapshot) {
              final result = snapshot.data;
              if (result == null) {
                return snapshot.connectionState == ConnectionState.done
                    ? const SizedBox.shrink()
                    : const AppLoading();
              }
              final sellers =
                  result.fold((_) => const <Seller>[], (list) => list);
              if (sellers.isEmpty) {
                return const SizedBox.shrink();
              }
              return ValueListenableBuilder<int?>(
                valueListenable: _selected,
                builder: (context, selected, _) {
                  final sellerId = selected ?? sellers.first.id;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: sellerId,
                        decoration: const InputDecoration(labelText: '판매자'),
                        items: [
                          for (final seller in sellers)
                            DropdownMenuItem<int>(
                              value: seller.id,
                              child: Text(seller.sellerName),
                            ),
                        ],
                        onChanged: (value) => _selected.value = value,
                      ),
                      const SizedBox(height: 12),
                      ShippingPayerSection(
                          key: ValueKey(sellerId), sellerId: sellerId),
                    ],
                  );
                },
              );
            },
          ),
        ],
      );
}

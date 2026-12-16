import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_oklyn_mobile/config/router/routes.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';

import '../bloc/seller_debt_menu_cubit.dart';

/// The 「사업자 간 채무」 line of the drawer's 「정산관리」 group
/// (FEATURE_2612_10 D11 · D22) — shown with two or more sellers only.
///
/// The drawer builds on open → reloads the seller count each time.
class SellerDebtDrawerItem extends StatelessWidget {
  const SellerDebtDrawerItem({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<SellerDebtMenuCubit>()..load(),
        child: BlocBuilder<SellerDebtMenuCubit, bool>(
          builder: (context, visible) {
            if (!visible) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(left: 16),
              child: ListTile(
                title: const Text('사업자 간 채무'),
                onTap: () {
                  Navigator.pop(context);
                  context.go(Routes.sellerDebtsPath);
                },
              ),
            );
          },
        ),
      );
}

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/'
    'get_sellers_usecase.dart';

/// Whether the drawer shows 「사업자 간 채무」 (FEATURE_2612_10 D11 · D22)
/// — true with two or more sellers, as the web `Navbar`.
///
/// A failed read (USER 403) or one seller or less = false.
/// ⚠️ Registered by `getIt` as a factory — a new one for every open.
class SellerDebtMenuCubit extends Cubit<bool> {
  final GetSellersUseCase getSellersUseCase;

  SellerDebtMenuCubit({required this.getSellersUseCase}) : super(false);

  Future<void> load() async {
    final result = await getSellersUseCase();
    if (isClosed) {
      return;
    }
    emit(result.fold((_) => false, (sellers) => sellers.length >= 2));
  }
}

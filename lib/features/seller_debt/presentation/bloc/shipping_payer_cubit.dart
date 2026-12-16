import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/entities/'
    'seller.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/'
    'get_sellers_usecase.dart';

import '../../domain/entities/seller_debt.dart';
import '../../domain/usecases/seller_debt_usecase.dart';

/// State of one seller's 「배송비 대납」 card (FEATURE_2612_10 D11 · D22).
class ShippingPayerState {
  /// The first read is running.
  final bool loading;

  /// A read failed (USER 403) — nothing is drawn.
  final bool hidden;

  /// The history rows, newest month first.
  final List<ShippingPayer> payers;

  /// Every seller — the pick list of the payer.
  final List<Seller> sellers;

  /// The typed 「시작 월」 (`YYYY-MM`), blank when none.
  final String startMonth;

  /// The picked payer; null = 「본인 부담」.
  final int? payerSellerId;

  /// A save or delete is running.
  final bool saving;

  /// Failure text of the last save or delete, blank when none.
  final String error;

  /// Bumped after an add so the input fields start blank again.
  final int formVersion;

  const ShippingPayerState({
    this.loading = true,
    this.hidden = false,
    this.payers = const [],
    this.sellers = const [],
    this.startMonth = '',
    this.payerSellerId,
    this.saving = false,
    this.error = '',
    this.formVersion = 0,
  });

  ShippingPayerState copyWith({
    bool? loading,
    bool? hidden,
    List<ShippingPayer>? payers,
    List<Seller>? sellers,
    String? startMonth,
    int? payerSellerId,
    bool clearPayerSeller = false,
    bool? saving,
    String? error,
    int? formVersion,
  }) =>
      ShippingPayerState(
        loading: loading ?? this.loading,
        hidden: hidden ?? this.hidden,
        payers: payers ?? this.payers,
        sellers: sellers ?? this.sellers,
        startMonth: startMonth ?? this.startMonth,
        payerSellerId:
            clearPayerSeller ? null : payerSellerId ?? this.payerSellerId,
        saving: saving ?? this.saving,
        error: error ?? this.error,
        formVersion: formVersion ?? this.formVersion,
      );
}

/// Cubit of the 「배송비 대납」 card on the seller detail screen
/// (FEATURE_2612_10).
///
/// - The widget passes its own seller id to every call — the cubit keeps no
///   seller id.
/// - A failed save or delete keeps the rows as they are.
/// ⚠️ Registered by `getIt` as a factory — a new one for every open.
class ShippingPayerCubit extends Cubit<ShippingPayerState> {
  final SellerDebtUseCase useCase;
  final GetSellersUseCase getSellersUseCase;

  static const String _fallbackError = '배송비 대납을 저장하지 못했습니다.';

  ShippingPayerCubit({
    required this.useCase,
    required this.getSellersUseCase,
  }) : super(const ShippingPayerState());

  Future<void> load(int sellerId) async {
    // Both reads run at the same time.
    final payersCall = useCase.getPayers(sellerId);
    final sellersCall = getSellersUseCase();
    final payersResult = await payersCall;
    final sellersResult = await sellersCall;
    if (isClosed) {
      return;
    }
    final payers = payersResult
        .fold<List<ShippingPayer>?>((_) => null, (value) => value);
    final sellers =
        sellersResult.fold<List<Seller>?>((_) => null, (value) => value);
    if (payers == null || sellers == null) {
      emit(state.copyWith(loading: false, hidden: true));
      return;
    }
    emit(state.copyWith(loading: false, payers: payers, sellers: sellers));
  }

  void changeStartMonth(String value) {
    emit(state.copyWith(startMonth: value));
  }

  void selectPayer(int? sellerId) {
    emit(state.copyWith(
        payerSellerId: sellerId, clearPayerSeller: sellerId == null));
  }

  Future<void> add(int sellerId) async {
    emit(state.copyWith(saving: true, error: ''));
    final result = await useCase.savePayer(sellerId,
        startMonth: state.startMonth, payerSellerId: state.payerSellerId);
    if (isClosed) {
      return;
    }
    result.fold(
      _fail,
      (payers) => emit(state.copyWith(
        saving: false,
        payers: payers,
        startMonth: '',
        clearPayerSeller: true,
        formVersion: state.formVersion + 1,
      )),
    );
  }

  Future<void> remove(int sellerId, int payerId) async {
    emit(state.copyWith(saving: true, error: ''));
    final result = await useCase.deletePayer(sellerId, payerId);
    if (isClosed) {
      return;
    }
    result.fold(
      _fail,
      (payers) => emit(state.copyWith(saving: false, payers: payers)),
    );
  }

  void _fail(Failure failure) {
    emit(state.copyWith(
        saving: false,
        error: failure.message.isEmpty ? _fallbackError : failure.message));
  }
}

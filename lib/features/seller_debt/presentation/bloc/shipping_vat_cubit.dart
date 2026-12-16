import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/seller_debt.dart';
import '../../domain/usecases/seller_debt_usecase.dart';

/// The VAT switch a [ShippingVatCubit.toggle] changes.
enum ShippingVatField { carrierVat, boxVat }

/// State of the VAT switches (FEATURE_2612_10 D9 · D22).
class ShippingVatState {
  /// null = the read failed (USER 403) — nothing is drawn.
  final ShippingCostSetting? setting;

  /// A save is running.
  final bool saving;

  /// Failure text of the last save, blank when none.
  final String error;

  const ShippingVatState({
    this.setting,
    this.saving = false,
    this.error = '',
  });

  ShippingVatState copyWith({
    ShippingCostSetting? setting,
    bool? saving,
    String? error,
  }) =>
      ShippingVatState(
        setting: setting ?? this.setting,
        saving: saving ?? this.saving,
        error: error ?? this.error,
      );
}

/// Cubit of the 「택배비에 부가세 10% 더하기」 · 「상자비에 부가세 10% 더하기」
/// switches and of the 「택배비 내역」 description (FEATURE_2612_10).
///
/// - [toggle] sends the changed switch with the other one as it is now.
/// - A failed save keeps the old [ShippingVatState.setting].
/// ⚠️ Registered by `getIt` as a factory — a new one for every open.
class ShippingVatCubit extends Cubit<ShippingVatState> {
  final SellerDebtUseCase useCase;

  static const String _fallbackError = '부가세 설정을 저장하지 못했습니다.';

  ShippingVatCubit({required this.useCase}) : super(const ShippingVatState());

  Future<void> load() async {
    final result = await useCase.getSettings();
    if (isClosed) {
      return;
    }
    result.fold(
      (_) => emit(const ShippingVatState()),
      (setting) => emit(ShippingVatState(setting: setting)),
    );
  }

  // ignore: avoid_positional_boolean_parameters
  Future<void> toggle(ShippingVatField field, bool value) async {
    final current = state.setting;
    if (current == null) {
      return;
    }
    emit(state.copyWith(saving: true, error: ''));
    final result = await useCase.updateSettings(
      carrierVat:
          field == ShippingVatField.carrierVat ? value : current.carrierVat,
      boxVat: field == ShippingVatField.boxVat ? value : current.boxVat,
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(
          saving: false,
          error: failure.message.isEmpty ? _fallbackError : failure.message)),
      (setting) => emit(state.copyWith(setting: setting, saving: false)),
    );
  }
}

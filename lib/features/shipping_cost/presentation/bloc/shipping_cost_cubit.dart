import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_oklyn_mobile/core/error/failure.dart';

import '../../../sales/presentation/utils/sales_format.dart';
import '../../domain/entities/shipping_cost.dart';
import '../../domain/usecases/shipping_cost_usecase.dart';

/// State of the 「택배비 내역」 screen (FEATURE_2611_35 / D20 · D23 · D24).
class ShippingCostState {
  /// false = the seller · channel view, true = the date view.
  final bool byDate;

  /// Unit of the date view.
  final ShippingCostUnit unit;

  /// Period `yyyy-MM-dd`.
  final String from;
  final String to;

  /// Seller / channel filters of the date view — null = all.
  final int? sellerId;
  final int? accountId;

  /// A read is running.
  final bool loading;

  /// The server answered 403 (not admin).
  final bool forbidden;

  /// Failure text of the last read, blank when none.
  final String error;

  /// The seller · channel answer — also feeds the date view filter chips.
  final ShippingCostByChannel? byChannel;

  /// The date view rows.
  final List<ShippingCostDateRow> dateRows;

  const ShippingCostState({
    required this.from,
    required this.to,
    this.byDate = false,
    this.unit = ShippingCostUnit.day,
    this.sellerId,
    this.accountId,
    this.loading = true,
    this.forbidden = false,
    this.error = '',
    this.byChannel,
    this.dateRows = const [],
  });

  /// The first state: this month, the seller · channel view.
  factory ShippingCostState.initial() {
    final range = currentMonthRange();
    return ShippingCostState(from: range.from, to: range.to);
  }

  ShippingCostState copyWith({
    bool? byDate,
    ShippingCostUnit? unit,
    String? from,
    String? to,
    int? sellerId,
    bool clearSeller = false,
    int? accountId,
    bool clearAccount = false,
    bool? loading,
    bool? forbidden,
    String? error,
    ShippingCostByChannel? byChannel,
    List<ShippingCostDateRow>? dateRows,
  }) =>
      ShippingCostState(
        byDate: byDate ?? this.byDate,
        unit: unit ?? this.unit,
        from: from ?? this.from,
        to: to ?? this.to,
        sellerId: clearSeller ? null : sellerId ?? this.sellerId,
        accountId: clearAccount ? null : accountId ?? this.accountId,
        loading: loading ?? this.loading,
        forbidden: forbidden ?? this.forbidden,
        error: error ?? this.error,
        byChannel: byChannel ?? this.byChannel,
        dateRows: dateRows ?? this.dateRows,
      );
}

/// Cubit of the 「택배비 내역」 screen (FEATURE_2611_35 / D20 · D23 · D24).
///
/// - [load] always reads the seller · channel view; the date view reads its
///   rows after it.
/// - Changing the unit resets the period: month = this year, day = this
///   month (D24).
/// - Changing the seller clears the channel.
/// - No sums here — every value is the server's.
/// ⚠️ Registered by `getIt` as a factory — a new one for every open.
class ShippingCostCubit extends Cubit<ShippingCostState> {
  final ShippingCostUseCase useCase;

  static const String _fallbackError = '택배비 내역을 불러오지 못했습니다.';

  ShippingCostCubit({required this.useCase})
      : super(ShippingCostState.initial());

  Future<void> load() async {
    emit(state.copyWith(loading: true, forbidden: false, error: ''));
    final channelResult =
        await useCase.getByChannel(from: state.from, to: state.to);
    if (isClosed) {
      return;
    }
    final byChannel = channelResult.fold<ShippingCostByChannel?>((failure) {
      _fail(failure);
      return null;
    }, (value) => value);
    if (byChannel == null) {
      return;
    }
    if (!state.byDate) {
      emit(state.copyWith(loading: false, byChannel: byChannel));
      return;
    }
    // Drop a seller / channel filter that is not in this period's list, so
    // the chip text and the filter sent to the date view always agree.
    final seller = byChannel.sellers
        .where((s) => s.sellerId == state.sellerId)
        .firstOrNull;
    final clearSeller = state.sellerId != null && seller == null;
    final channels = seller != null
        ? seller.channels
        : byChannel.sellers.expand((s) => s.channels);
    final clearAccount = clearSeller ||
        (state.accountId != null &&
            !channels.any((c) => c.accountId == state.accountId));
    if (clearSeller || clearAccount) {
      emit(state.copyWith(
          clearSeller: clearSeller, clearAccount: clearAccount));
    }
    final dateResult = await useCase.getByDate(
      from: state.from,
      to: state.to,
      unit: state.unit,
      sellerId: state.sellerId,
      accountId: state.accountId,
    );
    if (isClosed) {
      return;
    }
    dateResult.fold(
      _fail,
      (rows) => emit(state.copyWith(
          loading: false, byChannel: byChannel, dateRows: rows)),
    );
  }

  // ignore: avoid_positional_boolean_parameters
  void showByDate(bool value) {
    emit(state.copyWith(byDate: value));
    load();
  }

  void changePeriod(String from, String to) {
    emit(state.copyWith(from: from, to: to));
    load();
  }

  void changeUnit(ShippingCostUnit unit) {
    final range = unit == ShippingCostUnit.month
        ? currentYearRange()
        : currentMonthRange();
    emit(state.copyWith(unit: unit, from: range.from, to: range.to));
    load();
  }

  void changeSeller(int? sellerId) {
    emit(state.copyWith(
        sellerId: sellerId, clearSeller: sellerId == null, clearAccount: true));
    load();
  }

  void changeAccount(int? accountId) {
    emit(state.copyWith(
        accountId: accountId, clearAccount: accountId == null));
    load();
  }

  void _fail(Failure failure) {
    if (failure is ServerFailure && failure.statusCode == 403) {
      emit(state.copyWith(loading: false, forbidden: true));
      return;
    }
    emit(state.copyWith(
        loading: false,
        error: failure.message.isEmpty ? _fallbackError : failure.message));
  }
}

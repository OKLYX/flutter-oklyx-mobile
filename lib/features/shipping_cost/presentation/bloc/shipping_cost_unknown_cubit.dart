import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../order/domain/usecases/order_usecase.dart';
import '../../../order/presentation/widgets/parcel_carrier_sheet.dart';
import '../../domain/entities/shipping_cost.dart';
import '../../domain/usecases/shipping_cost_usecase.dart';

/// State of the 「금액 모름」 list (FEATURE_2612_01 D1 · D10 ① · R9).
class ShippingCostUnknownState {
  /// A read is running.
  final bool loading;

  /// Failure text of the last read, blank when none.
  final String error;

  /// The parcels of the tapped number, as the server sent them.
  final List<ShippingCostUnknownRow> rows;

  /// Checked parcel ids — only rows whose carrierPickable is true.
  final Set<int> selected;

  /// A carrier save is running.
  final bool acting;

  const ShippingCostUnknownState({
    this.loading = true,
    this.error = '',
    this.rows = const [],
    this.selected = const {},
    this.acting = false,
  });

  ShippingCostUnknownState copyWith({
    bool? loading,
    String? error,
    List<ShippingCostUnknownRow>? rows,
    Set<int>? selected,
    bool? acting,
  }) =>
      ShippingCostUnknownState(
        loading: loading ?? this.loading,
        error: error ?? this.error,
        rows: rows ?? this.rows,
        selected: selected ?? this.selected,
        acting: acting ?? this.acting,
      );

  /// Markets of the checked rows (R9 — one market per save).
  Set<String> get selectedPlatforms => {
        for (final row in rows)
          if (selected.contains(row.parcelId)) row.platform,
      };

  /// The carrier code every checked row shares, otherwise null.
  String? get sharedCarrierCode {
    final codes = {
      for (final row in rows)
        if (selected.contains(row.parcelId)) row.carrierCode,
    };
    return codes.length == 1 ? codes.single : null;
  }
}

/// 「금액 모름」 list of one tapped number (FEATURE_2612_01 D1 · D2 · D10 ① · R9).
/// ⚠️ Registered by getIt as a factory — a new one for every open.
class ShippingCostUnknownCubit extends Cubit<ShippingCostUnknownState> {
  final ShippingCostUseCase useCase;
  final OrderUseCase orderUseCase;

  ShippingCostUnknownQuery? _query;

  static const String _fallbackError = '금액 모름 송장을 불러오지 못했습니다.';

  ShippingCostUnknownCubit({required this.useCase, required this.orderUseCase})
      : super(const ShippingCostUnknownState());

  Future<void> load(ShippingCostUnknownQuery query) async {
    _query = query;
    await reload();
  }

  /// Reads the list again; checks that are still pickable stay checked.
  Future<void> reload() async {
    final query = _query;
    if (query == null) {
      return;
    }
    emit(state.copyWith(loading: true, error: ''));
    final result = await useCase.getUnknownAmounts(query);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(
          loading: false,
          error: failure.message.isEmpty ? _fallbackError : failure.message)),
      (rows) {
        final pickable = {
          for (final row in rows)
            if (row.carrierPickable) row.parcelId,
        };
        emit(state.copyWith(
          loading: false,
          rows: rows,
          selected: state.selected.intersection(pickable),
        ));
      },
    );
  }

  /// Checks or unchecks one row; rows that are not pickable are ignored.
  void toggle(int parcelId) {
    final pickable = state.rows
        .any((row) => row.parcelId == parcelId && row.carrierPickable);
    if (!pickable) {
      return;
    }
    final selected = Set<int>.of(state.selected);
    if (!selected.remove(parcelId)) {
      selected.add(parcelId);
    }
    emit(state.copyWith(selected: selected));
  }

  /// Saves [carrierCode] on every checked row, then reads the list again
  /// (R12). Returns the failure text, null = saved.
  Future<String?> assign(String? carrierCode) async {
    emit(state.copyWith(acting: true));
    final result = await orderUseCase.assignParcelCarrier(
        state.selected.toList(), carrierCode);
    if (isClosed) {
      return null;
    }
    return result.fold(
      (failure) async {
        emit(state.copyWith(acting: false));
        return failure.message.isEmpty
            ? kParcelCarrierSaveFailed
            : failure.message;
      },
      (_) async {
        emit(state.copyWith(selected: const {}, acting: false));
        await reload();
        return null;
      },
    );
  }
}

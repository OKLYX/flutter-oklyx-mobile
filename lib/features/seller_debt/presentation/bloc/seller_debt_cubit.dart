import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_oklyn_mobile/core/error/failure.dart';

import '../../domain/entities/seller_debt.dart';
import '../../domain/usecases/seller_debt_usecase.dart';

/// State of the 「사업자 간 채무」 screen (FEATURE_2612_10 D11 · D20 · D35).
class SellerDebtState {
  /// The pairs are being read.
  final bool loading;

  /// The server answered 403 (not admin).
  final bool forbidden;

  /// Failure text of the pair read, blank when none.
  final String error;

  final List<SellerDebtPair> pairs;

  /// The open pair `'{sellerAId}:{sellerBId}'`; null = none.
  final String? openKey;

  /// The cause lines of the open pair.
  final List<SellerDebtEntry> entries;

  /// Failure text of the cause read, blank when none.
  final String entriesError;

  /// Open `SHIPPING` month lines `'SHIPPING:{fromSellerId}:{month}'`.
  final Set<String> openMonths;

  const SellerDebtState({
    this.loading = true,
    this.forbidden = false,
    this.error = '',
    this.pairs = const [],
    this.openKey,
    this.entries = const [],
    this.entriesError = '',
    this.openMonths = const {},
  });

  SellerDebtState copyWith({
    bool? loading,
    bool? forbidden,
    String? error,
    List<SellerDebtPair>? pairs,
    String? openKey,
    bool clearOpenKey = false,
    List<SellerDebtEntry>? entries,
    String? entriesError,
    Set<String>? openMonths,
  }) =>
      SellerDebtState(
        loading: loading ?? this.loading,
        forbidden: forbidden ?? this.forbidden,
        error: error ?? this.error,
        pairs: pairs ?? this.pairs,
        openKey: clearOpenKey ? null : openKey ?? this.openKey,
        entries: entries ?? this.entries,
        entriesError: entriesError ?? this.entriesError,
        openMonths: openMonths ?? this.openMonths,
      );
}

/// Cubit of the 「사업자 간 채무」 screen (FEATURE_2612_10 D11) — the
/// mobile twin of the web `SellerDebtContainer`.
///
/// - One pair open at a time; opening another pair closes every month line.
/// - A saved settlement, cancel or unit price reads the pairs again (and the
///   open pair's lines).
/// - No sums here — every value is the server's.
/// ⚠️ Registered by `getIt` as a factory — a new one for every open.
class SellerDebtCubit extends Cubit<SellerDebtState> {
  final SellerDebtUseCase useCase;

  static const String _fallbackError = '사업자 간 채무를 불러오지 못했습니다.';
  static const String _entriesFallback = '원인 목록을 불러오지 못했습니다.';

  SellerDebtCubit({required this.useCase}) : super(const SellerDebtState());

  static String _keyOf(SellerDebtPair pair) =>
      '${pair.sellerAId}:${pair.sellerBId}';

  static String _message(Failure failure, String fallback) =>
      failure.message.isEmpty ? fallback : failure.message;

  Future<void> load() async {
    emit(state.copyWith(loading: true, forbidden: false, error: ''));
    final result = await useCase.getPairs();
    if (isClosed) {
      return;
    }
    final pairs = result.fold<List<SellerDebtPair>?>((failure) {
      if (failure is ServerFailure && failure.statusCode == 403) {
        emit(state.copyWith(loading: false, forbidden: true));
      } else {
        emit(state.copyWith(
            loading: false, error: _message(failure, _fallbackError)));
      }
      return null;
    }, (value) => value);
    if (pairs == null) {
      return;
    }
    emit(state.copyWith(loading: false, pairs: pairs));
    final open =
        pairs.where((pair) => _keyOf(pair) == state.openKey).firstOrNull;
    if (open != null) {
      await _loadEntries(open);
    }
  }

  Future<void> togglePair(SellerDebtPair pair) async {
    final key = _keyOf(pair);
    if (state.openKey == key) {
      emit(state.copyWith(clearOpenKey: true));
      return;
    }
    emit(state.copyWith(
        openKey: key, entries: const [], entriesError: '', openMonths: {}));
    await _loadEntries(pair);
  }

  void toggleMonth(String key) {
    final months = {...state.openMonths};
    if (!months.remove(key)) {
      months.add(key);
    }
    emit(state.copyWith(openMonths: months));
  }

  Future<String?> settle({
    required int payerSellerId,
    required int receiverSellerId,
    required String settledOn,
    required num amount,
    String? memo,
  }) async {
    final result = await useCase.settle(
        payerSellerId: payerSellerId,
        receiverSellerId: receiverSellerId,
        settledOn: settledOn,
        amount: amount,
        memo: memo);
    return _afterWrite(result.fold(
        (failure) => _message(failure, '돈 정리를 기록하지 못했습니다.'),
        (_) => null));
  }

  Future<String?> cancelSettlement(int settlementId) async {
    final result = await useCase.cancelSettlement(settlementId);
    return _afterWrite(result.fold(
        (failure) => _message(failure, '취소하지 못했습니다.'), (_) => null));
  }

  Future<String?> fillUnitPrice(int debtId, num unitPrice) async {
    final result = await useCase.fillUnitPrice(debtId, unitPrice);
    return _afterWrite(result.fold(
        (failure) => _message(failure, '매입 단가를 저장하지 못했습니다.'),
        (_) => null));
  }

  /// A write that worked (null) reads the screen again.
  Future<String?> _afterWrite(String? error) async {
    if (error == null && !isClosed) {
      await load();
    }
    return error;
  }

  Future<void> _loadEntries(SellerDebtPair pair) async {
    final key = _keyOf(pair);
    final result = await useCase.getEntries(pair.sellerAId, pair.sellerBId);
    if (isClosed || state.openKey != key) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(
          entriesError: _message(failure, _entriesFallback))),
      (entries) => emit(state.copyWith(entries: entries, entriesError: '')),
    );
  }
}

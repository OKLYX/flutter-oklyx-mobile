import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/stock_daily.dart';
import '../../domain/usecases/attach_daily_row_usecase.dart';
import '../../domain/usecases/correct_daily_row_usecase.dart';
import '../../domain/usecases/get_attach_lots_usecase.dart';
import '../../domain/usecases/move_daily_row_date_usecase.dart';

/// State of the 「날짜 바꾸기」 sheet (FEATURE_2611_21 D9).
class DateMoveState {
  /// 「새 날짜」 (yyyy-MM-dd), the screen day at the start.
  final String movedOn;

  /// The save request is running.
  final bool busy;

  /// Error text inside the sheet, blank when none.
  final String error;

  /// The sheet is done — it closes.
  final bool saved;

  /// The day the row moved to; null = [저장] with the same day (no request).
  final String? movedTo;

  /// FEATURE_2612_06 D3: 「개수」 (text) · 「메모」.
  final String count;
  final String note;

  /// FEATURE_2612_06 D12: the 「고친 입고」 choices · the picked one (null =
  /// none).
  final List<CorrectionLot> attachLots;
  final int? attachLotId;

  /// FEATURE_2612_06 D11 · D34: the incoming row whose count grew — the page
  /// opens the 「채울까요?」 sheets for it.
  final int? fillLotId;

  /// FEATURE_2612_06: a correction or an attachment was saved.
  final bool changed;

  /// FEATURE_2612_08 D10: the 「개수」 field and 「메모」 are open.
  final bool countOpen;

  /// FEATURE_2612_08 D10 · D11: the count the field starts at (text).
  final String startCount;

  const DateMoveState({
    this.movedOn = '',
    this.busy = false,
    this.error = '',
    this.saved = false,
    this.movedTo,
    this.count = '',
    this.note = '',
    this.attachLots = const [],
    this.attachLotId,
    this.fillLotId,
    this.changed = false,
    this.countOpen = false,
    this.startCount = '',
  });

  DateMoveState copyWith({
    String? movedOn,
    bool? busy,
    String? error,
    bool? saved,
    String? movedTo,
    String? count,
    String? note,
    List<CorrectionLot>? attachLots,
    int? attachLotId,
    bool clearAttachLotId = false,
    int? fillLotId,
    bool? changed,
    bool? countOpen,
    String? startCount,
  }) =>
      DateMoveState(
        movedOn: movedOn ?? this.movedOn,
        busy: busy ?? this.busy,
        error: error ?? this.error,
        saved: saved ?? this.saved,
        movedTo: movedTo ?? this.movedTo,
        count: count ?? this.count,
        note: note ?? this.note,
        attachLots: attachLots ?? this.attachLots,
        attachLotId:
            clearAttachLotId ? null : (attachLotId ?? this.attachLotId),
        fillLotId: fillLotId ?? this.fillLotId,
        changed: changed ?? this.changed,
        countOpen: countOpen ?? this.countOpen,
        startCount: startCount ?? this.startCount,
      );
}

/// Cubit of the 「날짜 바꾸기」 sheet (FEATURE_2611_21 D9).
///
/// **Purpose**: the new day and the one save of a row without a row sheet
/// (order outbound · return · disposal · adjust − · undecided intake).
/// **File**: lib/features/stock_daily/presentation/bloc/date_move_cubit.dart
///
/// - FEATURE_2612_06: 「개수」 · 「메모」 (D3) and 「고친 입고」 of an old
///   minus adjustment (D12); [save] goes attach → correction (+ day) → day
///   only → nothing.
/// - [저장] with nothing changed closes the sheet without a request.
/// - A refused or failed save keeps the sheet open with the server text.
/// ⚠️ GetIt factory — a new one for every sheet.
class DateMoveCubit extends Cubit<DateMoveState> {
  final MoveDailyRowDateUseCase moveDailyRowDateUseCase;
  final CorrectDailyRowUseCase correctDailyRowUseCase;
  final GetAttachLotsUseCase getAttachLotsUseCase;
  final AttachDailyRowUseCase attachDailyRowUseCase;

  DateMoveCubit({
    required this.moveDailyRowDateUseCase,
    required this.correctDailyRowUseCase,
    required this.getAttachLotsUseCase,
    required this.attachDailyRowUseCase,
  }) : super(const DateMoveState());

  /// Starts at the screen day [date] and the current count of [row]; an
  /// attachable row loads its 「고친 입고」 choices (a failure = an empty list
  /// with the text).
  Future<void> open(String date, StockDailyRow row) async {
    final start = '${currentCount(row.quantity, row.correctedQuantity)}';
    emit(DateMoveState(movedOn: date, count: start, startCount: start));
    if (!row.attachable) {
      return;
    }
    final result = await getAttachLotsUseCase(row.movementId);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (lots) => emit(state.copyWith(attachLots: lots)),
    );
  }

  /// 「개수」 [수정] (FEATURE_2612_08 D10).
  void openCount() {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(countOpen: true, error: ''));
  }

  /// 「개수」 [취소] — the typed count and 「메모」 are dropped (D2).
  void closeCount() {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(
      countOpen: false,
      count: state.startCount,
      note: '',
      error: '',
    ));
  }

  /// 「개수」 was typed.
  void setCount(String count) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(count: count, error: ''));
  }

  /// 「메모」 was typed.
  void setNote(String note) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(note: note));
  }

  /// 「고친 입고」 was picked; null = 「고르세요」. Picking a lot closes the
  /// 「개수」 field and drops what was typed (FEATURE_2612_08 D11).
  void pickAttachLot(int? lotId) {
    if (state.busy) {
      return;
    }
    final picked = lotId != null;
    emit(state.copyWith(
      attachLotId: lotId,
      clearAttachLotId: lotId == null,
      countOpen: picked ? false : null,
      count: picked ? state.startCount : null,
      note: picked ? '' : null,
      error: '',
    ));
  }

  /// 「새 날짜」 was picked.
  void setMovedOn(String day) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(movedOn: day, error: ''));
  }

  /// [저장] of [row] shown on the screen day [date] (FEATURE_2612_06 —
  /// the same order as the web): ① a picked 「고친 입고」 → attach ② a
  /// changed 「개수」 → correction (+ the new day) ③ the day only →
  /// move ④ nothing → close.
  /// A 「메모」 with the count kept is refused (FEATURE_2612_08 D7 · D13).
  Future<void> save({required StockDailyRow row, required String date}) async {
    if (state.busy) {
      return;
    }
    final lotId = state.attachLotId;
    if (lotId != null) {
      emit(state.copyWith(busy: true, error: ''));
      final attached = await attachDailyRowUseCase(row.movementId, lotId);
      if (isClosed) {
        return;
      }
      attached.fold(
        (failure) => emit(state.copyWith(busy: false, error: failure.message)),
        (_) => emit(state.copyWith(busy: false, saved: true, changed: true)),
      );
      return;
    }
    final current = currentCount(row.quantity, row.correctedQuantity);
    var corrected = current;
    if (state.countOpen) {
      final parsed = int.tryParse(state.count.trim());
      if (parsed == null || parsed < 0) {
        emit(state.copyWith(error: countErrorMessage));
        return;
      }
      corrected = parsed;
    }
    final dateChanged = state.movedOn != date;
    if (state.note.trim().isNotEmpty && corrected == current) {
      emit(state.copyWith(error: memoNeedsCountMessage));
      return;
    }
    if (corrected != current) {
      final day = state.movedOn;
      final note = state.note.trim();
      emit(state.copyWith(busy: true, error: ''));
      final result = await correctDailyRowUseCase(DailyCorrection(
        movementId: row.movementId,
        quantity: corrected,
        note: note.isEmpty ? null : note,
        newMovedOn: dateChanged ? day : null,
      ));
      if (isClosed) {
        return;
      }
      // D11 · D34: an incoming row (not a return) that grew is a lot to fill.
      final grew = row.quantity > 0 &&
          row.movementType != 'RETURN_IN' &&
          corrected > current;
      result.fold(
        (failure) => emit(state.copyWith(busy: false, error: failure.message)),
        (_) => emit(state.copyWith(
          busy: false,
          saved: true,
          changed: true,
          movedTo: dateChanged ? day : null,
          fillLotId: grew ? row.movementId : null,
        )),
      );
      return;
    }
    if (!dateChanged) {
      emit(state.copyWith(saved: true));
      return;
    }
    final day = state.movedOn;
    emit(state.copyWith(busy: true, error: ''));
    final result = await moveDailyRowDateUseCase(row.movementId, day);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(busy: false, error: failure.message)),
      (_) => emit(state.copyWith(busy: false, saved: true, movedTo: day)),
    );
  }
}

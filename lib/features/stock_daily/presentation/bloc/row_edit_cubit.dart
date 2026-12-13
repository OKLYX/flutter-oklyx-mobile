import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/entities/seller_card.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/get_seller_cards_usecase.dart';
import '../../domain/entities/stock_daily.dart';
import '../../domain/usecases/edit_daily_row_usecase.dart';
import '../../domain/usecases/get_day_receipts_usecase.dart';
import 'purchase_price_cubit.dart';

/// The 「영수증 없음」 choice of the 「영수증」 field (FEATURE_2611_17 D6).
const String kNoRowEditReceipt = 'NONE';

/// The 「새 영수증 사진 올리기」 choice of the 「영수증」 field (D6).
const String kNewRowEditReceipt = 'NEW';

/// State of the 「입고 정보 수정」 sheet (FEATURE_2611_17 D5 · D6 · D18 · D21 ·
/// D23).
class RowEditState {
  /// Visible cards of every seller — the sheet lists the current seller's.
  final List<SellerCard> cards;

  /// That day's receipts (D23), empty when the load failed.
  final List<DayReceipt> receipts;

  /// The seller picked in the sheet, null until the sheet is opened.
  final int? sellerId;

  /// 「단가」 picked (false = 「총액」).
  final bool unitMode;

  /// 「상품 기준가에 반영」 (D18, on at the start).
  final bool reflect;

  /// [kNoRowEditReceipt] · [kNewRowEditReceipt] · a receipt id as text.
  final String receiptChoice;

  /// The receipt photo, null = none picked.
  final File? photo;

  /// A card id as text · [kUnknownPurchasePriceCard] · null = 「선택」.
  final String? cardChoice;

  /// The save request is running.
  final bool busy;

  /// Error text inside the sheet, blank when none.
  final String error;

  /// The row was saved — the sheet closes.
  final bool saved;

  /// 「날짜」 (yyyy-MM-dd, FEATURE_2611_21 D9), the screen day at the start.
  final String movedOn;

  /// The day the save moved the row to; null = the day stayed.
  final String? movedTo;

  /// FEATURE_2612_06 D11 · D34: the lot whose 「개수」 grew — the page
  /// opens the 「채울까요?」 sheets for it after the save.
  final int? fillLotId;

  /// FEATURE_2612_09 D1 · D2: [수정] opened every field of the row.
  final bool editOpen;

  /// FEATURE_2612_09 D24: the 「지킬 값」 line shows.
  final bool keepAsked;

  /// The 「지킬 값」 pick, null = none; kept until [취소] (PLAN R8).
  final AmountBasis? keepBasis;

  const RowEditState({
    this.cards = const [],
    this.receipts = const [],
    this.sellerId,
    this.unitMode = false,
    this.reflect = true,
    this.receiptChoice = kNoRowEditReceipt,
    this.photo,
    this.cardChoice,
    this.busy = false,
    this.error = '',
    this.saved = false,
    this.movedOn = '',
    this.movedTo,
    this.fillLotId,
    this.editOpen = false,
    this.keepAsked = false,
    this.keepBasis,
  });

  /// The day receipt picked in the 「영수증」 field, or null.
  DayReceipt? get pickedReceipt {
    final id = int.tryParse(receiptChoice);
    if (id == null) {
      return null;
    }
    for (final receipt in receipts) {
      if (receipt.id == id) {
        return receipt;
      }
    }
    return null;
  }

  RowEditState copyWith({
    List<SellerCard>? cards,
    List<DayReceipt>? receipts,
    int? sellerId,
    bool? unitMode,
    bool? reflect,
    String? receiptChoice,
    File? photo,
    String? cardChoice,
    bool clearCardChoice = false,
    bool? busy,
    String? error,
    bool? saved,
    String? movedOn,
    String? movedTo,
    int? fillLotId,
    bool? editOpen,
    bool? keepAsked,
    AmountBasis? keepBasis,
    bool clearKeepBasis = false,
  }) =>
      RowEditState(
        cards: cards ?? this.cards,
        receipts: receipts ?? this.receipts,
        sellerId: sellerId ?? this.sellerId,
        unitMode: unitMode ?? this.unitMode,
        reflect: reflect ?? this.reflect,
        receiptChoice: receiptChoice ?? this.receiptChoice,
        photo: photo ?? this.photo,
        cardChoice: clearCardChoice ? null : (cardChoice ?? this.cardChoice),
        busy: busy ?? this.busy,
        error: error ?? this.error,
        saved: saved ?? this.saved,
        movedOn: movedOn ?? this.movedOn,
        movedTo: movedTo ?? this.movedTo,
        fillLotId: fillLotId ?? this.fillLotId,
        editOpen: editOpen ?? this.editOpen,
        keepAsked: keepAsked ?? this.keepAsked,
        keepBasis: clearKeepBasis ? null : (keepBasis ?? this.keepBasis),
      );
}

/// Cubit of the 「입고 정보 수정」 sheet (FEATURE_2611_17 D5 · D6 · D18 · D21 ·
/// D23).
///
/// **Purpose**: the seller, 「총액」/「단가」, 「상품 기준가에 반영」, the receipt
/// choice, the photo, the card, the day (FEATURE_2611_21 D9), the save checks
/// and the one save of the row sheet opened from 「일별 입출고 내역」.
/// **File**: lib/features/stock_daily/presentation/bloc/row_edit_cubit.dart
///
/// - Save checks stop at the first refusal (same texts and order as the web).
/// - A refused or failed save keeps the sheet open with the text inside.
/// ⚠️ GetIt factory — a new one for every sheet.
class RowEditCubit extends Cubit<RowEditState> {
  final GetSellerCardsUseCase getSellerCardsUseCase;
  final GetDayReceiptsUseCase getDayReceiptsUseCase;
  final EditDailyRowUseCase editDailyRowUseCase;

  RowEditCubit({
    required this.getSellerCardsUseCase,
    required this.getDayReceiptsUseCase,
    required this.editDailyRowUseCase,
  }) : super(const RowEditState());

  /// Starts at the target seller and the screen day and loads the cards and
  /// that day's receipts (a failure = an empty list).
  Future<void> open(RowEditTarget target, String date) async {
    emit(state.copyWith(
      sellerId: target.sellerId,
      movedOn: date,
      unitMode: startUnitMode(target),
    ));
    final cardResult = await getSellerCardsUseCase();
    final cards = cardResult.fold((_) => const <SellerCard>[], (list) => list);
    final receiptResult = await getDayReceiptsUseCase(date);
    final receipts =
        receiptResult.fold((_) => const <DayReceipt>[], (list) => list);
    if (isClosed) {
      return;
    }
    emit(state.copyWith(cards: cards, receipts: receipts));
  }

  /// 「판매자」 was picked — the card choice clears and a picked receipt of
  /// another payer goes back to 「영수증 없음」 (D21).
  void setSeller(int sellerId) {
    if (state.busy) {
      return;
    }
    final picked = state.pickedReceipt;
    final keep = picked == null || picked.payerSellerId == sellerId;
    emit(state.copyWith(
      sellerId: sellerId,
      clearCardChoice: true,
      receiptChoice: keep ? null : kNoRowEditReceipt,
    ));
  }

  /// 「영수증」 was picked — a receipt of another payer also switches the
  /// seller to that payer and clears the card (D23; the sheet confirms
  /// first).
  void pickReceipt(String choice) {
    if (state.busy) {
      return;
    }
    final next = state.copyWith(receiptChoice: choice, error: '');
    final picked = next.pickedReceipt;
    if (picked != null && picked.payerSellerId != state.sellerId) {
      emit(
          next.copyWith(sellerId: picked.payerSellerId, clearCardChoice: true));
      return;
    }
    emit(next);
  }

  /// A photo was taken or picked.
  void setPhoto(File photo) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(photo: photo, error: ''));
  }

  /// 「결제 카드」 was picked.
  void pickCard(String? choice) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(cardChoice: choice, clearCardChoice: choice == null));
  }

  /// 「총액」 (false) / 「단가」 (true).
  void setUnitMode({required bool unit}) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(unitMode: unit));
  }

  /// 「상품 기준가에 반영」.
  void setReflect({required bool value}) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(reflect: value));
  }

  /// 「날짜」 was picked (FEATURE_2611_21 D9).
  void setMovedOn(String day) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(movedOn: day, error: ''));
  }

  /// The one [수정] (FEATURE_2612_09 D1 · D4 · D13) — the sheet fills the
  /// amount field with `amountStartText` on the same basis.
  void openEdit(RowEditTarget target) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(
      editOpen: true,
      unitMode: startUnitMode(target),
      reflect: true,
      error: '',
    ));
  }

  /// The one [취소] (FEATURE_2612_09 D2) — the sheet resets the count,
  /// 「메모」 and amount texts.
  void closeEdit(RowEditTarget target) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(
      editOpen: false,
      unitMode: startUnitMode(target),
      reflect: true,
      keepAsked: false,
      clearKeepBasis: true,
      error: '',
    ));
  }

  /// The sheet calls it after the count or amount text or the basis changed
  /// (FEATURE_2612_09 D24).
  void refreshKeepLine(
    RowEditTarget target, {
    required String count,
    required String amount,
  }) {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(
      keepAsked: state.editOpen &&
          keepChoiceNeeded(
            target,
            count: count,
            amount: amount,
            unit: state.unitMode,
          ),
    ));
  }

  /// A 「지킬 값」 choice (FEATURE_2612_09 D24).
  void pickKeepBasis(AmountBasis? basis) {
    if (state.busy) {
      return;
    }
    if (basis == null) {
      return;
    }
    emit(state.copyWith(keepBasis: basis, error: ''));
  }

  /// [저장] — [amount] = the amount field text, sent only while the field is
  /// open and its number changed (FEATURE_2612_08 D6) · [count] · [note] =
  /// 「개수」 · 「메모」 (FEATURE_2612_06 D3 · D9); a 「메모」 with the count
  /// kept is refused (FEATURE_2612_08 D7); a changed count keeps the basis
  /// value — a UNIT row or 「단가 … 지킴」 sends the unit price, 「총액 … 지킴」
  /// sends keepTotal (FEATURE_2612_09 R7 · R11).
  Future<void> save({
    required String date,
    required RowEditTarget target,
    required String amount,
    required String count,
    required String note,
  }) async {
    if (state.busy) {
      return;
    }
    final text = state.editOpen ? amount.trim() : '';
    double? value;
    if (text.isNotEmpty) {
      value = double.tryParse(text);
      if (value == null || !value.isFinite || value < 0) {
        emit(state.copyWith(error: '금액은 0 이상 숫자만 입력할 수 있습니다.'));
        return;
      }
    }
    final start = amountStartText(target, unit: state.unitMode);
    if (value != null && start.isNotEmpty && value == double.parse(start)) {
      value = null;
    }
    final current = currentCount(target.quantity, target.correctedQuantity);
    var corrected = current;
    if (state.editOpen) {
      final parsed = int.tryParse(count.trim());
      if (parsed == null || parsed < 0) {
        emit(state.copyWith(error: countErrorMessage));
        return;
      }
      corrected = parsed;
    }
    final countChanged = corrected != current;
    if (note.trim().isNotEmpty && !countChanged) {
      emit(state.copyWith(error: memoNeedsCountMessage));
      return;
    }
    final keepAsked = state.editOpen &&
        keepChoiceNeeded(
          target,
          count: count,
          amount: amount,
          unit: state.unitMode,
        );
    if (keepAsked && state.keepBasis == null) {
      emit(state.copyWith(error: keepBasisMessage));
      return;
    }
    final keep = keepAsked ? state.keepBasis : null;
    final newReceipt = target.receipt == RowEditReceipt.pick &&
        state.receiptChoice == kNewRowEditReceipt;
    final photo = newReceipt || target.receipt == RowEditReceipt.laterPhoto
        ? state.photo
        : null;
    if (newReceipt && photo == null) {
      emit(state.copyWith(error: '영수증 사진을 고르세요.'));
      return;
    }
    int? cardId;
    if (newReceipt) {
      final choice = state.cardChoice;
      if (choice == null) {
        emit(state.copyWith(error: '결제 카드를 고르세요.'));
        return;
      }
      cardId = choice == kUnknownPurchasePriceCard ? null : int.parse(choice);
    }
    final receiptId =
        target.receipt == RowEditReceipt.pick ? state.pickedReceipt?.id : null;
    final sellerId = state.sellerId;
    final sellerChanged = target.sellerEditable &&
        sellerId != null &&
        sellerId != target.sellerId;
    final dateChanged =
        target.dateField == RowEditDate.edit && state.movedOn != date;
    if (!sellerChanged &&
        value == null &&
        photo == null &&
        receiptId == null &&
        !dateChanged &&
        !countChanged) {
      emit(state.copyWith(error: '바꿀 내용이 없습니다.'));
      return;
    }
    final keptUnit = singleUnitPrice(target.unitPrices);
    final sendKeptUnit = target.price != null &&
        value == null &&
        countChanged &&
        keptUnit != null &&
        (target.amountBasis == AmountBasis.unit || keep == AmountBasis.unit);
    final movementId = target.movementId;
    final edit = DailyRowEdit(
      movementId: movementId,
      shareRecordId: movementId == null ? target.shareRecordId : null,
      sellerId: sellerChanged ? sellerId : null,
      totalAmount: state.unitMode ? null : value,
      unitPrice: value != null
          ? (state.unitMode ? value : null)
          : (sendKeptUnit ? keptUnit : null),
      reflectToBasePrice:
          target.price == RowEditPrice.purchase ? state.reflect : null,
      receiptId: receiptId,
      cardId: cardId,
      newMovedOn: dateChanged ? state.movedOn : null,
      correctedQuantity: countChanged ? corrected : null,
      correctionNote: countChanged && note.trim().isNotEmpty
          ? note.trim()
          : null,
      keepTotal: keep == AmountBasis.total ? true : null,
    );
    emit(state.copyWith(busy: true, error: ''));
    final result = await editDailyRowUseCase(date, photo, edit);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(state.copyWith(busy: false, error: failure.message)),
      (_) => emit(state.copyWith(
        busy: false,
        saved: true,
        movedTo: dateChanged ? edit.newMovedOn : null,
        fillLotId:
            countChanged && corrected > current ? target.movementId : null,
      )),
    );
  }
}

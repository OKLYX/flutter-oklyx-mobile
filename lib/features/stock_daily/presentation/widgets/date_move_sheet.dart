import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import '../../domain/entities/stock_daily.dart';
import '../../domain/entities/stock_fill.dart';
import '../bloc/date_move_cubit.dart';
import 'date_edit_history.dart';
import 'row_details.dart';

/// What the 「날짜 바꾸기」 sheet ended with (FEATURE_2611_21 D9 · D19):
/// [movedOn] = the row moved there · [lotId] + [lotDay] = 「입고로 이동」 ·
/// [fill] = [입고로 채우기] (FEATURE_2611_22 D3 ②) · [changed] = a
/// correction or an attachment was saved · [fillLotId] = the incoming row
/// whose count grew (FEATURE_2612_06 D11 · D34).
class DateMoveResult {
  final String? movedOn;
  final int? lotId;
  final String? lotDay;
  final bool fill;
  final int? fillLotId;
  final bool changed;

  const DateMoveResult({
    this.movedOn,
    this.lotId,
    this.lotDay,
    this.fill = false,
    this.fillLotId,
    this.changed = false,
  });
}

/// 「날짜 바꾸기」 sheet of 「일별 입출고 내역」 (FEATURE_2611_21 D9 · D17 · D20 ·
/// D21 · D24), shown with `showAppSheet` when a card without a row sheet is
/// tapped (order outbound · return · disposal · adjust − · undecided intake).
///
/// - Open it inside a `BlocProvider` of a new [DateMoveCubit] opened with
///   [date]; it pops a [DateMoveResult] (null = closed or the same day).
/// - Read only: 「주문번호」 (order outbound) · 「상품」 · 「단가」 · 「금액」;
///   「개수」 is text with [수정] (FEATURE_2612_08 D10), then 「새 날짜」 and
///   the row's day corrections.
/// - An undecided row with a share on a receipt with its photo: 「새 날짜」 is
///   off with [receiptShareDateMessage] (D13).
/// - An outgoing row: with a lot → 「○월 ○일 입고로 이동」, plus
///   [sourceFixedMessage] when that lot has no value to fix · without a lot →
///   [noSourceMessage] (D20), with [입고로 채우기] under it when the row is
///   `fillable` (FEATURE_2611_22 D3 ② · D27).
/// - FEATURE_2612_06: [수정] on 「개수」 opens its field with [취소] and
///   「메모」 under it (D3 · FEATURE_2612_08 D10) · 「고친 입고」 for an old
///   minus adjustment (D12 — picking one closes the count field and turns the
///   other fields off, FEATURE_2612_08 D11) · [입고로 채우기] whether or not
///   the row has a lot (D36) · the row's [RowDetails] above the day
///   corrections.
///
/// ⚠️ Refusals and failures are shown inside the sheet in red.
class DateMoveSheet extends StatelessWidget {
  final String date;
  final StockDailyRow row;

  const DateMoveSheet({required this.date, required this.row, super.key});

  Future<void> _pickDay(BuildContext context, DateMoveCubit cubit) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(cubit.state.movedOn),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) {
      return;
    }
    cubit.setMovedOn(DateFormat('yyyy-MM-dd').format(picked));
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<DateMoveCubit, DateMoveState>(
        listenWhen: (previous, current) => !previous.saved && current.saved,
        listener: (context, state) {
          final movedTo = state.movedTo;
          Navigator.of(context).pop(
            movedTo == null && !state.changed
                ? null
                : DateMoveResult(
                    movedOn: movedTo,
                    changed: state.changed,
                    fillLotId: state.fillLotId,
                  ),
          );
        },
        builder: (context, state) {
          final cubit = context.read<DateMoveCubit>();
          final colorScheme = Theme.of(context).colorScheme;
          final muted = colorScheme.onSurfaceVariant;
          final locked = row.undecidedLeft != null &&
              row.shares.any((s) => s.receiptKind == ReceiptKind.receipt);
          final lotId = row.sourceMovementId;
          final lotDay = row.sourceMovedOn;
          final attaching = state.attachLotId != null;
          final corrected = correctedCountText(row);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '날짜 바꾸기',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          state.busy ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (row.orderNumber != null)
                      Text('주문번호 ${row.orderNumber}'),
                    Text('상품 ${row.productName}'),
                    Row(
                      children: [
                        const Text(countLabel),
                        const SizedBox(width: 8),
                        if (!state.countOpen) ...[
                          Text(
                            editCountText(row.quantity, row.correctedQuantity),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          if (row.correctable)
                            TextButton(
                              onPressed: state.busy || attaching
                                  ? null
                                  : cubit.openCount,
                              child: const Text(fieldEditLabel),
                            ),
                        ] else ...[
                          Expanded(
                            child: TextFormField(
                              initialValue: state.count,
                              enabled: !state.busy,
                              keyboardType: TextInputType.number,
                              onChanged: cubit.setCount,
                            ),
                          ),
                          TextButton(
                            onPressed: state.busy ? null : cubit.closeCount,
                            child: const Text(fieldCancelLabel),
                          ),
                        ],
                      ],
                    ),
                    if (corrected != null)
                      Text(
                        corrected,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    if (!row.correctable)
                      Text(
                        photoReceiptCorrectionMessage,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    if (state.countOpen)
                      TextFormField(
                        initialValue: state.note,
                        enabled: !state.busy,
                        maxLength: 500,
                        decoration: const InputDecoration(
                            labelText: correctionNoteLabel),
                        onChanged: cubit.setNote,
                      ),
                    Text('단가 ${unitPriceText(row.unitPrices)}'),
                    Text('금액 ${formatWonOrUnknown(row.amount)}'),
                    const SizedBox(height: 16),
                    const Text('새 날짜',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      onPressed: state.busy || locked || attaching
                          ? null
                          : () => _pickDay(context, cubit),
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(state.movedOn),
                    ),
                    if (locked)
                      Text(
                        receiptShareDateMessage,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    if (row.attachable) ...[
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        initialValue: state.attachLotId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: attachLotLabel),
                        items: [
                          const DropdownMenuItem<int>(
                            child: Text(pickPlaceholder),
                          ),
                          for (final lot in state.attachLots)
                            DropdownMenuItem<int>(
                              value: lot.lotId,
                              child: Text(
                                attachLotText(lot),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: state.busy ? null : cubit.pickAttachLot,
                      ),
                    ],
                    if (row.quantity < 0) ...[
                      const SizedBox(height: 16),
                      if (lotId != null && lotDay != null) ...[
                        OutlinedButton(
                          onPressed: state.busy
                              ? null
                              : () => Navigator.of(context).pop(
                                    DateMoveResult(
                                        lotId: lotId, lotDay: lotDay),
                                  ),
                          child: Text(goToIntakeLabel(lotDay)),
                        ),
                        if (!row.sourcePriceEditable)
                          Text(
                            sourceFixedMessage,
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                      ] else
                        Text(
                          noSourceMessage,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      if (row.fillable)
                        OutlinedButton(
                          onPressed: state.busy
                              ? null
                              : () => Navigator.of(context)
                                  .pop(const DateMoveResult(fill: true)),
                          child: const Text(fillButtonLabel),
                        ),
                    ],
                    RowDetails(row: row),
                    DateEditHistory(edits: row.dateEdits),
                    if (state.error.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(state.error,
                          style: TextStyle(color: colorScheme.error)),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: state.busy
                        ? null
                        : () => cubit.save(
                              row: row,
                              date: date,
                            ),
                    child: state.busy
                        ? const AppBusyLabel('저장')
                        : const Text('저장'),
                  ),
                ),
              ),
            ],
          );
        },
      );
}

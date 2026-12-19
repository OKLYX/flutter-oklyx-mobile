import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../utils/failure_text.dart';
import 'sold_out_confirm_sheet.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_confirm_dialog.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';

/// After a sold-out cancel, asks the master sold-out with the master
/// detail sold-out sheet (FEATURE_2612_12 / D3 · D27 · D28) — web twin
/// `OrderMasterSoldOutAsk`.
///
/// **File**: lib/features/master_product/presentation/widgets/
///   order_cancel_sold_out_flow.dart
///
/// Reads the master, opens [showSoldOutConfirmSheet] with the question,
/// runs E1 on [품절 처리] and shows the result lines. [취소] or a close
/// changes nothing (D11 · D18).
///
/// **Usage**:
/// ```dart
/// await runOrderCancelSoldOut(context, masterProductId: id);
/// ```
///
/// ⚠️ The caller decides whether to ask (askMasterSoldOutAfterCancel).
/// ❌ Do not reload the order here — the order side already did.
Future<void> runOrderCancelSoldOut(
  BuildContext context, {
  required int masterProductId,
}) async {
  final useCase = getIt<MasterProductUseCase>();
  final read = await useCase.getMaster(masterProductId);
  if (!context.mounted) {
    return;
  }
  if (read.isLeft()) {
    showErrorToast(context, kOrderCancelSoldOutReadFailed);
    return;
  }
  final master = read.toNullable()!;
  final ids = await showSoldOutConfirmSheet(
    context,
    masters: [master],
    showRelated: true,
    question: orderCancelSoldOutQuestion(master.name),
  );
  if (ids == null || !context.mounted) {
    return;
  }
  final result = await useCase.soldOut(ids);
  if (!context.mounted) {
    return;
  }
  final failure = result.fold((f) => f, (_) => null);
  if (failure != null) {
    showErrorToast(context, failureText(failure, kSoldOutFailedMessage));
    return;
  }
  final results = result.toNullable()!;
  await showAppConfirmDialog(
    context,
    title: '처리 결과',
    message: orderCancelSoldOutResultLines(results).join('\n'),
    showCancel: false,
  );
}

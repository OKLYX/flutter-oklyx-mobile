import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_oklyn_mobile/features/master_product/presentation/logic/master_stock_format.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/widgets/order_cancel_sold_out_flow.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';
import '../bloc/order_detail_cubit.dart';

const Map<String, Set<String>> _soldOutCancelReasons = {
  'COUPANG': {'OUT_OF_STOCK'},
  'ELEVENST': {'08', '09'},
  'LOTTEON': {'111'},
};

/// R1: the four sold-out cancel reasons that ask the master sold-out
/// afterwards (FEATURE_2612_12 / D2) — web twin in OrderEntity.ts.
bool isSoldOutCancelReason(String platform, String reasonCode) =>
    _soldOutCancelReasons[platform]?.contains(reasonCode) ?? false;

/// R2: after a succeeded sold-out cancel, re-reads the order detail and
/// asks the master sold-out when the line's master is neither sold out nor
/// stopped (FEATURE_2612_17 / D18) (FEATURE_2612_12 / D3 · D5 · D7 · D27).
/// ⚠️ Call only after `cancelled` is not empty and
/// [isSoldOutCancelReason] is true.
Future<void> askMasterSoldOutAfterCancel(
  BuildContext context, {
  required int orderLineId,
}) async {
  final cubit = context.read<OrderDetailCubit>();
  await cubit.reload();
  if (!context.mounted) {
    return;
  }
  final detail = cubit.state.detail;
  if (cubit.state.error.isNotEmpty || detail == null) {
    showErrorToast(context, kOrderCancelSoldOutReadFailed);
    return;
  }
  final lineMaster = detail.lineMasterOf(orderLineId);
  final masterId = lineMaster?.masterProductId;
  if (masterId == null) {
    return;
  }
  final state = lineMaster!.masterStockState;
  if (state == 'SOLD_OUT' || state == 'STOPPED') {
    return;
  }
  await runOrderCancelSoldOut(context, masterProductId: masterId);
}

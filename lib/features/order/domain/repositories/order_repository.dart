import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../../data/models/cancel_reason_option.dart';
import '../../data/models/elevenst_cancel_request.dart';
import '../../data/models/elevenst_choices.dart';
import '../../data/models/elevenst_delivery_line.dart';
import '../../data/models/internal_stage_result.dart';
import '../../data/models/lotteon_cancel_request.dart';
import '../../data/models/lotteon_choices.dart';
import '../../data/models/lotteon_invoice_records.dart';
import '../../data/models/order_acknowledge_result.dart';
import '../../data/models/order_cancel_result.dart';
import '../../data/models/order_refresh_result.dart';
import '../../data/models/order_setting.dart';
import '../entities/order_detail.dart';
import '../entities/order_item.dart';
import '../entities/order_period.dart';
import '../entities/order_sync_result.dart';
import '../entities/sync_target.dart';

abstract class OrderRepository {
  /// 주문 목록 조회 (sellerId 미지정 시 전체)
  /// GET /api/orders?sellerId={sellerId}&from={from}&to={to}
  /// [from]/[to] 미지정 시 서버 기본 창(최근 2주).
  Future<Either<Failure, List<OrderItem>>> getOrders({
    int? sellerId,
    String? from,
    String? to,
  });

  /// 주문 동기화 (외부 마켓플레이스 → 내부 DB)
  /// POST /api/orders/sync?accountId={accountId} 또는 ?sellerId={sellerId}
  /// [accountId] 를 주면 그 계정만 동기화한다(둘 중 하나만 전송).
  /// ⚠️ 조회 범위는 서버가 정한다(기본 preset = QUICK).
  Future<Either<Failure, OrderSyncResult>> syncOrders({
    int? sellerId,
    int? accountId,
  });

  /// 기간 백필 (빈 달을 쿠팡에서 불러오기)
  /// POST /api/orders/sync/period?accountId={accountId}&from={from}&to={to}
  /// 계정 1건 단위. 응답은 건수 요약만이고 목록은 포함되지 않는다.
  Future<Either<Failure, OrderSyncResult>> syncPeriod({
    required int accountId,
    required String from,
    required String to,
  });

  /// 동기화 대상 채널 목록 (진행 표시·재시도·상태 배너용)
  /// GET /api/orders/sync/targets?sellerId={sellerId}
  Future<Either<Failure, List<SyncTarget>>> getSyncTargets({int? sellerId});

  /// 월별 주문 건수 (기간 드롭다운 라벨의 '(데이터 없음)' 판정용)
  /// GET /api/orders/months
  Future<Either<Failure, List<OrderMonth>>> getOrderMonths();

  /// 발주처리 (결제완료 → 상품준비중)
  /// POST /api/admin/orders/acknowledge  body: {"orderItemIds":[...]}
  /// 라인 id 만 보낸다 — 박스 dedupe·상태 필터는 서버가 한다(PLAN 2609_17 D1·D2).
  Future<Either<Failure, OrderAcknowledgeResult>> acknowledgeOrders(
    List<int> orderItemIds,
  );

  /// 주문 상태 갱신 (쿠팡 단건 조회 → 로컬 상태 반영, FEATURE_2609_50)
  /// POST /api/orders/refresh  body: {"orderItemIds":[...]}
  /// 라인 id 를 보내지만 조회·보고 단위는 **주문번호**다 — dedupe 는 서버가 한다(D1).
  Future<Either<Failure, OrderRefreshResult>> refreshOrders(
    List<int> orderItemIds,
  );

  /// 취소 사유 목록 (서버 소유, PLAN 2609_25 D4)
  /// GET /api/admin/orders/cancel-reasons
  Future<Either<Failure, List<CancelReasonOption>>> getCancelReasons();

  /// 발송 전 주문 취소 (결제완료 → 즉시취소 / 상품준비중 → 출고중지)
  /// POST /api/admin/orders/cancel  body: {"lines":[{orderItemId,quantity}],"reason":"..."}
  Future<Either<Failure, OrderCancelResult>> cancelOrders(
    List<Map<String, dynamic>> lines,
    String reason,
  );

  /// 내부 발주처리 (FEATURE_2609_75 / D1) — 쿠팡 호출 없음.
  Future<Either<Failure, InternalStageResult>> markInternal(
    List<int> orderItemIds,
  );

  /// 내부 발주 해제 (D18 행1).
  Future<Either<Failure, InternalStageResult>> releaseInternal(
    List<int> orderItemIds,
  );

  /// 주문관리 설정 조회 (D12).
  Future<Either<Failure, OrderSetting>> getOrderSetting();

  /// 주문관리 설정 저장 — 'HH:mm'(한국시간).
  Future<Either<Failure, OrderSetting>> updateOrderSetting(
    String reservedShipmentTime,
  );

  /// [예약 취소] (FEATURE_2609_75 / D18 행2) — 쿠팡 호출 없음.
  Future<Either<Failure, InternalStageResult>> cancelReservedItems(
    List<int> orderItemIds,
  );

  /// 11st cancel requests of one order line (FEATURE_2610_17 / D19).
  Future<Either<Failure, List<ElevenstCancelRequest>>>
      getElevenstCancelRequests(int orderItemId);

  /// [취소 승인] (D37). Unit on success.
  Future<Either<Failure, Unit>> approveElevenstCancel(int requestId);

  /// Adds extra parcel invoices to one shipment bundle (FEATURE_2611_35 D14).
  Future<Either<Failure, Unit>> addExtraParcels(
      int orderShipmentId, List<String> invoiceNumbers);

  /// Registers the real invoice of a market-direct bundle (FEATURE_2612_02
  /// D10).
  Future<Either<Failure, Unit>> registerMarketDirectInvoice(
      int orderShipmentId, String deliveryCompanyCode, String invoiceNumber);

  /// Deletes one extra parcel invoice (FEATURE_2611_35 D19 · D22).
  Future<Either<Failure, Unit>> deleteParcel(int parcelId);

  /// FEATURE_2612_01 R1 · D17 — null = 「택배사 모름」.
  Future<Either<Failure, Unit>> assignParcelCarrier(
      List<int> parcelIds, String? carrierCode);

  /// [취소 거부] (D38) — carrier · invoice · 'yyyy-MM-dd'.
  Future<Either<Failure, Unit>> rejectElevenstCancel(
    int requestId, {
    required String deliveryCompanyCode,
    required String invoiceNumber,
    required String sendDate,
  });

  /// The 13 seller-return reasons (D39 ⑤).
  Future<Either<Failure, List<CancelReasonOption>>> getElevenstReturnReasons();

  /// [판매자가 대신 반품 신청] (D35 · D36 · D39 ⑤).
  Future<Either<Failure, Unit>> requestElevenstReturn(
    int orderItemId,
    Map<String, dynamic> body,
  );

  /// The reason lists of D61 · D62 · D63.
  Future<Either<Failure, ElevenstChoices>> getElevenstChoices();

  /// 11st sale refusal of the whole line (D61).
  Future<Either<Failure, OrderCancelResult>> cancelElevenstLine(
      int orderItemId, int quantity, String reasonCode, String reasonText);

  /// [책임사유 오류로 거부] (D62).
  Future<Either<Failure, Unit>> rejectElevenstCancelFault(
      int requestId, Map<String, dynamic> body);

  /// Lines of the same 11st delivery (D64).
  Future<Either<Failure, List<ElevenstDeliveryLine>>> getElevenstDeliveryLines(
      int orderItemId);

  /// [발송지연 안내] (D63).
  Future<Either<Failure, Unit>> sendElevenstDeliveryDelay(
      int orderItemId, Map<String, dynamic> body);

  /// [방문수령 완료] (D66).
  Future<Either<Failure, Unit>> completeElevenstVisitPickup(
      int orderItemId, String certCode);

  /// [입고완료 처리] (D67).
  Future<Either<Failure, Unit>> confirmElevenstStock(int orderItemId);

  /// LotteON reason lists of the order detail (FEATURE_2611_23 / D58).
  Future<Either<Failure, LotteonChoices>> getLotteonChoices();

  /// Open LotteON cancel requests of one order line (D24).
  Future<Either<Failure, List<LotteonCancelRequest>>> getLotteonCancelRequests(
      int orderItemId);

  /// [취소 승인] of a LotteON cancel request (D24).
  Future<Either<Failure, Unit>> approveLotteonCancel(int requestId);

  /// [취소 거부] of a LotteON cancel request (D24).
  Future<Either<Failure, Unit>> rejectLotteonCancel(int requestId,
      {required String reasonCode, required String reasonText});

  /// [발송 약정일 안내] (D26).
  Future<Either<Failure, Unit>> sendLotteonDeliveryAppointment(
      int orderItemId, Map<String, dynamic> body);

  /// [주문 취소] of a LotteON line — the whole line (D25).
  Future<Either<Failure, OrderCancelResult>> cancelLotteonLine(
      int orderItemId, int quantity, String reasonCode, String reasonText);

  /// LotteON shipping records of the delivery of one line (D19 ⑥-5).
  Future<Either<Failure, List<LotteonInvoiceRecords>>> getLotteonInvoiceRecords(
      int orderItemId);

  /// One order line as a list row (「재고 부족 주문」 alert, FEATURE_2612_03 D52).
  Future<Either<Failure, OrderItem>> getOrderRow(int orderLineId);

  /// Shared order detail of the order the tapped line belongs to
  /// (FEATURE_2611_07 / D18 · D30).
  Future<Either<Failure, OrderDetail>> getOrderDetail(int orderLineId);

  /// The same order detail by a parcel (「포장 작업」 「오늘 완료」, D30).
  Future<Either<Failure, OrderDetail>> getParcelOrderDetail(int parcelId);
}

import 'package:dio/dio.dart';
import 'package:flutter_oklyn_mobile/core/constants/app_constants.dart';
import 'package:flutter_oklyn_mobile/core/error/exceptions.dart';
import '../models/cancel_reason_option.dart';
import '../models/elevenst_cancel_request.dart';
import '../models/elevenst_choices.dart';
import '../models/elevenst_delivery_line.dart';
import '../models/internal_stage_result.dart';
import '../models/lotteon_cancel_request.dart';
import '../models/lotteon_choices.dart';
import '../models/lotteon_invoice_records.dart';
import '../models/order_acknowledge_result.dart';
import '../models/order_cancel_result.dart';
import '../models/order_detail_model.dart';
import '../models/order_model.dart';
import '../models/order_refresh_result.dart';
import '../models/order_setting.dart';
import '../models/sync_target_model.dart';

abstract class OrderRemoteDataSource {
  /// GET /api/orders?sellerId={sellerId}&from={from}&to={to}
  /// Returns the order list (응답 data 는 OrderItem 배열).
  ///
  /// [from]/[to] 는 'YYYY-MM-DD'. 둘 다 생략하면 서버 기본 창(최근 2주)을 탄다.
  Future<List<OrderModel>> getOrders({int? sellerId, String? from, String? to});

  /// POST /api/orders/sync?accountId={accountId} 또는 ?sellerId={sellerId}
  /// 동기화 후 갱신된 주문 목록 + 건수 요약을 반환한다.
  ///
  /// ⚠️ 서버 우선순위는 accountId > sellerId 다. 둘을 함께 보내면 응답 목록의
  /// 스코프가 헷갈리므로 **하나만** 보낸다(accountId 가 있으면 그것만).
  ///
  /// ⚠️ 조회 범위는 서버가 정한다(기본 preset = QUICK) — 화면이 범위를 선언하지 않는다.
  Future<OrderSyncResultModel> syncOrders({int? sellerId, int? accountId});

  /// POST /api/orders/sync/period?accountId={accountId}&from={from}&to={to}
  /// 계정 1건의 지정 기간을 불러온다. 응답에 목록은 없다(건수 요약만).
  Future<OrderSyncResultModel> syncPeriod({
    required int accountId,
    required String from,
    required String to,
  });

  /// GET /api/orders/sync/targets?sellerId={sellerId}
  /// Sync target channels (active + COUPANG or ELEVENST, FEATURE_2610_17 / D9).
  /// No credentials are in the response.
  Future<List<SyncTargetModel>> getSyncTargets({int? sellerId});

  /// GET /api/orders/months → [{ym, count}] 최신순.
  /// 파라미터 없음 — 판매자 필터와 무관한 전체 기준이다(라벨 '(데이터 없음)' 판정 전용).
  Future<List<OrderMonthModel>> getOrderMonths();

  /// POST /api/admin/orders/acknowledge  body: {"orderItemIds":[...]}
  /// 발주처리(결제완료 → 상품준비중). 라인 id 만 보낸다 — 박스 dedupe·상태 필터는
  /// 서버가 한다(PLAN 2609_17 D1·D2).
  Future<OrderAcknowledgeResult> acknowledgeOrders(List<int> orderItemIds);

  /// POST /api/orders/refresh  body: {"orderItemIds":[...]}
  /// 선택한 주문을 쿠팡에서 다시 읽어 로컬 상태를 맞춘다(FEATURE_2609_50).
  ///
  /// 🔴 경로가 `/api/admin/orders` 가 **아니다** — 상태 갱신은 ADMIN 전용이 아니라
  /// 인증만 필요하다(D2). [acknowledgeOrders] 를 본떠 쓰되 경로까지 따라가지 말 것.
  Future<OrderRefreshResult> refreshOrders(List<int> orderItemIds);

  /// GET /api/admin/orders/cancel-reasons → [{code,label}]
  /// 취소 사유 목록. **목록의 소유자는 서버다** — 모바일에 코드→라벨 상수를 두지 않는다
  /// (PLAN 2609_25 D4).
  Future<List<CancelReasonOption>> getCancelReasons();

  /// POST /api/admin/orders/cancel  body: {"lines":[{orderItemId,quantity}],"reason":"..."}
  /// 발송 전 주문 취소(결제완료 → 즉시취소, 상품준비중 → 출고중지).
  /// 계정→주문번호→박스 그룹핑과 상태 필터는 서버가 한다(D1·D2).
  Future<OrderCancelResult> cancelOrders(
    List<Map<String, dynamic>> lines,
    String reason,
  );

  /// POST /api/admin/orders/internal-acknowledge  body: {"orderItemIds":[...]}
  /// 내부 발주처리 — 쿠팡에 보내지 않는다(FEATURE_2609_75 / D1). 대상 판정은 서버가 한다.
  Future<InternalStageResult> markInternal(List<int> orderItemIds);

  /// POST /api/admin/orders/internal-acknowledge/release  body: {"orderItemIds":[...]}
  Future<InternalStageResult> releaseInternal(List<int> orderItemIds);

  /// GET /api/admin/order-settings → {reservedShipmentTime, nextExecuteAt}
  Future<OrderSetting> getOrderSetting();

  /// PUT /api/admin/order-settings  body: {"reservedShipmentTime":"HH:mm"}
  Future<OrderSetting> updateOrderSetting(String reservedShipmentTime);

  /// POST /api/admin/reserved-shipments/items/cancel  body: {"orderItemIds":[...]}
  /// [예약 취소] — 발송대기중 → 내부 상품준비중(FEATURE_2609_75 / D18 행2). 쿠팡 호출 없음.
  Future<InternalStageResult> cancelReservedItems(List<int> orderItemIds);

  /// GET /api/orders/{orderItemId}/elevenst-cancel-requests (FEATURE_2610_17 / D19).
  Future<List<ElevenstCancelRequest>> getElevenstCancelRequests(
      int orderItemId);

  /// POST /api/admin/elevenst-cancel-requests/{id}/approve (D37 — cannot be undone).
  Future<void> approveElevenstCancel(int requestId);

  /// POST body: {"orderShipmentId", "invoiceNumbers"} — extra parcel
  /// invoices kept only in our system (FEATURE_2611_35 D14).
  Future<void> addExtraParcels(
      int orderShipmentId, List<String> invoiceNumbers);

  /// POST body: {"orderShipmentId", "deliveryCompanyCode", "invoiceNumber"} —
  /// the real invoice of a Coupang bundle whose representative is
  /// 777777777777 (FEATURE_2612_02 D10).
  Future<void> registerMarketDirectInvoice(
      int orderShipmentId, String deliveryCompanyCode, String invoiceNumber);

  /// DELETE by parcel id — removes one extra parcel invoice record
  /// (FEATURE_2611_35 D19 · D22).
  Future<void> deleteParcel(int parcelId);

  /// PUT body: {"parcelIds", "carrierCode"} — a carrier picked by hand;
  /// null = back to 「택배사 모름」 (FEATURE_2612_01 R1 · D17).
  Future<void> assignParcelCarrier(List<int> parcelIds, String? carrierCode);

  /// POST /api/admin/elevenst-cancel-requests/{id}/reject
  /// body: {"deliveryCompanyCode","invoiceNumber","sendDate":"yyyy-MM-dd"} (D38).
  Future<void> rejectElevenstCancel(int requestId, Map<String, dynamic> body);

  /// GET /api/orders/elevenst-return-reasons — the 13 reason codes (D39 ⑤).
  Future<List<CancelReasonOption>> getElevenstReturnReasons();

  /// POST /api/admin/orders/{orderItemId}/elevenst-return-request (D35 · D36 · D39 ⑤).
  Future<void> requestElevenstReturn(
      int orderItemId, Map<String, dynamic> body);

  /// GET /api/orders/elevenst-choices — the reason lists of D61 · D62 · D63.
  Future<ElevenstChoices> getElevenstChoices();

  /// POST /api/admin/orders/cancel with `reasonCode` · `reasonText` — 11st sale
  /// refusal of the whole line (D61); [quantity] only passes the request check.
  Future<OrderCancelResult> cancelElevenstLine(
      int orderItemId, int quantity, String reasonCode, String reasonText);

  /// POST /api/admin/elevenst-cancel-requests/{id}/reject-fault (D62).
  Future<void> rejectElevenstCancelFault(
      int requestId, Map<String, dynamic> body);

  /// GET /api/orders/{orderItemId}/elevenst-delivery-lines (D64).
  Future<List<ElevenstDeliveryLine>> getElevenstDeliveryLines(int orderItemId);

  /// POST /api/admin/orders/{orderItemId}/elevenst-delivery-delay (D63).
  Future<void> sendElevenstDeliveryDelay(
      int orderItemId, Map<String, dynamic> body);

  /// POST /api/admin/orders/{orderItemId}/elevenst-visit-pickup (D66).
  Future<void> completeElevenstVisitPickup(int orderItemId, String certCode);

  /// POST /api/admin/orders/{orderItemId}/elevenst-stock-confirm (D67).
  Future<void> confirmElevenstStock(int orderItemId);

  /// LotteON reason lists of the order detail (FEATURE_2611_23 / D58).
  Future<LotteonChoices> getLotteonChoices();

  /// Open LotteON cancel requests of one order line (FEATURE_2611_23 / D24).
  Future<List<LotteonCancelRequest>> getLotteonCancelRequests(
      int orderItemId);

  /// [취소 승인] of a LotteON cancel request (D24 — cannot be undone).
  Future<void> approveLotteonCancel(int requestId);

  /// [취소 거부] of a LotteON cancel request (D24).
  Future<void> rejectLotteonCancel(int requestId,
      {required String reasonCode, required String reasonText});

  /// [발송 약정일 안내] of a LotteON order (D26).
  Future<void> sendLotteonDeliveryAppointment(
      int orderItemId, Map<String, dynamic> body);

  /// POST /api/admin/orders/cancel with `reasonCode` · `reasonText` — LotteON
  /// seller cancel of the whole line (D25).
  Future<OrderCancelResult> cancelLotteonLine(
      int orderItemId, int quantity, String reasonCode, String reasonText);

  /// LotteON shipping records of the delivery of one line (D19 ⑥-5).
  Future<List<LotteonInvoiceRecords>> getLotteonInvoiceRecords(
      int orderItemId);

  /// GET /api/orders/lines/{orderLineId} — one order line as a list row
  /// (FEATURE_2612_03 D52). Errors are thrown as [DioException].
  Future<OrderModel> getOrderRow(int orderLineId);

  /// GET /api/orders/lines/{orderLineId}/detail — the shared order detail of
  /// the order this line belongs to (FEATURE_2611_07 / D30 ①, any logged-in
  /// user). Errors are thrown as [DioException].
  Future<OrderDetailModel> getOrderDetail(int orderLineId);

  /// GET /api/admin/packing/parcels/{id}/order — the same detail by a parcel
  /// (D30 ②, ADMIN only). Errors are thrown as [DioException].
  Future<OrderDetailModel> getParcelOrderDetail(int parcelId);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio dio;

  OrderRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<OrderModel>> getOrders({
    int? sellerId,
    String? from,
    String? to,
  }) async {
    try {
      // null 은 빼고 조립한다 — {'from': null} 을 보내면 Dio 가 '?from=' 을 붙이고
      // 서버는 400 이다(PLAN D5).
      final params = <String, dynamic>{
        if (sellerId != null) 'sellerId': sellerId,
        if (from != null) 'from': from,
        if (to != null) 'to': to,
      };
      final response = await dio.get(
        '/api/orders',
        queryParameters: params.isEmpty ? null : params,
      );
      // 백엔드 ResponseDTO 래퍼: response.data = { status, data: [...] }
      // 결과가 없을 때 data: null 로 내려올 수 있어 빈 리스트로 처리한다.
      final data = response.data['data'];
      if (data is! List) return [];
      return data
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Failed to fetch orders');
    }
  }

  @override
  Future<OrderSyncResultModel> syncOrders({
    int? sellerId,
    int? accountId,
  }) async {
    try {
      // Sent as query params without a body: accountId only for an
      // account-level call, otherwise sellerId only (server priority
      // accountId > sellerId).
      // The server calls the marketplace (Coupang · 11st) live → may exceed the
      // default 30 s, so this call gets its own longer timeout. It is sized for
      // one account, so it is roomier than the full sync.
      final response = await dio.post(
        '/api/orders/sync',
        // 범위 파라미터를 보내지 않는다 — 서버 기본값(QUICK)이 화면이 원하는 범위와 같다.
        queryParameters: accountId != null
            ? {'accountId': accountId}
            : (sellerId != null ? {'sellerId': sellerId} : null),
        options: Options(
          receiveTimeout:
              const Duration(seconds: AppConstants.coupangReceiveTimeout),
        ),
      );
      final data = response.data['data'];
      if (data is! Map<String, dynamic>) {
        final message = response.data is Map ? response.data['message'] : null;
        throw Exception(message?.toString() ?? 'Failed to sync orders');
      }
      return OrderSyncResultModel.fromJson(data);
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map && body['message'] != null) {
        throw Exception(body['message'].toString());
      }
      throw Exception(e.message ?? 'Failed to sync orders');
    }
  }

  @override
  Future<OrderSyncResultModel> syncPeriod({
    required int accountId,
    required String from,
    required String to,
  }) async {
    try {
      // 셋 다 필수라 조건부 조립이 필요 없다.
      // syncOrders 와 동일하게 쿠팡 실시간 조회라 receiveTimeout 을 연장한다.
      final response = await dio.post(
        '/api/orders/sync/period',
        queryParameters: {
          'accountId': accountId,
          'from': from,
          'to': to,
        },
        options: Options(
          receiveTimeout:
              const Duration(seconds: AppConstants.coupangReceiveTimeout),
        ),
      );
      final data = response.data['data'];
      if (data is! Map<String, dynamic>) {
        final message = response.data is Map ? response.data['message'] : null;
        throw Exception(message?.toString() ?? 'Failed to sync period');
      }
      // 응답에 orders 가 없어도 fromJson 이 빈 리스트로 견딘다.
      return OrderSyncResultModel.fromJson(data);
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map && body['message'] != null) {
        throw Exception(body['message'].toString());
      }
      throw Exception(e.message ?? 'Failed to sync period');
    }
  }

  @override
  Future<List<SyncTargetModel>> getSyncTargets({int? sellerId}) async {
    try {
      // DB 조회만 하므로 타임아웃 연장 불필요.
      final response = await dio.get(
        '/api/orders/sync/targets',
        queryParameters: sellerId != null ? {'sellerId': sellerId} : null,
      );
      final data = response.data['data'];
      if (data is! List) return [];
      return data
          .map((e) => SyncTargetModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Failed to fetch sync targets');
    }
  }

  @override
  Future<List<OrderMonthModel>> getOrderMonths() async {
    try {
      final response = await dio.get('/api/orders/months');
      final data = response.data['data'];
      if (data is! List) return [];
      return data
          .map((e) => OrderMonthModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Failed to fetch order months');
    }
  }

  @override
  Future<OrderAcknowledgeResult> acknowledgeOrders(
    List<int> orderItemIds,
  ) async {
    // ⚠️ 이 메서드에만 try/catch 가 없다 — DioException 을 그대로 위로 올린다
    // (shipping_label_remote_datasource 와 같은 형태). 형제 메서드처럼 plain Exception 으로
    // 바꿔 던지면 OrderRepositoryImpl 의 `on DioException` 분기를 지나쳐
    // statusCode 가 사라지고, BLoC 의 403 판정이 영원히 false 가 된다.
    final response = await dio.post(
      '/api/admin/orders/acknowledge',
      data: {'orderItemIds': orderItemIds},
      options: Options(
        // The server calls the marketplace confirmation API live (Coupang ·
        // 11st) → may exceed the default 30 s, so it gets its own timeout.
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
    return OrderAcknowledgeResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<OrderRefreshResult> refreshOrders(List<int> orderItemIds) async {
    // ⚠️ acknowledgeOrders 와 같은 규칙 — DioException 을 그대로 위로 올린다.
    // plain Exception 으로 바꿔 던지면 statusCode 와 서버 본문 message 가 사라져
    // 50건 상한 같은 400 사유를 사용자에게 보여줄 수 없다(D3).
    final response = await dio.post(
      '/api/orders/refresh',
      data: {'orderItemIds': orderItemIds},
      options: Options(
        // 서버가 주문마다 쿠팡 단건 조회를 실호출 → 기본 30초를 초과할 수 있어 개별 연장.
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
    return OrderRefreshResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<CancelReasonOption>> getCancelReasons() async {
    // ⚠️ 다른 조회 메서드와 달리 try/catch 로 감싸지 않는다 — 이 엔드포인트도 ADMIN 전용이라
    // USER 계정은 여기서 먼저 403 을 받는다. plain Exception 으로 바꿔 던지면 statusCode 가
    // 사라져 BLoC 이 403 을 "로드 실패" 로 오인하고 섹션을 계속 띄운다.
    final response = await dio.get('/api/admin/orders/cancel-reasons');
    final data = response.data['data'];
    if (data is! List) return [];
    return data
        .map((e) => CancelReasonOption.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<OrderCancelResult> cancelOrders(
    List<Map<String, dynamic>> lines,
    String reason,
  ) async {
    // ⚠️ acknowledgeOrders 와 같은 규칙 — DioException 을 그대로 위로 올려 403 판정을 살린다.
    final response = await dio.post(
      '/api/admin/orders/cancel',
      data: {'lines': lines, 'reason': reason},
      options: Options(
        // 서버가 쿠팡 취소 API 를 실호출 → 기본 30초를 초과할 수 있어 개별 연장.
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
    return OrderCancelResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  // ⚠️ 아래 4개도 acknowledgeOrders 와 같은 규칙 — try/catch 없이 DioException 을 올려 403·400 판정을 살린다.
  // DB 만 바꾸는 호출이라 receiveTimeout 을 늘리지 않는다.
  @override
  Future<InternalStageResult> markInternal(List<int> orderItemIds) async {
    final response = await dio.post(
      '/api/admin/orders/internal-acknowledge',
      data: {'orderItemIds': orderItemIds},
    );
    return InternalStageResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<InternalStageResult> releaseInternal(List<int> orderItemIds) async {
    final response = await dio.post(
      '/api/admin/orders/internal-acknowledge/release',
      data: {'orderItemIds': orderItemIds},
    );
    return InternalStageResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<OrderSetting> getOrderSetting() async {
    final response = await dio.get('/api/admin/order-settings');
    return OrderSetting.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<OrderSetting> updateOrderSetting(String reservedShipmentTime) async {
    final response = await dio.put(
      '/api/admin/order-settings',
      data: {'reservedShipmentTime': reservedShipmentTime},
    );
    return OrderSetting.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<InternalStageResult> cancelReservedItems(
      List<int> orderItemIds) async {
    final response = await dio.post(
      '/api/admin/reserved-shipments/items/cancel',
      data: {'orderItemIds': orderItemIds},
    );
    return InternalStageResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  // FEATURE_2610_17 — same rule as acknowledgeOrders: no try/catch, the
  // DioException goes up so the repository keeps the 403 · 400 · 502 status.
  // The 11st writes call 11st live, so they get the longer receive timeout.
  @override
  Future<List<ElevenstCancelRequest>> getElevenstCancelRequests(
      int orderItemId) async {
    final response =
        await dio.get('/api/orders/$orderItemId/elevenst-cancel-requests');
    final data = response.data['data'];
    if (data is! List) return [];
    return data
        .map((e) => ElevenstCancelRequest.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> approveElevenstCancel(int requestId) async {
    await dio.post(
      '/api/admin/elevenst-cancel-requests/$requestId/approve',
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  // DB only (no marketplace call) → no receiveTimeout extension.
  @override
  Future<void> addExtraParcels(
      int orderShipmentId, List<String> invoiceNumbers) async {
    await dio.post(
      '/api/admin/shipment-parcels',
      data: {
        'orderShipmentId': orderShipmentId,
        'invoiceNumbers': invoiceNumbers,
      },
    );
  }

  // DB only (no marketplace call) → no receiveTimeout extension.
  @override
  Future<void> registerMarketDirectInvoice(int orderShipmentId,
      String deliveryCompanyCode, String invoiceNumber) async {
    await dio.post(
      '/api/admin/shipment-parcels/market-direct',
      data: {
        'orderShipmentId': orderShipmentId,
        'deliveryCompanyCode': deliveryCompanyCode,
        'invoiceNumber': invoiceNumber,
      },
    );
  }

  @override
  Future<void> deleteParcel(int parcelId) async {
    await dio.delete('/api/admin/shipment-parcels/$parcelId');
  }

  @override
  Future<void> assignParcelCarrier(
      List<int> parcelIds, String? carrierCode) async {
    final response = await dio.put(
      '/api/admin/shipment-parcels/carrier',
      data: {'parcelIds': parcelIds, 'carrierCode': carrierCode},
    );
    // DioClient lets 4xx through (validateStatus < 500) — turn it into
    // ServerException so the 400 text reaches the screen.
    final code = response.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      final body = response.data;
      final message = body is Map && body['message'] is String
          ? body['message'] as String
          : '';
      throw ServerException(message, statusCode: code);
    }
  }

  @override
  Future<void> rejectElevenstCancel(
      int requestId, Map<String, dynamic> body) async {
    await dio.post(
      '/api/admin/elevenst-cancel-requests/$requestId/reject',
      data: body,
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  @override
  Future<List<CancelReasonOption>> getElevenstReturnReasons() async {
    final response = await dio.get('/api/orders/elevenst-return-reasons');
    final data = response.data['data'];
    if (data is! List) return [];
    return data
        .map((e) => CancelReasonOption.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> requestElevenstReturn(
      int orderItemId, Map<String, dynamic> body) async {
    await dio.post(
      '/api/admin/orders/$orderItemId/elevenst-return-request',
      data: body,
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  // FEATURE_2610_17 / D61 ~ D67 — the reads are our own DB; the writes call
  // 11st live, so they get the longer receive timeout like the writes above.
  @override
  Future<ElevenstChoices> getElevenstChoices() async {
    final response = await dio.get('/api/orders/elevenst-choices');
    final data = response.data['data'];
    if (data is! Map<String, dynamic>) return ElevenstChoices.empty;
    return ElevenstChoices.fromJson(data);
  }

  @override
  Future<OrderCancelResult> cancelElevenstLine(int orderItemId, int quantity,
      String reasonCode, String reasonText) async {
    final response = await dio.post(
      '/api/admin/orders/cancel',
      data: {
        'lines': [
          {'orderItemId': orderItemId, 'quantity': quantity},
        ],
        'reasonCode': reasonCode,
        'reasonText': reasonText,
      },
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
    return OrderCancelResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> rejectElevenstCancelFault(
      int requestId, Map<String, dynamic> body) async {
    await dio.post(
      '/api/admin/elevenst-cancel-requests/$requestId/reject-fault',
      data: body,
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  @override
  Future<List<ElevenstDeliveryLine>> getElevenstDeliveryLines(
      int orderItemId) async {
    final response =
        await dio.get('/api/orders/$orderItemId/elevenst-delivery-lines');
    final data = response.data['data'];
    if (data is! List) return [];
    return data
        .map((e) => ElevenstDeliveryLine.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> sendElevenstDeliveryDelay(
      int orderItemId, Map<String, dynamic> body) async {
    await dio.post(
      '/api/admin/orders/$orderItemId/elevenst-delivery-delay',
      data: body,
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  @override
  Future<void> completeElevenstVisitPickup(
      int orderItemId, String certCode) async {
    await dio.post(
      '/api/admin/orders/$orderItemId/elevenst-visit-pickup',
      data: {'certCode': certCode},
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  @override
  Future<void> confirmElevenstStock(int orderItemId) async {
    await dio.post(
      '/api/admin/orders/$orderItemId/elevenst-stock-confirm',
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  // FEATURE_2611_23 — same rule as the 11st calls above: no try/catch. The
  // writes and the record list call LotteON live → the longer receive timeout.
  @override
  Future<LotteonChoices> getLotteonChoices() async {
    final response = await dio.get('/api/orders/lotteon-choices');
    final data = response.data['data'];
    if (data is! Map<String, dynamic>) {
      return LotteonChoices.empty;
    }
    return LotteonChoices.fromJson(data);
  }

  @override
  Future<List<LotteonCancelRequest>> getLotteonCancelRequests(
      int orderItemId) async {
    final response =
        await dio.get('/api/orders/$orderItemId/lotteon-cancel-requests');
    final data = response.data['data'];
    if (data is! List) {
      return [];
    }
    return data
        .map((e) => LotteonCancelRequest.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> approveLotteonCancel(int requestId) async {
    await dio.post(
      '/api/admin/lotteon-cancel-requests/$requestId/approve',
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  @override
  Future<void> rejectLotteonCancel(int requestId,
      {required String reasonCode, required String reasonText}) async {
    await dio.post(
      '/api/admin/lotteon-cancel-requests/$requestId/reject',
      data: {'reasonCode': reasonCode, 'reasonText': reasonText},
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  @override
  Future<void> sendLotteonDeliveryAppointment(
      int orderItemId, Map<String, dynamic> body) async {
    await dio.post(
      '/api/admin/orders/$orderItemId/lotteon-delivery-appointment',
      data: body,
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
  }

  @override
  Future<OrderCancelResult> cancelLotteonLine(int orderItemId, int quantity,
      String reasonCode, String reasonText) async {
    final response = await dio.post(
      '/api/admin/orders/cancel',
      data: {
        'lines': [
          {'orderItemId': orderItemId, 'quantity': quantity},
        ],
        'reasonCode': reasonCode,
        'reasonText': reasonText,
      },
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
    return OrderCancelResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<LotteonInvoiceRecords>> getLotteonInvoiceRecords(
      int orderItemId) async {
    final response = await dio.get(
      '/api/orders/$orderItemId/lotteon-invoice-records',
      options: Options(
        receiveTimeout:
            const Duration(seconds: AppConstants.coupangReceiveTimeout),
      ),
    );
    final data = response.data['data'];
    if (data is! List) {
      return [];
    }
    return data
        .map((e) => LotteonInvoiceRecords.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<OrderModel> getOrderRow(int orderLineId) async {
    final response = await dio.get('/api/orders/lines/$orderLineId');
    return OrderModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<OrderDetailModel> getOrderDetail(int orderLineId) async {
    final response = await dio.get('/api/orders/lines/$orderLineId/detail');
    return OrderDetailModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<OrderDetailModel> getParcelOrderDetail(int parcelId) async {
    final response =
        await dio.get('/api/admin/packing/parcels/$parcelId/order');
    return OrderDetailModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }
}

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/exceptions.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../../domain/entities/order_detail.dart';
import '../../domain/entities/order_item.dart';
import '../../domain/entities/order_period.dart';
import '../../domain/entities/order_sync_result.dart';
import '../../domain/entities/sync_target.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';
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
import '../models/order_refresh_result.dart';
import '../models/order_setting.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource remoteDataSource;

  OrderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<OrderItem>>> getOrders({
    int? sellerId,
    String? from,
    String? to,
  }) async {
    try {
      final orders = await remoteDataSource.getOrders(
        sellerId: sellerId,
        from: from,
        to: to,
      );
      return Right(orders.cast<OrderItem>());
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Failed to fetch orders',
          statusCode: e.response?.statusCode,
        ),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderSyncResult>> syncOrders({
    int? sellerId,
    int? accountId,
  }) async {
    try {
      final result = await remoteDataSource.syncOrders(
        sellerId: sellerId,
        accountId: accountId,
      );
      return Right(result);
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Failed to sync orders',
          statusCode: e.response?.statusCode,
        ),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderSyncResult>> syncPeriod({
    required int accountId,
    required String from,
    required String to,
  }) async {
    try {
      final result = await remoteDataSource.syncPeriod(
        accountId: accountId,
        from: from,
        to: to,
      );
      return Right(result);
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Failed to sync period',
          statusCode: e.response?.statusCode,
        ),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SyncTarget>>> getSyncTargets({int? sellerId}) async {
    try {
      final targets = await remoteDataSource.getSyncTargets(sellerId: sellerId);
      return Right(targets.cast<SyncTarget>());
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Failed to fetch sync targets',
          statusCode: e.response?.statusCode,
        ),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OrderMonth>>> getOrderMonths() async {
    try {
      final months = await remoteDataSource.getOrderMonths();
      return Right(months.cast<OrderMonth>());
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Failed to fetch order months',
          statusCode: e.response?.statusCode,
        ),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderAcknowledgeResult>> acknowledgeOrders(
    List<int> orderItemIds,
  ) async {
    try {
      final result = await remoteDataSource.acknowledgeOrders(orderItemIds);
      return Right(result);
    } on DioException catch (e) {
      // statusCode 를 살려 보낸다 — BLoC 이 403(ADMIN 아님)을 여기서만 알 수 있다.
      return Left(
        ServerFailure(
          e.message ?? 'Failed to acknowledge orders',
          statusCode: e.response?.statusCode,
        ),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderRefreshResult>> refreshOrders(
    List<int> orderItemIds,
  ) async {
    try {
      final result = await remoteDataSource.refreshOrders(orderItemIds);
      return Right(result);
    } on DioException catch (e) {
      // 서버 본문 message 를 우선 쓴다 — 50건 상한 같은 400 사유가 여기에만 있다(D3).
      final data = e.response?.data;
      final serverMessage =
          data is Map<String, dynamic> ? data['message'] as String? : null;
      return Left(
        ServerFailure(
          serverMessage ?? e.message ?? 'Failed to refresh orders',
          statusCode: e.response?.statusCode,
        ),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CancelReasonOption>>> getCancelReasons() async {
    try {
      final reasons = await remoteDataSource.getCancelReasons();
      return Right(reasons);
    } on DioException catch (e) {
      // statusCode 를 살려 보낸다 — 이 조회도 ADMIN 전용이라 403 이 섹션 숨김 신호다.
      return Left(
        ServerFailure(
          e.message ?? 'Failed to fetch cancel reasons',
          statusCode: e.response?.statusCode,
        ),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderCancelResult>> cancelOrders(
    List<Map<String, dynamic>> lines,
    String reason,
  ) async {
    try {
      final result = await remoteDataSource.cancelOrders(lines, reason);
      return Right(result);
    } on DioException catch (e) {
      // 400 은 사유가 여럿(수량 초과·빈 요청·라인 없음)이라 서버 본문 message 를 살린다.
      final body = e.response?.data;
      final message = body is Map && body['message'] != null
          ? body['message'].toString()
          : (e.message ?? 'Failed to cancel orders');
      return Left(
        ServerFailure(message, statusCode: e.response?.statusCode),
      );
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InternalStageResult>> markInternal(
    List<int> orderItemIds,
  ) async {
    try {
      return Right(await remoteDataSource.markInternal(orderItemIds));
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to mark internal'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InternalStageResult>> releaseInternal(
    List<int> orderItemIds,
  ) async {
    try {
      return Right(await remoteDataSource.releaseInternal(orderItemIds));
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to release internal'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderSetting>> getOrderSetting() async {
    try {
      return Right(await remoteDataSource.getOrderSetting());
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to load order setting'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderSetting>> updateOrderSetting(
    String reservedShipmentTime,
  ) async {
    try {
      return Right(
          await remoteDataSource.updateOrderSetting(reservedShipmentTime));
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to save order setting'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InternalStageResult>> cancelReservedItems(
    List<int> orderItemIds,
  ) async {
    try {
      return Right(await remoteDataSource.cancelReservedItems(orderItemIds));
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to cancel reservation'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // FEATURE_2610_17 — every failure keeps the server message and the status code
  // (403 hides the 11st buttons, 400 · 502 carry the server / 11st wording).
  @override
  Future<Either<Failure, List<ElevenstCancelRequest>>>
      getElevenstCancelRequests(int orderItemId) async {
    try {
      return Right(await remoteDataSource.getElevenstCancelRequests(orderItemId));
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to fetch cancel requests'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> approveElevenstCancel(int requestId) async {
    try {
      await remoteDataSource.approveElevenstCancel(requestId);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to approve the cancel request'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> addExtraParcels(
      int orderShipmentId, List<String> invoiceNumbers) async {
    try {
      await remoteDataSource.addExtraParcels(orderShipmentId, invoiceNumbers);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to add extra parcels'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> registerMarketDirectInvoice(int orderShipmentId,
      String deliveryCompanyCode, String invoiceNumber) async {
    try {
      await remoteDataSource.registerMarketDirectInvoice(
          orderShipmentId, deliveryCompanyCode, invoiceNumber);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to register the real invoice'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteParcel(int parcelId) async {
    try {
      await remoteDataSource.deleteParcel(parcelId);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to delete the parcel'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> assignParcelCarrier(
      List<int> parcelIds, String? carrierCode) async {
    try {
      await remoteDataSource.assignParcelCarrier(parcelIds, carrierCode);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to assign the carrier'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> rejectElevenstCancel(
    int requestId, {
    required String deliveryCompanyCode,
    required String invoiceNumber,
    required String sendDate,
  }) async {
    try {
      await remoteDataSource.rejectElevenstCancel(requestId, {
        'deliveryCompanyCode': deliveryCompanyCode,
        'invoiceNumber': invoiceNumber,
        'sendDate': sendDate,
      });
      return const Right(unit);
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to reject the cancel request'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CancelReasonOption>>>
      getElevenstReturnReasons() async {
    try {
      return Right(await remoteDataSource.getElevenstReturnReasons());
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to fetch return reasons'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> requestElevenstReturn(
    int orderItemId,
    Map<String, dynamic> body,
  ) async {
    try {
      await remoteDataSource.requestElevenstReturn(orderItemId, body);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(_serverFailure(e, 'Failed to request the return'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ElevenstChoices>> getElevenstChoices() =>
      _call(remoteDataSource.getElevenstChoices, 'Failed to fetch 11st reasons');

  @override
  Future<Either<Failure, OrderCancelResult>> cancelElevenstLine(
          int orderItemId, int quantity, String reasonCode, String reasonText) =>
      _call(
          () => remoteDataSource.cancelElevenstLine(
              orderItemId, quantity, reasonCode, reasonText),
          'Failed to cancel the order');

  @override
  Future<Either<Failure, Unit>> rejectElevenstCancelFault(
          int requestId, Map<String, dynamic> body) =>
      _call(() async {
        await remoteDataSource.rejectElevenstCancelFault(requestId, body);
        return unit;
      }, 'Failed to reject the cancel request');

  @override
  Future<Either<Failure, List<ElevenstDeliveryLine>>> getElevenstDeliveryLines(
          int orderItemId) =>
      _call(() => remoteDataSource.getElevenstDeliveryLines(orderItemId),
          'Failed to fetch the delivery lines');

  @override
  Future<Either<Failure, Unit>> sendElevenstDeliveryDelay(
          int orderItemId, Map<String, dynamic> body) =>
      _call(() async {
        await remoteDataSource.sendElevenstDeliveryDelay(orderItemId, body);
        return unit;
      }, 'Failed to send the delay notice');

  @override
  Future<Either<Failure, Unit>> completeElevenstVisitPickup(
          int orderItemId, String certCode) =>
      _call(() async {
        await remoteDataSource.completeElevenstVisitPickup(
            orderItemId, certCode);
        return unit;
      }, 'Failed to complete the visit pickup');

  @override
  Future<Either<Failure, Unit>> confirmElevenstStock(int orderItemId) =>
      _call(() async {
        await remoteDataSource.confirmElevenstStock(orderItemId);
        return unit;
      }, 'Failed to confirm the stock');

  // FEATURE_2611_23 — the LotteON order-detail calls, one [_call] each.
  @override
  Future<Either<Failure, LotteonChoices>> getLotteonChoices() =>
      _call(remoteDataSource.getLotteonChoices, '사유 목록을 불러오지 못했습니다.');

  @override
  Future<Either<Failure, List<LotteonCancelRequest>>> getLotteonCancelRequests(
          int orderItemId) =>
      _call(() => remoteDataSource.getLotteonCancelRequests(orderItemId),
          '취소 요청을 불러오지 못했습니다.');

  @override
  Future<Either<Failure, Unit>> approveLotteonCancel(int requestId) =>
      _call(() async {
        await remoteDataSource.approveLotteonCancel(requestId);
        return unit;
      }, '취소 승인에 실패했습니다. 다시 시도해주세요.');

  @override
  Future<Either<Failure, Unit>> rejectLotteonCancel(int requestId,
          {required String reasonCode, required String reasonText}) =>
      _call(() async {
        await remoteDataSource.rejectLotteonCancel(requestId,
            reasonCode: reasonCode, reasonText: reasonText);
        return unit;
      }, '취소 거부에 실패했습니다. 다시 시도해주세요.');

  @override
  Future<Either<Failure, Unit>> sendLotteonDeliveryAppointment(
          int orderItemId, Map<String, dynamic> body) =>
      _call(() async {
        await remoteDataSource.sendLotteonDeliveryAppointment(
            orderItemId, body);
        return unit;
      }, '발송 약정일 안내에 실패했습니다. 다시 시도해주세요.');

  @override
  Future<Either<Failure, OrderCancelResult>> cancelLotteonLine(int orderItemId,
          int quantity, String reasonCode, String reasonText) =>
      _call(
          () => remoteDataSource.cancelLotteonLine(
              orderItemId, quantity, reasonCode, reasonText),
          'Failed to cancel the order');

  @override
  Future<Either<Failure, List<LotteonInvoiceRecords>>> getLotteonInvoiceRecords(
          int orderItemId) =>
      _call(() => remoteDataSource.getLotteonInvoiceRecords(orderItemId),
          '발송 기록을 불러오지 못했습니다.');

  @override
  Future<Either<Failure, OrderItem>> getOrderRow(int orderLineId) =>
      _call(() => remoteDataSource.getOrderRow(orderLineId),
          '주문을 불러오지 못했습니다.');

  @override
  Future<Either<Failure, OrderDetail>> getOrderDetail(int orderLineId) =>
      _call(() => remoteDataSource.getOrderDetail(orderLineId),
          '주문 상세를 불러오지 못했습니다.');

  @override
  Future<Either<Failure, OrderDetail>> getParcelOrderDetail(int parcelId) =>
      _call(() => remoteDataSource.getParcelOrderDetail(parcelId),
          '주문 상세를 불러오지 못했습니다.');

  /// One call of the 11st order-detail actions (FEATURE_2610_17 / D61 ~ D67):
  /// a [DioException] keeps the server message and status code like the
  /// methods above.
  Future<Either<Failure, T>> _call<T>(
      Future<T> Function() call, String fallback) async {
    try {
      return Right(await call());
    } on DioException catch (e) {
      return Left(_serverFailure(e, fallback));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  /// 서버 본문 message 를 살린다(400 사유 — 「처리 중」·형식 오류). cancelOrders 와 같은 규칙.
  Failure _serverFailure(DioException e, String fallback) {
    final body = e.response?.data;
    final message = body is Map && body['message'] != null
        ? body['message'].toString()
        : (e.message ?? fallback);
    return ServerFailure(message, statusCode: e.response?.statusCode);
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_oklyn_mobile/core/error/exceptions.dart';
import '../models/seller_debt_json.dart';
import '../../domain/entities/seller_debt.dart';

/// Shipping cost setting · 「배송비 대납」 · seller debt calls (FEATURE_2612_10
/// PLAN §3-2 ~ §3-4). Every path is ADMIN only.
///
/// - `DioClient` lets every status below 500 through — [_ensureOk] turns a
///   non-2xx status into a [ServerException] with the envelope `message` and
///   the status code (403 is read from it).
class SellerDebtRemoteDataSource {
  final Dio dio;

  SellerDebtRemoteDataSource({required this.dio});

  /// GET (S1) — the VAT switches.
  Future<ShippingCostSetting> getSettings() async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/shipping-cost-settings',
    ));
    return shippingCostSettingFromJson(_object(response));
  }

  /// PUT (S2) — both switches are always sent.
  Future<ShippingCostSetting> updateSettings(
      {required bool carrierVat, required bool boxVat}) async {
    final response = _ensureOk(await dio.put<dynamic>(
      '/api/admin/shipping-cost-settings',
      data: <String, dynamic>{'carrierVat': carrierVat, 'boxVat': boxVat},
    ));
    return shippingCostSettingFromJson(_object(response));
  }

  /// GET (P1) — the seller's history, newest month first.
  Future<List<ShippingPayer>> getPayers(int sellerId) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/seller/$sellerId/shipping-payers',
    ));
    return _payers(response);
  }

  /// PUT (P2) — [payerSellerId] null = 「본인 부담」; the key is always sent.
  Future<List<ShippingPayer>> savePayer(int sellerId,
      {required String startMonth, int? payerSellerId}) async {
    final response = _ensureOk(await dio.put<dynamic>(
      '/api/admin/seller/$sellerId/shipping-payers',
      data: <String, dynamic>{
        'startMonth': startMonth,
        'payerSellerId': payerSellerId,
      },
    ));
    return _payers(response);
  }

  /// DELETE (P3) — the seller's history after the delete.
  Future<List<ShippingPayer>> deletePayer(int sellerId, int payerId) async {
    final response = _ensureOk(await dio.delete<dynamic>(
      '/api/admin/seller/$sellerId/shipping-payers/$payerId',
    ));
    return _payers(response);
  }

  /// GET the seller pairs.
  Future<List<SellerDebtPair>> getPairs() async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/seller-debts',
    ));
    final data = _data(response);
    return data is List
        ? data.whereType<Json>().map(sellerDebtPairFromJson).toList()
        : <SellerDebtPair>[];
  }

  /// GET the cause lines of one pair.
  Future<List<SellerDebtEntry>> getEntries(
      int sellerAId, int sellerBId) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/seller-debts/entries',
      queryParameters: <String, dynamic>{
        'sellerA': sellerAId,
        'sellerB': sellerBId,
      },
    ));
    final data = _data(response);
    return data is List
        ? data.whereType<Json>().map(sellerDebtEntryFromJson).toList()
        : <SellerDebtEntry>[];
  }

  /// POST a settlement — a null [memo] is not sent.
  Future<void> settle({
    required int payerSellerId,
    required int receiverSellerId,
    required String settledOn,
    required num amount,
    String? memo,
  }) async {
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/seller-debts/settlements',
      data: <String, dynamic>{
        'payerSellerId': payerSellerId,
        'receiverSellerId': receiverSellerId,
        'settledOn': settledOn,
        'amount': amount,
        if (memo != null) 'memo': memo,
      },
    ));
  }

  /// POST the cancel of one settlement.
  Future<void> cancelSettlement(int settlementId) async {
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/seller-debts/settlements/$settlementId/cancel',
    ));
  }

  /// PUT the unit price of one borrow line.
  Future<void> fillUnitPrice(int debtId, num unitPrice) async {
    _ensureOk(await dio.put<dynamic>(
      '/api/admin/seller-debts/$debtId/unit-price',
      data: <String, dynamic>{'unitPrice': unitPrice},
    ));
  }

  static List<ShippingPayer> _payers(Response<dynamic> response) {
    final data = _data(response);
    return data is List
        ? data.whereType<Json>().map(shippingPayerFromJson).toList()
        : <ShippingPayer>[];
  }

  static Object? _data(Response<dynamic> response) {
    final body = response.data;
    return body is Map ? body['data'] : null;
  }

  /// The envelope `data` as an object; anything else is a broken answer.
  static Json _object(Response<dynamic> response) {
    final data = _data(response);
    if (data is Json) {
      return data;
    }
    throw ServerException('응답 형식이 올바르지 않습니다.',
        statusCode: response.statusCode);
  }

  /// A non-2xx status → [ServerException] with the envelope `message` (empty
  /// when absent) and the status code.
  static Response<dynamic> _ensureOk(Response<dynamic> response) {
    final code = response.statusCode ?? 0;
    if (code >= 200 && code < 300) {
      return response;
    }
    final body = response.data;
    final message = body is Map && body['message'] is String
        ? body['message'] as String
        : '';
    throw ServerException(message, statusCode: code);
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_oklyn_mobile/core/error/exceptions.dart';
import '../models/shipping_cost_json.dart';
import '../../domain/entities/shipping_cost.dart';

/// `/api/admin/shipping-costs/**` lookups (FEATURE_2611_35 PLAN §3-1 ⑦ ⑧ ·
/// FEATURE_2612_01 ②). Every path is ADMIN only.
///
/// - `DioClient` lets every status below 500 through — [_ensureOk] turns a
///   non-2xx status into a [ServerException] with the envelope `message` and
///   the status code (403 is read from it).
/// - A null filter value is never sent.
class ShippingCostRemoteDataSource {
  final Dio dio;

  ShippingCostRemoteDataSource({required this.dio});

  /// GET `…/by-channel` (⑦) — the period total and one row
  /// per seller with its channels.
  Future<ShippingCostByChannel> getByChannel(
      {required String from, required String to}) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/shipping-costs/by-channel',
      queryParameters: <String, dynamic>{'from': from, 'to': to},
    ));
    return shippingCostByChannelFromJson(_object(response));
  }

  /// GET `…/by-date` (⑧) — one row per day or month,
  /// oldest first ([sellerId] · [accountId] narrow the rows).
  Future<List<ShippingCostDateRow>> getByDate({
    required String from,
    required String to,
    required ShippingCostUnit unit,
    int? sellerId,
    int? accountId,
  }) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/shipping-costs/by-date',
      queryParameters: <String, dynamic>{
        'from': from,
        'to': to,
        'unit': unit.apiValue,
        if (sellerId != null) 'sellerId': sellerId,
        if (accountId != null) 'accountId': accountId,
      },
    ));
    final data = _data(response);
    return data is List
        ? data.whereType<Json>().map(shippingCostDateRowFromJson).toList()
        : <ShippingCostDateRow>[];
  }

  /// GET `…/unknown-amounts` (FEATURE_2612_01 ②) — the 「금액 모름」
  /// parcels of one tapped number.
  Future<List<ShippingCostUnknownRow>> getUnknownAmounts(
      ShippingCostUnknownQuery query) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/shipping-costs/unknown-amounts',
      queryParameters: <String, dynamic>{
        'from': query.from,
        'to': query.to,
        if (query.sellerId != null) 'sellerId': query.sellerId,
        if (query.accountId != null) 'accountId': query.accountId,
      },
    ));
    final data = _data(response);
    return data is List
        ? data.whereType<Json>().map(shippingCostUnknownRowFromJson).toList()
        : <ShippingCostUnknownRow>[];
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

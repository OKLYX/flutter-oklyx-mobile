import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_oklyn_mobile/core/error/exceptions.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/data/models/create_receipt_params.dart';
import '../../domain/entities/stock_daily.dart';
import '../../domain/entities/stock_fill.dart';
import '../models/stock_daily_model.dart';
import '../models/stock_fill_model.dart';

/// `GET /api/admin/stock/daily` and `POST /api/admin/purchase-receipts/assign`
/// (FEATURE_2610_19 D119 · D121), `POST
/// /api/admin/purchase-receipts/assign-without-receipt` and `POST
/// /api/admin/stock/daily/change-seller` (FEATURE_2611_01 D2 · D7) and `POST
/// /api/admin/stock/daily/purchase-price` (FEATURE_2611_16 D2 · D7), `POST
/// /api/admin/stock/daily/row-edit` and `GET /api/admin/purchase-receipts`
/// (FEATURE_2611_17 D5 · D23), `POST /api/admin/stock/daily/move-date`
/// (FEATURE_2611_21 D9), `GET /api/admin/stock/fill/candidates` · `GET
/// /api/admin/stock/fill/lots` · `POST /api/admin/stock/fill` (FEATURE_2611_22
/// D3) — the same calls as the web `StockLotRepositoryImpl` and
/// `PurchaseReceiptRepositoryImpl`. All are ADMIN only.
///
/// `DioClient` lets every status below 500 through — [_ensureOk] turns a
/// non-2xx status into a [ServerException] with the envelope `message`.
class StockDailyRemoteDataSource {
  final Dio dio;

  StockDailyRemoteDataSource({required this.dio});

  Future<StockDailyModel> getDaily(String date) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/stock/daily',
      queryParameters: <String, dynamic>{'date': date},
    ));
    return StockDailyModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<void> assign(
    String movedOn,
    File photo,
    CreateReceiptParams params,
  ) async {
    final form = FormData.fromMap({
      // The file name extension sets the part type (jpg → image/jpeg).
      'photo': await MultipartFile.fromFile(
        photo.path,
        filename: photo.path.split('/').last,
      ),
      // The server reads this part as JSON (@RequestPart).
      'request': MultipartFile.fromString(
        jsonEncode(params.toJson()),
        contentType: DioMediaType('application', 'json'),
      ),
    });
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/purchase-receipts/assign',
      data: form,
      queryParameters: <String, dynamic>{'movedOn': movedOn},
      options: Options(contentType: 'multipart/form-data'),
    ));
  }

  /// [mode] = `RECEIPT_LATER` or `NO_RECEIPT` (FEATURE_2611_01 D4).
  Future<void> assignWithoutReceipt(
    String movedOn,
    String mode,
    int sellerId,
    List<ReceiptLineParams> lines,
  ) async {
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/purchase-receipts/assign-without-receipt',
      data: <String, dynamic>{
        'mode': mode,
        'sellerId': sellerId,
        'lines': lines.map((line) => line.toJson()).toList(),
      },
      queryParameters: <String, dynamic>{'movedOn': movedOn},
    ));
  }

  Future<void> changeSeller(
    int sellerId,
    List<int> movementIds,
    List<int> shareRecordIds,
  ) async {
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/stock/daily/change-seller',
      data: <String, dynamic>{
        'sellerId': sellerId,
        'movementIds': movementIds,
        'shareRecordIds': shareRecordIds,
      },
    ));
  }

  /// 「매입가 넣기」 — [photo] null = amounts only (FEATURE_2611_16 D2) ·
  /// [cardId] = the new receipt's card, null = 「카드로 알 수 없음」 or no new
  /// receipt (D12).
  Future<void> retypePrices(
    String movedOn,
    File? photo,
    int? cardId,
    List<PurchasePriceLine> lines,
  ) async {
    final request = <String, dynamic>{
      if (cardId != null) 'cardId': cardId,
      'lines': [
        for (final line in lines)
          {
            'recordId': line.recordId,
            // Omit the key when blank — the server keeps the amount (D7).
            if (line.totalAmount != null) 'totalAmount': line.totalAmount,
            if (line.unitPrice != null) 'unitPrice': line.unitPrice,
            'reflectToBasePrice': line.reflectToBasePrice,
          },
      ],
    };
    final form = FormData.fromMap({
      if (photo != null)
        // The file name extension sets the part type (jpg → image/jpeg).
        'photo': await MultipartFile.fromFile(
          photo.path,
          filename: photo.path.split('/').last,
        ),
      // The server reads this part as JSON (@RequestPart).
      'request': MultipartFile.fromString(
        jsonEncode(request),
        contentType: DioMediaType('application', 'json'),
      ),
    });
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/stock/daily/purchase-price',
      data: form,
      queryParameters: <String, dynamic>{'movedOn': movedOn},
      options: Options(contentType: 'multipart/form-data'),
    ));
  }

  /// The row sheet's one save (FEATURE_2611_17 D5) — [photo] null = none.
  /// A null field of [edit] is not sent (the value stays).
  Future<void> editRow(String movedOn, File? photo, DailyRowEdit edit) async {
    final request = <String, dynamic>{
      if (edit.movementId != null) 'movementId': edit.movementId,
      if (edit.shareRecordId != null) 'shareRecordId': edit.shareRecordId,
      if (edit.sellerId != null) 'sellerId': edit.sellerId,
      if (edit.totalAmount != null) 'totalAmount': edit.totalAmount,
      if (edit.unitPrice != null) 'unitPrice': edit.unitPrice,
      if (edit.reflectToBasePrice != null)
        'reflectToBasePrice': edit.reflectToBasePrice,
      if (edit.receiptId != null) 'receiptId': edit.receiptId,
      if (edit.cardId != null) 'cardId': edit.cardId,
      if (edit.newMovedOn != null) 'newMovedOn': edit.newMovedOn,
      if (edit.correctedQuantity != null)
        'correctedQuantity': edit.correctedQuantity,
      if (edit.correctionNote != null) 'correctionNote': edit.correctionNote,
      if (edit.keepTotal != null) 'keepTotal': edit.keepTotal,
    };
    final form = FormData.fromMap({
      if (photo != null)
        // The file name extension sets the part type (jpg → image/jpeg).
        'photo': await MultipartFile.fromFile(
          photo.path,
          filename: photo.path.split('/').last,
        ),
      // The server reads this part as JSON (@RequestPart).
      'request': MultipartFile.fromString(
        jsonEncode(request),
        contentType: DioMediaType('application', 'json'),
      ),
    });
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/stock/daily/row-edit',
      data: form,
      queryParameters: <String, dynamic>{'movedOn': movedOn},
      options: Options(contentType: 'multipart/form-data'),
    ));
  }

  /// The 「날짜 바꾸기」 sheet (FEATURE_2611_21 D9): one row to [newMovedOn].
  Future<void> moveDate(int movementId, String newMovedOn) async {
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/stock/daily/move-date',
      data: <String, dynamic>{
        'movementId': movementId,
        'newMovedOn': newMovedOn,
      },
    ));
  }

  /// 「맞는 개수」 of a row without a price field (FEATURE_2612_06 D3) — a
  /// null [DailyCorrection.note] / [DailyCorrection.newMovedOn] is not sent.
  Future<void> correctRow(DailyCorrection correction) async {
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/stock/daily/correct',
      data: <String, dynamic>{
        'movementId': correction.movementId,
        'quantity': correction.quantity,
        if (correction.note != null) 'note': correction.note,
        if (correction.newMovedOn != null)
          'newMovedOn': correction.newMovedOn,
      },
    ));
  }

  /// The 「고친 입고」 choices of an old minus adjustment (FEATURE_2612_06
  /// D12 · R14).
  Future<List<CorrectionLotModel>> attachLots(int movementId) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/stock/daily/attach-lots',
      queryParameters: <String, dynamic>{'movementId': movementId},
    ));
    return ((response.data['data'] as List<dynamic>?) ?? const [])
        .map((e) => CorrectionLotModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Attaches an old minus adjustment to [lotId] (FEATURE_2612_06 D12).
  Future<void> attachRow(int movementId, int lotId) async {
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/stock/daily/attach',
      data: <String, dynamic>{'movementId': movementId, 'lotId': lotId},
    ));
  }

  /// The 「채울까요?」 sheets of the saved lots [lotIds] (FEATURE_2611_22 D3 ① ·
  /// D31) — one comma-separated value, as the web sends it.
  Future<List<FillCandidateModel>> fillCandidates(List<int> lotIds) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/stock/fill/candidates',
      queryParameters: <String, dynamic>{'lotIds': lotIds.join(',')},
    ));
    return ((response.data['data'] as List<dynamic>?) ?? const [])
        .map((e) => FillCandidateModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// The lots [입고로 채우기] offers for one row (FEATURE_2611_22 D15).
  Future<List<FillLotModel>> fillLots(int movementId) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/stock/fill/lots',
      queryParameters: <String, dynamic>{'movementId': movementId},
    ));
    return ((response.data['data'] as List<dynamic>?) ?? const [])
        .map((e) => FillLotModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// [채우기] (FEATURE_2611_22 D3).
  Future<void> fill(List<FillRequestLot> fills) async {
    _ensureOk(await dio.post<dynamic>(
      '/api/admin/stock/fill',
      data: <String, dynamic>{
        'fills': fills
            .map((fill) => <String, dynamic>{
                  'lotId': fill.lotId,
                  'lines': fill.lines
                      .map((line) => <String, dynamic>{
                            'movementId': line.movementId,
                            'quantity': line.quantity,
                          })
                      .toList(),
                })
            .toList(),
      },
    ));
  }

  /// That day's receipts (FEATURE_2611_17 D23) — the receipt list of the day,
  /// with and without a photo.
  Future<List<DayReceiptModel>> getDayReceipts(String date) async {
    final response = _ensureOk(await dio.get<dynamic>(
      '/api/admin/purchase-receipts',
      queryParameters: <String, dynamic>{'from': date, 'to': date},
    ));
    return ((response.data['data'] as List<dynamic>?) ?? const [])
        .map((e) => DayReceiptModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Response<dynamic> _ensureOk(Response<dynamic> response) {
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

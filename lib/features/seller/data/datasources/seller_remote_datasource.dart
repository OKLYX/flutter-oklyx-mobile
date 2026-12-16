import 'package:dio/dio.dart';
import 'package:flutter_oklyn_mobile/core/error/exceptions.dart';
import '../models/seller_model.dart';

abstract class SellerRemoteDataSource {
  Future<List<SellerModel>> getSellers();

  Future<SellerModel> getSellerById(int id);

  Future<SellerModel> createSeller(String sellerName, String businessRegistration);

  Future<SellerModel> updateSeller(int id, String sellerName, String businessRegistration);

  Future<void> deleteSeller(int id);
}

class SellerRemoteDataSourceImpl implements SellerRemoteDataSource {
  final Dio dio;

  SellerRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<SellerModel>> getSellers() async {
    try {
      final response = await dio.get('/api/admin/seller');
      final data = response.data['data'] as List;
      return data.map((json) => SellerModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<SellerModel> getSellerById(int id) async {
    try {
      final response = await dio.get('/api/admin/seller/$id');
      return SellerModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<SellerModel> createSeller(String sellerName, String businessRegistration) async {
    try {
      final response = await dio.post(
        '/api/admin/seller',
        data: {'sellerName': sellerName, 'businessRegistration': businessRegistration},
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw Exception('잘못된 응답 형식입니다');
      }
      final sellerData = data['data'];
      if (sellerData is! Map<String, dynamic>) {
        throw Exception('잘못된 판매자 정보 형식입니다');
      }
      return SellerModel.fromJson(sellerData);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<SellerModel> updateSeller(int id, String sellerName, String businessRegistration) async {
    try {
      final response = await dio.patch(
        '/api/admin/seller/$id',
        data: {'sellerName': sellerName, 'businessRegistration': businessRegistration},
      );
      return SellerModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteSeller(int id) async {
    try {
      final response = await dio.delete<dynamic>('/api/admin/seller/$id');
      final code = response.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        // DioClient lets every status below 500 through.
        final body = response.data;
        final message = body is Map && body['message'] is String
            ? body['message'] as String
            : '판매자를 삭제하지 못했습니다.';
        throw ServerException(message, statusCode: response.statusCode);
      }
    } catch (e) {
      rethrow;
    }
  }
}

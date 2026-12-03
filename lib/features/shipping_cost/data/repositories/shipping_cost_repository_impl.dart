import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/exceptions.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../datasources/shipping_cost_remote_datasource.dart';
import '../../domain/entities/shipping_cost.dart';
import '../../domain/repositories/shipping_cost_repository.dart';

/// [ShippingCostRepository] implementation — the only place exceptions
/// become [Failure]s (FEATURE_2611_35).
///
/// The status code travels in `ServerFailure.statusCode` — the screen tells
/// 403 apart by it.
class ShippingCostRepositoryImpl implements ShippingCostRepository {
  final ShippingCostRemoteDataSource remoteDataSource;

  ShippingCostRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ShippingCostByChannel>> getByChannel(
          {required String from, required String to}) =>
      _guard(() => remoteDataSource.getByChannel(from: from, to: to));

  @override
  Future<Either<Failure, List<ShippingCostDateRow>>> getByDate({
    required String from,
    required String to,
    required ShippingCostUnit unit,
    int? sellerId,
    int? accountId,
  }) =>
      _guard(() => remoteDataSource.getByDate(
          from: from,
          to: to,
          unit: unit,
          sellerId: sellerId,
          accountId: accountId));

  @override
  Future<Either<Failure, List<ShippingCostUnknownRow>>> getUnknownAmounts(
          ShippingCostUnknownQuery query) =>
      _guard(() => remoteDataSource.getUnknownAmounts(query));

  static Future<Either<Failure, T>> _guard<T>(
      Future<T> Function() call) async {
    try {
      return Right(await call());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? ''));
    } on Exception catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}

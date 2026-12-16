import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/domain/entities/carrier_rate.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/domain/repositories/carrier_rate_repository.dart';
import '../datasources/carrier_rate_remote_datasource.dart';
import '../models/create_carrier_rate_params.dart';
import '../models/update_carrier_rate_params.dart';

class CarrierRateRepositoryImpl implements CarrierRateRepository {
  final CarrierRateRemoteDataSource remoteDataSource;

  CarrierRateRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CarrierRate>>> getCarrierRates() async {
    try {
      final models = await remoteDataSource.getCarrierRates();
      return Right(models.cast<CarrierRate>());
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CarrierRate>> getCarrierRate(int id) async {
    try {
      final model = await remoteDataSource.getCarrierRate(id);
      return Right(model);
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CarrierRate>> createCarrierRate(
    int carrierId,
    String type,
    double cost,
    String effectiveDate,
    bool isDefault,
    bool wholeMonth,
  ) async {
    try {
      final params = CreateCarrierRateParams(
        carrierId: carrierId,
        type: type,
        cost: cost,
        effectiveDate: effectiveDate,
        isDefault: isDefault,
        wholeMonth: wholeMonth,
      );
      final model = await remoteDataSource.createCarrierRate(params);
      return Right(model);
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CarrierRate>> updateCarrierRate(
    int id,
    int carrierId,
    String type,
    double cost,
    String effectiveDate,
    bool isDefault,
    bool wholeMonth,
  ) async {
    try {
      final params = UpdateCarrierRateParams(
        id: id,
        carrierId: carrierId,
        type: type,
        cost: cost,
        effectiveDate: effectiveDate,
        isDefault: isDefault,
        wholeMonth: wholeMonth,
      );
      final model = await remoteDataSource.updateCarrierRate(id, params);
      return Right(model);
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCarrierRate(int id) async {
    try {
      await remoteDataSource.deleteCarrierRate(id);
      return const Right(null);
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Failed to delete carrier rate',
          statusCode: e.response?.statusCode,
        ),
      );
    } catch (e) {
      return Left(ServerFailure('Failed to delete carrier rate'));
    }
  }
}

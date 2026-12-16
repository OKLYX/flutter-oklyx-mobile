import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/exceptions.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../datasources/seller_debt_remote_datasource.dart';
import '../../domain/entities/seller_debt.dart';
import '../../domain/repositories/seller_debt_repository.dart';

/// [SellerDebtRepository] implementation — the only place exceptions
/// become [Failure]s (FEATURE_2612_10).
///
/// The status code travels in `ServerFailure.statusCode`.
class SellerDebtRepositoryImpl implements SellerDebtRepository {
  final SellerDebtRemoteDataSource remoteDataSource;

  SellerDebtRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ShippingCostSetting>> getSettings() =>
      _guard(remoteDataSource.getSettings);

  @override
  Future<Either<Failure, ShippingCostSetting>> updateSettings(
          {required bool carrierVat, required bool boxVat}) =>
      _guard(() => remoteDataSource.updateSettings(
          carrierVat: carrierVat, boxVat: boxVat));

  @override
  Future<Either<Failure, List<ShippingPayer>>> getPayers(int sellerId) =>
      _guard(() => remoteDataSource.getPayers(sellerId));

  @override
  Future<Either<Failure, List<ShippingPayer>>> savePayer(int sellerId,
          {required String startMonth, int? payerSellerId}) =>
      _guard(() => remoteDataSource.savePayer(sellerId,
          startMonth: startMonth, payerSellerId: payerSellerId));

  @override
  Future<Either<Failure, List<ShippingPayer>>> deletePayer(
          int sellerId, int payerId) =>
      _guard(() => remoteDataSource.deletePayer(sellerId, payerId));

  @override
  Future<Either<Failure, List<SellerDebtPair>>> getPairs() =>
      _guard(remoteDataSource.getPairs);

  @override
  Future<Either<Failure, List<SellerDebtEntry>>> getEntries(
          int sellerAId, int sellerBId) =>
      _guard(() => remoteDataSource.getEntries(sellerAId, sellerBId));

  @override
  Future<Either<Failure, void>> settle({
    required int payerSellerId,
    required int receiverSellerId,
    required String settledOn,
    required num amount,
    String? memo,
  }) =>
      _guard(() => remoteDataSource.settle(
          payerSellerId: payerSellerId,
          receiverSellerId: receiverSellerId,
          settledOn: settledOn,
          amount: amount,
          memo: memo));

  @override
  Future<Either<Failure, void>> cancelSettlement(int settlementId) =>
      _guard(() => remoteDataSource.cancelSettlement(settlementId));

  @override
  Future<Either<Failure, void>> fillUnitPrice(int debtId, num unitPrice) =>
      _guard(() => remoteDataSource.fillUnitPrice(debtId, unitPrice));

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

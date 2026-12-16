import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../entities/seller_debt.dart';

/// Shipping cost setting · 「배송비 대납」 · seller debt calls
/// (FEATURE_2612_10). A failure carries the HTTP status in
/// `ServerFailure.statusCode` (403 = not admin).
abstract class SellerDebtRepository {
  Future<Either<Failure, ShippingCostSetting>> getSettings();

  Future<Either<Failure, ShippingCostSetting>> updateSettings(
      {required bool carrierVat, required bool boxVat});

  Future<Either<Failure, List<ShippingPayer>>> getPayers(int sellerId);

  Future<Either<Failure, List<ShippingPayer>>> savePayer(int sellerId,
      {required String startMonth, int? payerSellerId});

  Future<Either<Failure, List<ShippingPayer>>> deletePayer(
      int sellerId, int payerId);

  Future<Either<Failure, List<SellerDebtPair>>> getPairs();

  Future<Either<Failure, List<SellerDebtEntry>>> getEntries(
      int sellerAId, int sellerBId);

  Future<Either<Failure, void>> settle({
    required int payerSellerId,
    required int receiverSellerId,
    required String settledOn,
    required num amount,
    String? memo,
  });

  Future<Either<Failure, void>> cancelSettlement(int settlementId);

  Future<Either<Failure, void>> fillUnitPrice(int debtId, num unitPrice);
}

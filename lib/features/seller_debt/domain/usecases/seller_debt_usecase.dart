import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../entities/seller_debt.dart';
import '../repositories/seller_debt_repository.dart';

/// Shipping cost setting · 「배송비 대납」 · seller debt use case
/// (FEATURE_2612_10) — a thin pass-through.
class SellerDebtUseCase {
  final SellerDebtRepository repository;

  SellerDebtUseCase({required this.repository});

  Future<Either<Failure, ShippingCostSetting>> getSettings() =>
      repository.getSettings();

  Future<Either<Failure, ShippingCostSetting>> updateSettings(
          {required bool carrierVat, required bool boxVat}) =>
      repository.updateSettings(carrierVat: carrierVat, boxVat: boxVat);

  Future<Either<Failure, List<ShippingPayer>>> getPayers(int sellerId) =>
      repository.getPayers(sellerId);

  Future<Either<Failure, List<ShippingPayer>>> savePayer(int sellerId,
          {required String startMonth, int? payerSellerId}) =>
      repository.savePayer(sellerId,
          startMonth: startMonth, payerSellerId: payerSellerId);

  Future<Either<Failure, List<ShippingPayer>>> deletePayer(
          int sellerId, int payerId) =>
      repository.deletePayer(sellerId, payerId);

  Future<Either<Failure, List<SellerDebtPair>>> getPairs() =>
      repository.getPairs();

  Future<Either<Failure, List<SellerDebtEntry>>> getEntries(
          int sellerAId, int sellerBId) =>
      repository.getEntries(sellerAId, sellerBId);

  Future<Either<Failure, void>> settle({
    required int payerSellerId,
    required int receiverSellerId,
    required String settledOn,
    required num amount,
    String? memo,
  }) =>
      repository.settle(
          payerSellerId: payerSellerId,
          receiverSellerId: receiverSellerId,
          settledOn: settledOn,
          amount: amount,
          memo: memo);

  Future<Either<Failure, void>> cancelSettlement(int settlementId) =>
      repository.cancelSettlement(settlementId);

  Future<Either<Failure, void>> fillUnitPrice(int debtId, num unitPrice) =>
      repository.fillUnitPrice(debtId, unitPrice);
}

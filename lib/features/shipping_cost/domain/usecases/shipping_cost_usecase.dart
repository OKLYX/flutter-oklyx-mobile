import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../entities/shipping_cost.dart';
import '../repositories/shipping_cost_repository.dart';

/// 「택배비 내역」 use case (FEATURE_2611_35) — a thin pass-through.
class ShippingCostUseCase {
  final ShippingCostRepository repository;

  ShippingCostUseCase({required this.repository});

  Future<Either<Failure, ShippingCostByChannel>> getByChannel(
          {required String from, required String to}) =>
      repository.getByChannel(from: from, to: to);

  Future<Either<Failure, List<ShippingCostDateRow>>> getByDate({
    required String from,
    required String to,
    required ShippingCostUnit unit,
    int? sellerId,
    int? accountId,
  }) =>
      repository.getByDate(
          from: from,
          to: to,
          unit: unit,
          sellerId: sellerId,
          accountId: accountId);

  Future<Either<Failure, List<ShippingCostUnknownRow>>> getUnknownAmounts(
          ShippingCostUnknownQuery query) =>
      repository.getUnknownAmounts(query);
}

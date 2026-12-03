import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../entities/shipping_cost.dart';

/// 「택배비 내역」 lookups (FEATURE_2611_35) — local DB reads only. A failure
/// carries the HTTP status in `ServerFailure.statusCode` (403 = not admin).
abstract class ShippingCostRepository {
  Future<Either<Failure, ShippingCostByChannel>> getByChannel(
      {required String from, required String to});

  Future<Either<Failure, List<ShippingCostDateRow>>> getByDate({
    required String from,
    required String to,
    required ShippingCostUnit unit,
    int? sellerId,
    int? accountId,
  });

  Future<Either<Failure, List<ShippingCostUnknownRow>>> getUnknownAmounts(
      ShippingCostUnknownQuery query);
}

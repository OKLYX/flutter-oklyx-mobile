import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../entities/stock_daily.dart';
import '../repositories/stock_daily_repository.dart';

/// The 「고친 입고」 choices of an old minus adjustment (FEATURE_2612_06 D12 ·
/// D22) — the same seller's lots, latest first.
class GetAttachLotsUseCase {
  final StockDailyRepository repository;

  GetAttachLotsUseCase({required this.repository});

  Future<Either<Failure, List<CorrectionLot>>> call(int movementId) =>
      repository.attachLots(movementId);
}

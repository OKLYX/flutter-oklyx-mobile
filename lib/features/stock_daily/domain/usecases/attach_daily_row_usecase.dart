import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../repositories/stock_daily_repository.dart';

/// Attaches an old minus adjustment to the picked lot as its correction row
/// (FEATURE_2612_06 D12).
class AttachDailyRowUseCase {
  final StockDailyRepository repository;

  AttachDailyRowUseCase({required this.repository});

  Future<Either<Failure, Unit>> call(int movementId, int lotId) =>
      repository.attachRow(movementId, lotId);
}

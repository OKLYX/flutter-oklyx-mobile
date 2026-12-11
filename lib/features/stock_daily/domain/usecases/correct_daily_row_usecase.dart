import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import '../entities/stock_daily.dart';
import '../repositories/stock_daily_repository.dart';

/// The 「맞는 개수」 save of the 「날짜 바꾸기」 sheet (FEATURE_2612_06 D3 ·
/// D17) — a correction row for the difference, with the new day when moved.
class CorrectDailyRowUseCase {
  final StockDailyRepository repository;

  CorrectDailyRowUseCase({required this.repository});

  Future<Either<Failure, Unit>> call(DailyCorrection correction) =>
      repository.correctRow(correction);
}

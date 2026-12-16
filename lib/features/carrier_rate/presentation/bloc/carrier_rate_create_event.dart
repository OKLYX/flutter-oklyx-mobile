abstract class CarrierRateCreateEvent {}

class LoadCarriers extends CarrierRateCreateEvent {}

class CarrierIdChanged extends CarrierRateCreateEvent {
  final int carrierId;
  CarrierIdChanged(this.carrierId);
}

class TypeChanged extends CarrierRateCreateEvent {
  final String type;
  TypeChanged(this.type);
}

class CostChanged extends CarrierRateCreateEvent {
  final String cost;
  CostChanged(this.cost);
}

class EffectiveDateChanged extends CarrierRateCreateEvent {
  final String date;
  EffectiveDateChanged(this.date);
}

class IsDefaultChanged extends CarrierRateCreateEvent {
  final bool isDefault;
  IsDefaultChanged(this.isDefault);
}

class WholeMonthChanged extends CarrierRateCreateEvent {
  final bool wholeMonth;
  // ignore: avoid_positional_boolean_parameters
  WholeMonthChanged(this.wholeMonth);
}

class CreateCarrierRateSubmitted extends CarrierRateCreateEvent {}

class ResetCreateForm extends CarrierRateCreateEvent {}

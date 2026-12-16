// JSON -> seller debt entities — the only file of this feature that knows
// JSON keys (FEATURE_2612_10 PLAN §3-2 ~ §3-4). Missing numbers read as 0.
import '../../domain/entities/seller_debt.dart';

typedef Json = Map<String, dynamic>;

List<Json> _list(Object? v) =>
    v is List ? v.whereType<Json>().toList() : const <Json>[];

int _int(Object? v) => (v as num?)?.toInt() ?? 0;

int? _intOrNull(Object? v) => (v as num?)?.toInt();

ShippingCostSetting shippingCostSettingFromJson(Json json) =>
    ShippingCostSetting(
      carrierVat: json['carrierVat'] == true,
      boxVat: json['boxVat'] == true,
      payerDesignated: json['payerDesignated'] == true,
    );

ShippingPayer shippingPayerFromJson(Json json) => ShippingPayer(
      id: _int(json['id']),
      startMonth: json['startMonth']?.toString() ?? '',
      payerSellerId: _intOrNull(json['payerSellerId']),
      payerSellerName: json['payerSellerName']?.toString(),
    );

SellerDebtPair sellerDebtPairFromJson(Json json) => SellerDebtPair(
      sellerAId: _int(json['sellerAId']),
      sellerAName: json['sellerAName']?.toString() ?? '',
      sellerBId: _int(json['sellerBId']),
      sellerBName: json['sellerBName']?.toString() ?? '',
      debtorId: _intOrNull(json['debtorId']),
      balance: json['balance'] as num? ?? 0,
      unknownCount: _int(json['unknownCount']),
      shippingUnknownCount: _int(json['shippingUnknownCount']),
    );

ShippingDebtBox shippingDebtBoxFromJson(Json json) => ShippingDebtBox(
      parcelId: _int(json['parcelId']),
      packedOn: json['packedOn']?.toString() ?? '',
      orderNumbers: json['orderNumbers'] is List
          ? (json['orderNumbers'] as List).map((e) => e.toString()).toList()
          : const <String>[],
      carrierName: json['carrierName']?.toString(),
      invoiceNumber: json['invoiceNumber']?.toString() ?? '',
      deliveryCharge: json['deliveryCharge'] as num?,
      boxCharge: json['boxCharge'] as num? ?? 0,
      sellerCount: _int(json['sellerCount']),
    );

SellerDebtEntry sellerDebtEntryFromJson(Json json) => SellerDebtEntry(
      kind: json['kind']?.toString() ?? '',
      id: _intOrNull(json['id']),
      date: json['date']?.toString() ?? '',
      fromSellerId: _int(json['fromSellerId']),
      fromSellerName: json['fromSellerName']?.toString() ?? '',
      toSellerId: _int(json['toSellerId']),
      toSellerName: json['toSellerName']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString(),
      productName: json['productName']?.toString(),
      quantity: _intOrNull(json['quantity']),
      unitPrice: json['unitPrice'] as num?,
      amount: json['amount'] as num?,
      canFillPrice: json['canFillPrice'] == true,
      canEditPrice: json['canEditPrice'] == true,
      memo: json['memo']?.toString(),
      cancelled: json['cancelled'] == true,
      month: json['month']?.toString(),
      soloBoxCount: _intOrNull(json['soloBoxCount']),
      combinedBoxCount: _intOrNull(json['combinedBoxCount']),
      shippingUnknownCount: _intOrNull(json['shippingUnknownCount']),
      boxes: _list(json['boxes']).map(shippingDebtBoxFromJson).toList(),
    );

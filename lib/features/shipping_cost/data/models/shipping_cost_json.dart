// JSON -> 「택배비 내역」 entities — the only file of this feature that knows
// JSON keys (FEATURE_2611_35 PLAN §3-4). Missing numbers read as 0.
import '../../domain/entities/shipping_cost.dart';

typedef Json = Map<String, dynamic>;

Json _obj(Object? v) => v is Json ? v : const <String, dynamic>{};

List<Json> _list(Object? v) =>
    v is List ? v.whereType<Json>().toList() : const <Json>[];

ShippingCostCounts shippingCostCountsFromJson(Map<String, dynamic> json) =>
    ShippingCostCounts(
      packedCount: (json['packedCount'] as num?)?.toInt() ?? 0,
      amount: json['amount'] as num? ?? 0,
      unknownAmountCount: (json['unknownAmountCount'] as num?)?.toInt() ?? 0,
      unpackedCount: (json['unpackedCount'] as num?)?.toInt() ?? 0,
    );

ShippingCostChannelRow _channelFromJson(Json json) => ShippingCostChannelRow(
      accountId: (json['accountId'] as num?)?.toInt() ?? 0,
      platform: json['platform']?.toString() ?? '',
      accountAlias: json['accountAlias']?.toString(),
      counts: shippingCostCountsFromJson(_obj(json['counts'])),
    );

ShippingCostSellerRow _sellerFromJson(Json json) => ShippingCostSellerRow(
      sellerId: (json['sellerId'] as num?)?.toInt() ?? 0,
      sellerName: json['sellerName']?.toString() ?? '',
      counts: shippingCostCountsFromJson(_obj(json['counts'])),
      channels: _list(json['channels']).map(_channelFromJson).toList(),
    );

ShippingCostByChannel shippingCostByChannelFromJson(
        Map<String, dynamic> json) =>
    ShippingCostByChannel(
      total: shippingCostCountsFromJson(_obj(json['total'])),
      sellers: _list(json['sellers']).map(_sellerFromJson).toList(),
    );

ShippingCostDateRow shippingCostDateRowFromJson(Map<String, dynamic> json) =>
    ShippingCostDateRow(
      period: json['period']?.toString() ?? '',
      counts: shippingCostCountsFromJson(_obj(json['counts'])),
    );

ShippingCostUnknownRow shippingCostUnknownRowFromJson(
        Map<String, dynamic> json) =>
    ShippingCostUnknownRow(
      parcelId: (json['parcelId'] as num?)?.toInt() ?? 0,
      packedDate: json['packedDate']?.toString() ?? '',
      sellerName: json['sellerName']?.toString() ?? '',
      platform: json['platform']?.toString() ?? '',
      accountAlias: json['accountAlias']?.toString(),
      externalOrderId: json['externalOrderId']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? '',
      carrierCode: json['carrierCode']?.toString(),
      carrierName: json['carrierName']?.toString(),
      reason: json['reason']?.toString() ?? '',
      reasonText: json['reasonText']?.toString() ?? '',
      carrierPickable: json['carrierPickable'] == true,
    );

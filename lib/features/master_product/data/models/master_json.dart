// JSON <-> domain conversion for master_product — the only file in this
// feature that knows JSON keys. Keys = web entity field names (@09208a0).
// When serializing requests, a web `undefined` (omitted key) is a Dart `null`
// and the key is left out. Fields the web sends as explicit `null` are marked.
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/detail_content.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/listing_registration.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/master_product.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/master_support.dart';

typedef Json = Map<String, dynamic>;

// ── Read helpers ──────────────────────────────────────────────────────────
int _int(Object? v) => (v as num).toInt();
int? _intN(Object? v) => v == null ? null : (v as num).toInt();
num _num(Object? v) => v as num;
num? _numN(Object? v) => v as num?;
String _str(Object? v) => v?.toString() ?? '';
String? _strN(Object? v) => v?.toString();
bool _bool(Object? v) => v == true;
bool? _boolN(Object? v) => v as bool?;

Map<String, String> _strMap(Object? v) => v is Map
    ? v.map((k, val) => MapEntry(k.toString(), val?.toString() ?? ''))
    : <String, String>{};

Map<String, String>? _strMapN(Object? v) => v == null ? null : _strMap(v);

List<String> _strList(Object? v) =>
    v is List ? v.map((e) => e.toString()).toList() : <String>[];

List<T> _list<T>(Object? v, T Function(Json) parse) =>
    v is List ? v.map((e) => parse(e as Json)).toList() : <T>[];

// ── master_product.dart ──────────────────────────────────────────────────
MasterComponent masterComponentFromJson(Json j) => MasterComponent(
      productId: _int(j['productId']),
      productName: _str(j['productName']),
      netContent: _strN(j['netContent']),
      netContentUnit: _strN(j['netContentUnit']),
      unitStock: _intN(j['unitStock']),
      shortUnits: _intN(j['shortUnits']) ?? 0,
      actualStock: j['actualStock'] == true,
      perSeller: j['perSeller'] == true,
      sellerStocks: _list(j['sellerStocks'], sellerStockLineFromJson),
    );

MasterOptionItem masterOptionItemFromJson(Json j) => MasterOptionItem(
      productId: _int(j['productId']),
      productName: _str(j['productName']),
      quantity: _int(j['quantity']),
    );

MasterOption masterOptionFromJson(Json j) => MasterOption(
      id: _int(j['id']),
      name: _str(j['name']),
      items: _list(j['items'], masterOptionItemFromJson),
      deliveryId: _intN(j['deliveryId']),
      packageId: _intN(j['packageId']),
      categoryAttributes: _strMapN(j['categoryAttributes']),
      categoryNotices: _strMapN(j['categoryNotices']),
      marketRegistered: _boolN(j['marketRegistered']),
      stockQuantity: _intN(j['stockQuantity']),
      clampedChannels: _intN(j['clampedChannels']),
      stockPushResults: _list(
        j['stockPushResults'],
        (r) => MasterStockPushResult(
          productListingId: _int(r['productListingId']),
          platform: _str(r['platform']),
          sellerName: _strN(r['sellerName']),
          optionName: _str(r['optionName']),
          result: _str(r['result']),
          message: _strN(r['message']),
        ),
      ),
    );

MasterProduct masterProductFromJson(Json j) => MasterProduct(
      id: _int(j['id']),
      name: _str(j['name']),
      sourceImageUrl: _strN(j['sourceImageUrl']),
      fieldValues: _strMap(j['fieldValues']),
      defaultDeliveryId: _intN(j['defaultDeliveryId']),
      defaultPackageId: _intN(j['defaultPackageId']),
      components: _list(j['components'], masterComponentFromJson),
      options: _list(j['options'], masterOptionFromJson),
      tags: _strList(j['tags']),
      registrationName: _strN(j['registrationName']),
      optionCheckSuffixEnabled: _boolN(j['optionCheckSuffixEnabled']),
      optionCheckSuffix: _strN(j['optionCheckSuffix']),
      shippingOverride: _strMapN(j['shippingOverride']),
      priceRecalcFailedCount: _intN(j['priceRecalcFailedCount']) ?? 0,
      stockMode: masterStockModeFromWire(j['stockMode']),
      shortageUnits: _intN(j['shortageUnits']) ?? 0,
      stockState: masterStockStateFromWire(j['stockState']),
      soldOutChannels: _list(j['soldOutChannels'], soldOutChannelLineFromJson),
      cancelRequestedAccountIds:
          (j['cancelRequestedAccountIds'] as List?)?.map(_int).toList() ??
              const <int>[],
    );

// ── FEATURE_2612_03 stock mode · sold-out ────────────────────────────────
MasterStockMode masterStockModeFromWire(Object? v) =>
    MasterStockMode.values.firstWhere(
      (m) => m.wire == v,
      orElse: () => MasterStockMode.alwaysStocked,
    );

MasterStockFailure masterStockFailureFromJson(Json j) => MasterStockFailure(
      sellerName: _strN(j['sellerName']),
      platform: _strN(j['platform']),
      optionName: _str(j['optionName']),
      message: _strN(j['message']),
    );

MasterStockResult masterStockResultFromJson(Json j) => MasterStockResult(
      masterId: _int(j['masterId']),
      masterName: _str(j['masterName']),
      notice: _strN(j['notice']),
      pushedCount: _int(j['pushedCount']),
      savedOnlyCount: _int(j['savedOnlyCount']),
      failedCount: _int(j['failedCount']),
      failures: _list(j['failures'], masterStockFailureFromJson),
    );

List<MasterStockResult> masterStockBatchFromJson(Json j) =>
    _list(j['results'], masterStockResultFromJson);

// ── FEATURE_2612_13 actual stock · sale pause ────────────────────────────
MasterStockState? masterStockStateFromWire(Object? v) {
  for (final s in MasterStockState.values) {
    if (s.wire == v) {
      return s;
    }
  }
  return null;
}

SalePause? salePauseFromWire(Object? v) {
  for (final p in SalePause.values) {
    if (p.wire == v) {
      return p;
    }
  }
  return null;
}

PausedOptionView pausedOptionViewFromJson(Json j) => PausedOptionView(
      listingOptionId: _int(j['listingOptionId']),
      masterId: _int(j['masterId']),
      masterName: _str(j['masterName']),
      listingId: _int(j['listingId']),
      sellerName: _str(j['sellerName']),
      platform: _str(j['platform']),
      optionName: _str(j['optionName']),
      salePause: salePauseFromWire(j['salePause']) ?? SalePause.channel,
    );

SoldOutPreview soldOutPreviewFromJson(Json j) => SoldOutPreview(
      stockWarnings: _list(j['stockWarnings'], stockWarningLineFromJson),
      relatedMasters: _list(j['relatedMasters'], relatedMasterLineFromJson),
    );

StockWarningLine stockWarningLineFromJson(Json j) => StockWarningLine(
      productId: _int(j['productId']),
      productName: _str(j['productName']),
      sellerName: _strN(j['sellerName']),
      unitStock: _int(j['unitStock']),
    );

RelatedMasterLine relatedMasterLineFromJson(Json j) => RelatedMasterLine(
      masterId: _int(j['masterId']),
      masterName: _str(j['masterName']),
      stockMode: masterStockModeFromWire(j['stockMode']),
      sharedProductNames: _strList(j['sharedProductNames']),
      stockState: masterStockStateFromWire(j['stockState']),
    );

ReleasePreview releasePreviewFromJson(Json j) => ReleasePreview(
      channelPauses: _list(j['channelPauses'], channelPauseLineFromJson),
    );

ChannelPauseLine channelPauseLineFromJson(Json j) => ChannelPauseLine(
      masterId: _int(j['masterId']),
      masterName: _str(j['masterName']),
      listingId: _int(j['listingId']),
      sellerName: _str(j['sellerName']),
      platform: _str(j['platform']),
    );

SoldOutChannelLine soldOutChannelLineFromJson(Json j) => SoldOutChannelLine(
      listingId: _int(j['listingId']),
      platform: _str(j['platform']),
      sellerName: _str(j['sellerName']),
      optionCount: _int(j['optionCount']),
      soldOutOptionCount: _int(j['soldOutOptionCount']),
    );

ActualStockOnPreview actualStockOnPreviewFromJson(Json j) =>
    ActualStockOnPreview(
      stockLinked: _bool(j['stockLinked']),
      products: _list(j['products'], actualStockProductLineFromJson),
      masters: _list(j['masters'], actualStockMasterLineFromJson),
      sellers: _list(j['sellers'], sellerBalanceLineFromJson),
    );

ActualStockProductLine actualStockProductLineFromJson(Json j) =>
    ActualStockProductLine(
      productId: _int(j['productId']),
      productName: _str(j['productName']),
      actualStock: _bool(j['actualStock']),
      perSeller: _bool(j['perSeller']),
    );

ActualStockMasterLine actualStockMasterLineFromJson(Json j) =>
    ActualStockMasterLine(
      masterId: _int(j['masterId']),
      masterName: _str(j['masterName']),
      stockMode: masterStockModeFromWire(j['stockMode']),
      stockState: masterStockStateFromWire(j['stockState']),
      becomesAlwaysStocked: _bool(j['becomesAlwaysStocked']),
    );

SellerBalanceLine sellerBalanceLineFromJson(Json j) => SellerBalanceLine(
      sellerId: _int(j['sellerId']),
      sellerName: _str(j['sellerName']),
      productId: _int(j['productId']),
      onHand: _int(j['onHand']),
    );

ActualStockOffPreview actualStockOffPreviewFromJson(Json j) =>
    ActualStockOffPreview(
      masters: _list(j['masters'], actualStockMasterLineFromJson),
    );

ProductActualStock productActualStockFromJson(Json j) => ProductActualStock(
      productId: _int(j['productId']),
      productName: _str(j['productName']),
      actualStock: _bool(j['actualStock']),
      perSeller: _bool(j['perSeller']),
      actualStockSince: _strN(j['actualStockSince']),
      unitStock: _intN(j['unitStock']),
      sellerStocks: _list(j['sellerStocks'], sellerStockLineFromJson),
      masters: _list(j['masters'], actualStockMasterLineFromJson),
    );

SellerStockLine sellerStockLineFromJson(Json j) => SellerStockLine(
      sellerId: _int(j['sellerId']),
      sellerName: _str(j['sellerName']),
      unitStock: _int(j['unitStock']),
    );

Json actualStockCountToJson(ActualStockCount c) => {
      'productId': c.productId,
      'sellerId': c.sellerId,
      'quantity': c.quantity,
    };

MasterStockStateCounts masterStockStateCountsFromJson(Json j) =>
    MasterStockStateCounts(
      all: _int(j['all']),
      inStock: _int(j['inStock']),
      partial: _int(j['partial']),
      soldOut: _int(j['soldOut']),
      stopped: _int(j['stopped']),
    );

MasterProductPage masterProductPageFromJson(Json j) => MasterProductPage(
      content: _list(j['content'], masterProductFromJson),
      totalElements: _int(j['totalElements']),
      totalPages: _int(j['totalPages']),
      number: _int(j['number']),
      size: _int(j['size']),
    );

MasterByComponents masterByComponentsFromJson(Json j) => MasterByComponents(
      id: _int(j['id']),
      name: _str(j['name']),
      optionCount: _int(j['optionCount']),
    );

MasterByAnyComponent masterByAnyComponentFromJson(Json j) =>
    MasterByAnyComponent(
      id: _int(j['id']),
      name: _str(j['name']),
      components: _list(
        j['components'],
        (c) => MasterComponentRef(
          productId: _int(c['productId']),
          productName: _str(c['productName']),
        ),
      ),
    );

/// Like the web repository `getCategory`: `null` when `categoryId` is absent.
MasterCategory? masterCategoryFromJson(Object? v) {
  if (v is! Map || v['categoryId'] == null) {
    return null;
  }
  return MasterCategory(
    categoryId: _int(v['categoryId']),
    categoryName: _str(v['categoryName']),
  );
}

CategoryAttribute categoryAttributeFromJson(Json j) => CategoryAttribute(
      name: _str(j['name']),
      required: _bool(j['required']),
      inputType: _str(j['inputType']),
      options: _strList(j['options']),
      basicUnit: _strN(j['basicUnit']),
      groupNumber: _strN(j['groupNumber']),
    );

CategoryNotice categoryNoticeFromJson(Json j) => CategoryNotice(
      key: _str(j['key']),
      label: _str(j['label']),
      required: _bool(j['required']),
      groupName: _strN(j['groupName']),
    );

CategoryMeta categoryMetaFromJson(Json j) {
  final values = (j['values'] as Json?) ?? const <String, dynamic>{};
  return CategoryMeta(
    attributes: _list(j['attributes'], categoryAttributeFromJson),
    notices: _list(j['notices'], categoryNoticeFromJson),
    values: CategoryMetaValues(
      attributes: _strMap(values['attributes']),
      notices: _strMap(values['notices']),
      noticeGroup: _strN(values['noticeGroup']),
    ),
  );
}

CategoryMetaSchema categoryMetaSchemaFromJson(Json j) => CategoryMetaSchema(
      attributes: _list(j['attributes'], categoryAttributeFromJson),
      notices: _list(j['notices'], categoryNoticeFromJson),
    );

MatrixCell matrixCellFromJson(Json j) => MatrixCell(
      productListingId: _int(j['productListingId']),
      name: _str(j['name']),
      registrationName: _str(j['registrationName']),
      registrationNameAuto: _boolN(j['registrationNameAuto']) ?? true,
      platformProductId: _strN(j['platformProductId']),
      sellingPrice: _numN(j['sellingPrice']),
      auctionSellingPrice: _numN(j['auctionSellingPrice']),
      status: _strN(j['status']),
      categoryCode: _strN(j['categoryCode']),
      categoryName: _strN(j['categoryName']),
      usesOwnCategory: _boolN(j['usesOwnCategory']),
      needsMarketSync: _boolN(j['needsMarketSync']),
      marketBundleType: _strN(j['marketBundleType']),
      usesMarketAttributes: _boolN(j['usesMarketAttributes']),
      usesMarketTags: _boolN(j['usesMarketTags']),
      usesMarketShipping: _boolN(j['usesMarketShipping']),
    );

MatrixRow matrixRowFromJson(Json j) => MatrixRow(
      sellerId: _int(j['sellerId']),
      sellerName: _str(j['sellerName']),
      platform: _str(j['platform']),
      accountId: _int(j['accountId']),
      accountLabel: _str(j['accountLabel']),
      registered: _bool(j['registered']),
      cell: j['cell'] == null ? null : matrixCellFromJson(j['cell'] as Json),
      cells: j['cells'] == null ? null : _list(j['cells'], matrixCellFromJson),
    );

ListingMatrix listingMatrixFromJson(Json j) => ListingMatrix(
      masterId: _int(j['masterId']),
      masterName: _str(j['masterName']),
      rows: _list(j['rows'], matrixRowFromJson),
      masterCategoryName: _strN(j['masterCategoryName']),
    );

ShippingForceApplyResult shippingForceApplyFromJson(Json j) =>
    ShippingForceApplyResult(
      affectedChannels: _int(j['affectedChannels']),
      priceRecalcFailedCount: _intN(j['priceRecalcFailedCount']) ?? 0,
    );

/// S21 response (FEATURE_2610_13 / D120) — 11st listings whose re-price
/// failed after the channel default save; 0 when absent.
int recalcFailedCountFromJson(Json j) =>
    _intN(j['priceRecalcFailedCount']) ?? 0;

Json masterOptionRequestItemToJson(MasterOptionRequestItem i) =>
    {'productId': i.productId, 'quantity': i.quantity};

Json masterOptionRequestToJson(MasterOptionRequest r) => {
      'name': r.name,
      'items': r.items.map(masterOptionRequestItemToJson).toList(),
      if (r.deliveryId != null) 'deliveryId': r.deliveryId,
      if (r.packageId != null) 'packageId': r.packageId,
      if (r.categoryAttributes != null)
        'categoryAttributes': r.categoryAttributes,
      if (r.categoryNotices != null) 'categoryNotices': r.categoryNotices,
      if (r.stockQuantity != null) 'stockQuantity': r.stockQuantity,
    };

Json masterProductRequestToJson(MasterProductRequest r) => {
      'name': r.name,
      'componentProductIds': r.componentProductIds,
      if (r.fieldValues != null) 'fieldValues': r.fieldValues,
      if (r.defaultDeliveryId != null) 'defaultDeliveryId': r.defaultDeliveryId,
      if (r.defaultPackageId != null) 'defaultPackageId': r.defaultPackageId,
      if (r.options != null)
        'options': r.options!.map(masterOptionRequestToJson).toList(),
    };

Json masterProductUpdateRequestToJson(MasterProductUpdateRequest r) => {
      if (r.name != null) 'name': r.name,
      if (r.fieldValues != null) 'fieldValues': r.fieldValues,
      if (r.componentProductIds != null)
        'componentProductIds': r.componentProductIds,
      if (r.defaultDeliveryId != null) 'defaultDeliveryId': r.defaultDeliveryId,
      if (r.defaultPackageId != null) 'defaultPackageId': r.defaultPackageId,
    };

Json masterCompositionRequestToJson(MasterCompositionRequest r) => {
      'componentProductIds': r.componentProductIds,
      'options': r.options
          .map(
            (o) => {
              if (o.optionId != null) 'optionId': o.optionId,
              'name': o.name,
              'items': o.items.map(masterOptionRequestItemToJson).toList(),
            },
          )
          .toList(),
    };

Json categoryAttributesRequestToJson(CategoryAttributesRequest r) => {
      'attributes': r.attributes,
      'notices': r.notices,
      // The web sends the notice group key even when it is null.
      'noticeGroup': r.noticeGroup,
    };

// ── listing_registration.dart ────────────────────────────────────────────
OptionPrice optionPriceFromJson(Json j) => OptionPrice(
      optionId: _int(j['optionId']),
      optionName: _strN(j['optionName']),
      sellingPrice: _num(j['sellingPrice']),
      active: _boolN(j['active']),
      onMarket: _boolN(j['onMarket']),
      stockQuantity: _intN(j['stockQuantity']),
      maxStock: _int(j['maxStock']),
      priceSource: _strN(j['priceSource']),
      optionNameSource: _strN(j['optionNameSource']),
      channelOnly: _boolN(j['channelOnly']),
      auctionSellingPrice: _numN(j['auctionSellingPrice']),
      auctionPriceSource: _strN(j['auctionPriceSource']),
    );

GeneratedProduct generatedProductFromJson(Json j) => GeneratedProduct(
      productListingId: _int(j['productListingId']),
      thumbnailUrl: _strN(j['thumbnailUrl']),
      detailHtml: _strN(j['detailHtml']),
      source: _str(j['source']),
      thumbnailSource: _str(j['thumbnailSource']),
      fieldValues: _strMap(j['fieldValues']),
      tags: _strList(j['tags']),
      masterTags: _strList(j['masterTags']),
      sentTags: j['sentTags'] == null ? null : _strList(j['sentTags']),
      cutTags: _strList(j['cutTags']),
      tagLimit: _intN(j['tagLimit']) ?? 0,
      tagsLockedOnMarket: _bool(j['tagsLockedOnMarket']),
      optionPrices: _list(j['optionPrices'], optionPriceFromJson),
      shippingOverride: _strMapN(j['shippingOverride']),
      shippingReady: _boolN(j['shippingReady']),
      detailTemplateId: _intN(j['detailTemplateId']),
      priceRecalcFailedCount: _intN(j['priceRecalcFailedCount']) ?? 0,
    );

MarketSyncResult marketSyncResultFromJson(Json j) => MarketSyncResult(
      name: _str(j['name']),
      registrationName: _strN(j['registrationName']),
      imageNotice: _strN(j['imageNotice']),
    );

ChannelAddResult channelAddResultFromJson(Json j) => ChannelAddResult(
      productListingId: _int(j['productListingId']),
      status: _str(j['status']),
      generated: generatedProductFromJson(j['generated'] as Json),
      categoryWarning: _strN(j['categoryWarning']),
    );

BatchChannelAddResult batchChannelAddResultFromJson(Json j) =>
    BatchChannelAddResult(
      requested: _int(j['requested']),
      succeeded: _int(j['succeeded']),
      failed: _int(j['failed']),
      results: _list(
        j['results'],
        (r) => BatchChannelAddItem(
          sellerId: _int(r['sellerId']),
          platform: _str(r['platform']),
          success: _bool(r['success']),
          productListingId: _intN(r['productListingId']),
          errorMessage: _strN(r['errorMessage']),
        ),
      ),
    );

ListingRegisterResult listingRegisterResultFromJson(Json j) =>
    ListingRegisterResult(
      productListingId: _int(j['productListingId']),
      status: _str(j['status']),
      platformProductId: _strN(j['platformProductId']),
      grandTotalNotice: _strN(j['grandTotalNotice']),
    );

// FEATURE_2611_25 / §3-1 — a missing array = empty list.
ListingUpdatePreview listingUpdatePreviewFromJson(Json j) =>
    ListingUpdatePreview(
      productListingId: _int(j['productListingId']),
      items: _list(j['items'], _listingUpdatePreviewLineFromJson),
      approvalPending: _bool(j['approvalPending']),
      mixedBundle: _bool(j['mixedBundle']),
      optionLines: _list(j['optionLines'], _listingUpdateOptionLineFromJson),
    );

ListingUpdatePreviewLine _listingUpdatePreviewLineFromJson(Json j) =>
    ListingUpdatePreviewLine(
      key: _str(j['key']),
      label: _str(j['label']),
      selectable: _bool(j['selectable']),
      unavailableReason: _strN(j['unavailableReason']),
      coupangValue: _strN(j['coupangValue']),
      oclyxValue: _strN(j['oclyxValue']),
      options: _list(j['options'], _listingUpdatePreviewOptionFromJson),
    );

ListingUpdatePreviewOption _listingUpdatePreviewOptionFromJson(Json j) =>
    ListingUpdatePreviewOption(
      productListingOptionId: _int(j['productListingOptionId']),
      optionName: _str(j['optionName']),
      coupangValue: _str(j['coupangValue']),
      oclyxValue: _str(j['oclyxValue']),
    );

ListingUpdateOptionLine _listingUpdateOptionLineFromJson(Json j) =>
    ListingUpdateOptionLine(
      productListingOptionId: _int(j['productListingOptionId']),
      optionName: _str(j['optionName']),
      checked: _bool(j['checked']),
    );

// FEATURE_2611_25 / §3-2 — both keys always sent.
Json listingUpdateSelectionToJson(ListingUpdateSelection s) =>
    {'overwrite': s.overwrite, 'addOptions': s.addOptions};

ListingStatusOption listingStatusOptionFromJson(Json j) => ListingStatusOption(
      optionId: _int(j['optionId']),
      approvalStatus: _str(j['approvalStatus']),
      platformOptionId: _strN(j['platformOptionId']),
    );

ListingStatusResult listingStatusResultFromJson(Json j) => ListingStatusResult(
      productListingId: _int(j['productListingId']),
      status: _str(j['status']),
      options: _list(j['options'], listingStatusOptionFromJson),
      reviewNote: _strN(j['reviewNote']),
      reviewNoteState: _strN(j['reviewNoteState']),
    );

MasterApprovalRefreshLine masterApprovalRefreshLineFromJson(Json j) =>
    MasterApprovalRefreshLine(
      productListingId: _int(j['productListingId']),
      platform: _str(j['platform']),
      outcome: _str(j['outcome']),
      status: _strN(j['status']),
      reviewNote: _strN(j['reviewNote']),
      reviewNoteState: _strN(j['reviewNoteState']),
      message: _strN(j['message']),
    );

MasterApprovalRefreshResult masterApprovalRefreshResultFromJson(Json j) =>
    MasterApprovalRefreshResult(
      requested: _int(j['requested']),
      refreshed: _int(j['refreshed']),
      skipped: _int(j['skipped']),
      failed: _int(j['failed']),
      results: _list(j['results'], masterApprovalRefreshLineFromJson),
    );

PropagateResult propagateResultFromJson(Json j) => PropagateResult(
      propagated: _int(j['propagated']),
      skipped: _int(j['skipped']),
      failed: _int(j['failed']),
    );

ChannelSyncPreview channelSyncPreviewFromJson(Json j) {
  final t = j['totals'] as Json;
  return ChannelSyncPreview(
    inSync: _bool(j['inSync']),
    totals: ChannelSyncTotals(
      affectedChannels: _int(t['affectedChannels']),
      missingOptions: _int(t['missingOptions']),
      channelOnlyOptions: _int(t['channelOnlyOptions']),
      quantityMismatch: _int(t['quantityMismatch']),
    ),
    channels: _list(
      j['channels'],
      (c) => ChannelSyncChannel(
        listingId: _int(c['listingId']),
        sellerName: _str(c['sellerName']),
        platform: _str(c['platform']),
        onMarket: _bool(c['onMarket']),
        missingOptions: _strList(c['missingOptions']),
        channelOnlyOptions: _strList(c['channelOnlyOptions']),
        marketChannelOnlyOptions: _strList(c['marketChannelOnlyOptions']),
        quantityMismatchOptions: _strList(c['quantityMismatchOptions']),
      ),
    ),
  );
}

ListingOptionSummary listingOptionSummaryFromJson(Json j) =>
    ListingOptionSummary(
      optionId: _int(j['optionId']),
      optionName: _str(j['optionName']),
      sellingPrice: _num(j['sellingPrice']),
      active: _bool(j['active']),
      approvalStatus: _str(j['approvalStatus']),
      stockQuantity: _intN(j['stockQuantity']),
      maxStock: _int(j['maxStock']),
      priceSource: _strN(j['priceSource']),
      optionNameSource: _strN(j['optionNameSource']),
      channelOnly: _boolN(j['channelOnly']),
      platformOptionId: _strN(j['platformOptionId']),
      masterOptionId: _intN(j['masterOptionId']),
      auctionSellingPrice: _numN(j['auctionSellingPrice']),
      auctionPriceSource: _strN(j['auctionPriceSource']),
      salePause: j['salePause'] as String?,
    );

ListingOptions listingOptionsFromJson(Json j) => ListingOptions(
      productListingId: _int(j['productListingId']),
      status: _str(j['status']),
      options: _list(j['options'], listingOptionSummaryFromJson),
      needsResync: _boolN(j['needsResync']),
      registrationName: _strN(j['registrationName']),
    );

MasterChannelOptions masterChannelOptionsFromJson(Json j) =>
    MasterChannelOptions(
      masterId: _int(j['masterId']),
      cells: _list(
        j['cells'],
        (c) => ChannelOptionCell(
          productListingId: _int(c['productListingId']),
          platformProductId: _strN(c['platformProductId']),
          status: _str(c['status']),
          options: _list(c['options'], listingOptionSummaryFromJson),
        ),
      ),
    );

ChannelStockUpdateResult channelStockUpdateResultFromJson(Json j) =>
    ChannelStockUpdateResult(
      listing: listingOptionsFromJson(j['listing'] as Json),
      pushed: _int(j['pushed']),
      skipped: _strList(j['skipped']),
      failed: _list(
        j['failed'],
        (f) => ChannelStockFailure(
          optionName: _str(f['optionName']),
          message: _str(f['message']),
        ),
      ),
    );

ChannelPriceUpdateResult channelPriceUpdateResultFromJson(Json j) =>
    ChannelPriceUpdateResult(
      listing: listingOptionsFromJson(j['listing'] as Json),
      pushed: _int(j['pushed']),
      skipped: _strList(j['skipped']),
      failed: _list(
        j['failed'],
        (f) => ChannelPriceFailure(
          optionName: _str(f['optionName']),
          message: _str(f['message']),
        ),
      ),
    );

ImportPreview importPreviewFromJson(Json j) => ImportPreview(
      productName: _str(j['productName']),
      status: _str(j['status']),
      categoryCode: _str(j['categoryCode']),
      categoryMatched: _bool(j['categoryMatched']),
      categoryWarning: _strN(j['categoryWarning']),
      channelTags: _strList(j['channelTags']),
      reusesExistingListing: _bool(j['reusesExistingListing']),
      components: _list(
        j['components'],
        (c) => ImportPreviewComponent(
          productId: _int(c['productId']),
          brand: _strN(c['brand']),
          productName: _str(c['productName']),
        ),
      ),
      options: _list(
        j['options'],
        (o) => ImportPreviewOption(
          itemName: _str(o['itemName']),
          vendorItemId: _strN(o['vendorItemId']),
          sellerProductItemId: _strN(o['sellerProductItemId']),
          salePrice: _num(o['salePrice']),
          stockQuantity: _intN(o['stockQuantity']),
        ),
      ),
    );

Json importOptionSpecToJson(ImportOptionSpec s) => {
      // The web sends the key even when null (option not approved yet).
      'vendorItemId': s.vendorItemId,
      'itemName': s.itemName,
      'masterOptionName': s.masterOptionName,
      'components': s.components
          .map((c) => {'productId': c.productId, 'quantity': c.quantity})
          .toList(),
    };

DetachedListing detachedListingFromJson(Json j) => DetachedListing(
      productListingId: _int(j['productListingId']),
      platformProductId: _str(j['platformProductId']),
      name: _str(j['name']),
      status: _str(j['status']),
    );

MarketOption marketOptionFromJson(Json j) => MarketOption(
      itemName: _strN(j['itemName']),
      vendorItemId: _strN(j['vendorItemId']),
      sellerProductItemId: _strN(j['sellerProductItemId']),
      salePrice: _numN(j['salePrice']),
      linkedOptionId: _intN(j['linkedOptionId']),
      linkedOptionName: _strN(j['linkedOptionName']),
    );

ApplyOptionNamesResult applyOptionNamesResultFromJson(Json j) =>
    ApplyOptionNamesResult(
      updatedCells: _int(j['updatedCells']),
      updatedOptions: _int(j['updatedOptions']),
      warnings: _strList(j['warnings']),
    );

ChannelApplyOptionNamesResult channelApplyOptionNamesResultFromJson(Json j) =>
    ChannelApplyOptionNamesResult(
      updatedOptions: _int(j['updatedOptions']),
      skippedAwaitingId: _strList(j['skippedAwaitingId']),
    );

MasterFromChannelPreview masterFromChannelPreviewFromJson(Json j) =>
    MasterFromChannelPreview(
      productName: _strN(j['productName']),
      suggestedMasterName: _strN(j['suggestedMasterName']),
      status: _str(j['status']),
      categoryCode: _strN(j['categoryCode']),
      suggestedCategoryId: _intN(j['suggestedCategoryId']),
      suggestedCategoryName: _strN(j['suggestedCategoryName']),
      categoryResolved: _bool(j['categoryResolved']),
      options: _list(
        j['options'],
        (o) => MasterFromChannelOption(
          itemName: _str(o['itemName']),
          platformOptionId: _strN(o['platformOptionId']),
          sellerProductItemId: _strN(o['sellerProductItemId']),
          salePrice: _num(o['salePrice']),
          stockQuantity: _intN(o['stockQuantity']),
          attributes: _strMap(o['attributes']),
        ),
      ),
      commonAttributes: _strMap(j['commonAttributes']),
      notices: _strMap(j['notices']),
      noticeGroup: _strN(j['noticeGroup']),
      reusesExistingListing: _bool(j['reusesExistingListing']),
    );

// ── detail_content.dart ──────────────────────────────────────────────────
DetailBlock detailBlockFromJson(Json j) => DetailBlock(
      type: _str(j['type']),
      bind: _strN(j['bind']),
      src: _strN(j['src']),
      defaultValue: _strN(j['defaultValue']),
      widthPercent: _intN(j['widthPercent']),
      align: _strN(j['align']),
      heightPx: _intN(j['heightPx']),
      textStyle: _strMapN(j['textStyle']),
      processingPresetId: _intN(j['processingPresetId']),
    );

DetailTemplate detailTemplateFromJson(Json j) => DetailTemplate(
      id: _int(j['id']),
      name: _str(j['name']),
      blocks: _list(j['blocks'], detailBlockFromJson),
      active: _bool(j['active']),
      isDefault: _bool(j['isDefault']),
      blockCount: _intN(j['blockCount']),
      imageProcessingPresetId: _intN(j['imageProcessingPresetId']),
    );

MasterPoolImage masterPoolImageFromJson(Json j) => MasterPoolImage(
      id: _int(j['id']),
      imageUrl: _str(j['imageUrl']),
      sortOrder: _int(j['sortOrder']),
      assignedZones: _strList(j['assignedZones']),
      isSource: _bool(j['isSource']),
      productImageId: _intN(j['productImageId']),
    );

// ── master_support.dart ──────────────────────────────────────────────────
StandardCategory standardCategoryFromJson(Json j) => StandardCategory(
      id: _int(j['id']),
      name: _str(j['name']),
      platform: _str(j['platform']),
      platformCategoryId: _str(j['platformCategoryId']),
      parentId: _intN(j['parentId']),
    );

CategoryTreeNode categoryTreeNodeFromJson(Json j) => CategoryTreeNode(
      id: _int(j['id']),
      name: _str(j['name']),
      leaf: _bool(j['leaf']),
    );

ProductGalleryImage productGalleryImageFromJson(Json j) => ProductGalleryImage(
      id: _int(j['id']),
      productId: _int(j['productId']),
      sortOrder: _int(j['sortOrder']),
      imageUrl: _str(j['imageUrl']),
    );

ThumbnailTemplateSummary thumbnailTemplateSummaryFromJson(Json j) =>
    ThumbnailTemplateSummary(
      id: _int(j['id']),
      name: _str(j['name']),
      isDefault: _bool(j['isDefault']),
      fields: _list(
        j['fields'],
        (f) => TemplateField(
          key: _str(f['key']),
          label: _str(f['label']),
          defaultValue: _str(f['defaultValue']),
        ),
      ),
      imageGroupKey: _str(j['imageGroupKey']),
    );

DetailImageGroup detailImageGroupFromJson(Json j) => DetailImageGroup(
      id: _int(j['id']),
      code: _str(j['code']),
      name: _str(j['name']),
      sortOrder: _int(j['sortOrder']),
      templateCount: _int(j['templateCount']),
      imageCount: _int(j['imageCount']),
      usedByTemplateNames: _strList(j['usedByTemplateNames']),
    );

CategoryMapping categoryMappingFromJson(Json j) => CategoryMapping(
      platform: _str(j['platform']),
      platformCategoryId: _str(j['platformCategoryId']),
      platformCategoryName: _strN(j['platformCategoryName']),
      grandTotalOmitted: _bool(j['grandTotalOmitted']),
    );

MasterBox masterBoxFromJson(Json j) => MasterBox(
      id: _int(j['id']),
      type: _str(j['type']),
      cost: _num(j['cost']),
      isDefault: _bool(j['isDefault']),
    );

OutboundPlace outboundPlaceFromJson(Json j) =>
    OutboundPlace(code: _str(j['code']), name: _str(j['name']));

ReturnCenter returnCenterFromJson(Json j) => ReturnCenter(
      code: _str(j['code']),
      name: _str(j['name']),
      chargeName: _strN(j['chargeName']),
      contactNumber: _strN(j['contactNumber']),
      zipCode: _strN(j['zipCode']),
      address: _strN(j['address']),
      addressDetail: _strN(j['addressDetail']),
      returnCharge: _numN(j['returnCharge']),
      deliveryChargeOnReturn: _numN(j['deliveryChargeOnReturn']),
    );

ShippingSettings shippingSettingsFromJson(Json j) => ShippingSettings(
      marketplaceAccountId: _intN(j['marketplaceAccountId']),
      outboundShippingPlaceCode: _strN(j['outboundShippingPlaceCode']),
      returnCenterCode: _strN(j['returnCenterCode']),
      returnChargeName: _strN(j['returnChargeName']),
      returnContactNumber: _strN(j['returnContactNumber']),
      returnZipCode: _strN(j['returnZipCode']),
      returnAddress: _strN(j['returnAddress']),
      returnAddressDetail: _strN(j['returnAddressDetail']),
      returnCharge: _numN(j['returnCharge']),
      deliveryChargeOnReturn: _numN(j['deliveryChargeOnReturn']),
      deliveryMethod: _strN(j['deliveryMethod']),
      deliveryCompanyCode: _strN(j['deliveryCompanyCode']),
      deliveryChargeType: _strN(j['deliveryChargeType']),
      deliveryCharge: _numN(j['deliveryCharge']),
      freeShipOverAmount: _numN(j['freeShipOverAmount']),
      remoteAreaDeliverable: _strN(j['remoteAreaDeliverable']),
      unionDeliveryType: _strN(j['unionDeliveryType']),
      extraInfoMessage: _strN(j['extraInfoMessage']),
    );

/// Web `ShippingConfigRequest` — all 17 keys are sent, nulls included (same as
/// the web).
Json shippingConfigRequestToJson(ShippingSettings s) => {
      'outboundShippingPlaceCode': s.outboundShippingPlaceCode,
      'returnCenterCode': s.returnCenterCode,
      'returnChargeName': s.returnChargeName,
      'returnContactNumber': s.returnContactNumber,
      'returnZipCode': s.returnZipCode,
      'returnAddress': s.returnAddress,
      'returnAddressDetail': s.returnAddressDetail,
      'returnCharge': s.returnCharge,
      'deliveryChargeOnReturn': s.deliveryChargeOnReturn,
      'deliveryMethod': s.deliveryMethod,
      'deliveryCompanyCode': s.deliveryCompanyCode,
      'deliveryChargeType': s.deliveryChargeType,
      'deliveryCharge': s.deliveryCharge,
      'freeShipOverAmount': s.freeShipOverAmount,
      'remoteAreaDeliverable': s.remoteAreaDeliverable,
      'unionDeliveryType': s.unionDeliveryType,
      'extraInfoMessage': s.extraInfoMessage,
    };

/// FEATURE_2610_27 / D11 · D12 · FEATURE_2610_28 / D7 · D12 · D13 · D21 · D22.
SiteMargin siteMarginFromJson(Json j) => SiteMargin(
      site: _str(j['site']),
      marketPriceAt: _strN(j['marketPriceAt']),
      marketPrice: _numN(j['marketPrice']),
      systemPrice: _numN(j['systemPrice']),
      judgedPrice: _numN(j['judgedPrice']),
      marketPriceMissing: _bool(j['marketPriceMissing']),
      costSum: _numN(j['costSum']),
      components: _list(
        j['components'],
        (c) => CostComponent(
          productName: _str(c['productName']),
          quantity: _int(c['quantity']),
          unitPrice: _numN(c['unitPrice']),
          amount: _numN(c['amount']),
        ),
      ),
      delivery: _numN(j['delivery']),
      box: _numN(j['box']),
      commissionRate: _numN(j['commissionRate']),
      commissionAmount: _numN(j['commissionAmount']),
      shippingFeeCommission: _numN(j['shippingFeeCommission']),
      feeAmount: _numN(j['feeAmount']),
      marginAmount: _numN(j['marginAmount']),
      marginRate: _numN(j['marginRate']),
      breakEvenPrice: _numN(j['breakEvenPrice']),
      minMarginAmount: _numN(j['minMarginAmount']),
      minMarginRate: _numN(j['minMarginRate']),
      below: _bool(j['below']),
      reason: _strN(j['reason']),
    );

/// FEATURE_2610_27 / D1 · D3 · FEATURE_2610_28 / D20.
ListingMargins listingMarginsFromJson(Json j) => ListingMargins(
      listingId: _int(j['listingId']),
      platform: _str(j['platform']),
      options: _list(
        j['options'],
        (o) => OptionMargin(
          optionId: _int(o['optionId']),
          optionName: _str(o['optionName']),
          sites: _list(o['sites'], siteMarginFromJson),
        ),
      ),
    );

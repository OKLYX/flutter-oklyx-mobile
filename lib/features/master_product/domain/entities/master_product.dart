// Master product domain types — fields of web
// `domain/entities/MasterProductEntity.ts` (@09208a0).
// Only `data/models/master_json.dart` knows JSON (this file does not).

/// FEATURE_2612_03 / D17: stock mode of a master (web `MasterStockMode`).
enum MasterStockMode {
  alwaysStocked('ALWAYS_STOCKED'),
  actual('ACTUAL');

  const MasterStockMode(this.wire);

  /// The value sent to and received from the server.
  final String wire;
}

/// FEATURE_2612_04 / R1 · FEATURE_2612_17 / D8: master state (server
/// `MasterStockState`).
enum MasterStockState {
  inStock('IN_STOCK'),
  partial('PARTIAL'),
  soldOut('SOLD_OUT'),
  stopped('STOPPED');

  const MasterStockState(this.wire);

  /// The value sent to the server.
  final String wire;
}

class MasterComponent {
  final int productId;
  final String productName;
  final String? netContent;
  final String? netContentUnit;
  final int? unitStock;
  final int shortUnits;

  /// FEATURE_2612_13 / D28: the product is on actual stock.
  final bool actualStock;

  /// FEATURE_2612_13 / D2: per-seller numbers (false = integrated).
  final bool perSeller;

  /// FEATURE_2612_13 / D80 ②: per-seller numbers; empty otherwise.
  final List<SellerStockLine> sellerStocks;

  const MasterComponent({
    required this.productId,
    required this.productName,
    this.netContent,
    this.netContentUnit,
    this.unitStock,
    this.shortUnits = 0,
    this.actualStock = false,
    this.perSeller = false,
    this.sellerStocks = const [],
  });
}

class MasterOptionItem {
  final int productId;
  final String productName;
  final int quantity;

  const MasterOptionItem({
    required this.productId,
    required this.productName,
    required this.quantity,
  });
}

/// Web `MasterOptionResponse`.
class MasterOption {
  final int id;
  final String name;
  final List<MasterOptionItem> items;
  final int? deliveryId;
  final int? packageId;
  final Map<String, String>? categoryAttributes;
  final Map<String, String>? categoryNotices;
  final bool? marketRegistered;
  final int? stockQuantity;
  final int? clampedChannels;

  /// FEATURE_2611_19 / D28: update response only — one line per channel option
  /// whose market stock this save changed (empty = nothing sent).
  final List<MasterStockPushResult> stockPushResults;

  const MasterOption({
    required this.id,
    required this.name,
    required this.items,
    this.deliveryId,
    this.packageId,
    this.categoryAttributes,
    this.categoryNotices,
    this.marketRegistered,
    this.stockQuantity,
    this.clampedChannels,
    this.stockPushResults = const [],
  });
}

/// Web `MasterStockPushResult` (FEATURE_2611_19 / D28).
class MasterStockPushResult {
  final int productListingId;
  final String platform;
  final String? sellerName;
  final String optionName;

  /// `PUSHED` · `SKIPPED` · `FAILED` (the stock stays saved).
  final String result;

  /// The market's own text when [result] is `FAILED`.
  final String? message;

  const MasterStockPushResult({
    required this.productListingId,
    required this.platform,
    required this.optionName,
    required this.result,
    this.sellerName,
    this.message,
  });
}

/// Web `MasterProductResponse`.
class MasterProduct {
  final int id;
  final String name;
  final String? sourceImageUrl;
  final Map<String, String> fieldValues;
  final int? defaultDeliveryId;
  final int? defaultPackageId;
  final List<MasterComponent> components;
  final List<MasterOption> options;
  final List<String> tags;
  final String? registrationName;
  final bool? optionCheckSuffixEnabled;
  final String? optionCheckSuffix;
  final Map<String, String>? shippingOverride;
  // FEATURE_2610_13 / D120: 11st listings whose re-price failed after the
  // master shipping save (0 on every other response).
  final int priceRecalcFailedCount;
  final MasterStockMode stockMode;
  final int shortageUnits;

  /// FEATURE_2612_16 / D9 · FEATURE_2612_17 / D8: the state the server
  /// computes — stopped first, then the stored column and the channels.
  final MasterStockState? stockState;

  /// FEATURE_2612_16 / D6: channels of a PARTIAL master with a sold-out option
  /// (master list only; empty elsewhere).
  final List<SoldOutChannelLine> soldOutChannels;

  /// FEATURE_2612_12 / D30: marketplace account ids with a seller cancel the
  /// order sync has not read yet (master detail read only; empty elsewhere).
  final List<int> cancelRequestedAccountIds;

  const MasterProduct({
    required this.id,
    required this.name,
    required this.fieldValues,
    required this.components,
    required this.options,
    required this.tags,
    this.sourceImageUrl,
    this.defaultDeliveryId,
    this.defaultPackageId,
    this.registrationName,
    this.optionCheckSuffixEnabled,
    this.optionCheckSuffix,
    this.shippingOverride,
    this.priceRecalcFailedCount = 0,
    this.stockMode = MasterStockMode.alwaysStocked,
    this.shortageUnits = 0,
    this.stockState,
    this.soldOutChannels = const [],
    this.cancelRequestedAccountIds = const [],
  });
}

/// FEATURE_2612_03 — web `MasterStockFailure` (one `FAILED` market line).
class MasterStockFailure {
  final String? sellerName;
  final String? platform;
  final String optionName;
  final String? message;

  const MasterStockFailure({
    required this.optionName,
    this.sellerName,
    this.platform,
    this.message,
  });
}

/// FEATURE_2612_03 — web `MasterStockResult` (one master of a stock action).
class MasterStockResult {
  final int masterId;
  final String masterName;
  final String? notice;
  final int pushedCount;
  final int savedOnlyCount;
  final int failedCount;
  final List<MasterStockFailure> failures;

  const MasterStockResult({
    required this.masterId,
    required this.masterName,
    required this.pushedCount,
    required this.savedOnlyCount,
    required this.failedCount,
    required this.failures,
    this.notice,
  });
}

/// FEATURE_2612_13 / D62: why a channel option is paused (server `SalePause`).
enum SalePause {
  masterSoldOut('MASTER_SOLD_OUT'),
  channel('CHANNEL');

  const SalePause(this.wire);

  /// The value sent to and received from the server.
  final String wire;
}

/// FEATURE_2612_13 / D66 — one paused channel option after a stock rise.
class PausedOptionView {
  final int listingOptionId;
  final int masterId;
  final String masterName;
  final int listingId;
  final String sellerName;
  final String platform;
  final String optionName;
  final SalePause salePause;

  const PausedOptionView({
    required this.listingOptionId,
    required this.masterId,
    required this.masterName,
    required this.listingId,
    required this.sellerName,
    required this.platform,
    required this.optionName,
    required this.salePause,
  });
}

/// FEATURE_2612_13 / D48 · D74 — web `SoldOutPreviewResponse`.
class SoldOutPreview {
  final List<StockWarningLine> stockWarnings;
  final List<RelatedMasterLine> relatedMasters;

  const SoldOutPreview({
    required this.stockWarnings,
    required this.relatedMasters,
  });
}

/// FEATURE_2612_13 / D48 — a product number above 0.
class StockWarningLine {
  final int productId;
  final String productName;
  final String? sellerName;
  final int unitStock;

  const StockWarningLine({
    required this.productId,
    required this.productName,
    required this.unitStock,
    this.sellerName,
  });
}

/// FEATURE_2612_13 / D74 · D23 — a master sharing an actual product.
class RelatedMasterLine {
  final int masterId;
  final String masterName;
  final MasterStockMode stockMode;
  final List<String> sharedProductNames;
  final MasterStockState? stockState;

  const RelatedMasterLine({
    required this.masterId,
    required this.masterName,
    required this.stockMode,
    required this.sharedProductNames,
    this.stockState,
  });
}

/// FEATURE_2612_13 / D67 — web `ReleasePreviewResponse`.
class ReleasePreview {
  final List<ChannelPauseLine> channelPauses;

  const ReleasePreview({required this.channelPauses});
}

/// FEATURE_2612_13 / D67 — a channel with 「채널 정지」 options.
class ChannelPauseLine {
  final int masterId;
  final String masterName;
  final int listingId;
  final String sellerName;
  final String platform;

  const ChannelPauseLine({
    required this.masterId,
    required this.masterName,
    required this.listingId,
    required this.sellerName,
    required this.platform,
  });
}

/// FEATURE_2612_16 / D6 — a channel with at least one sold-out option; both
/// counts cover active options only.
class SoldOutChannelLine {
  final int listingId;
  final String platform;
  final String sellerName;
  final int optionCount;
  final int soldOutOptionCount;

  const SoldOutChannelLine({
    required this.listingId,
    required this.platform,
    required this.sellerName,
    required this.optionCount,
    required this.soldOutOptionCount,
  });
}

/// FEATURE_2612_13 / D28 ~ D30 · D45 — web `ActualStockOnPreviewResponse`.
class ActualStockOnPreview {
  final bool stockLinked;
  final List<ActualStockProductLine> products;
  final List<ActualStockMasterLine> masters;
  final List<SellerBalanceLine> sellers;

  const ActualStockOnPreview({
    required this.stockLinked,
    required this.products,
    required this.masters,
    required this.sellers,
  });
}

/// FEATURE_2612_13 — a product of the turn-on preview.
class ActualStockProductLine {
  final int productId;
  final String productName;
  final bool actualStock;
  final bool perSeller;

  const ActualStockProductLine({
    required this.productId,
    required this.productName,
    required this.actualStock,
    required this.perSeller,
  });
}

/// FEATURE_2612_13 / D30 · D31 — a master using the product.
class ActualStockMasterLine {
  final int masterId;
  final String masterName;
  final MasterStockMode stockMode;
  final MasterStockState? stockState;
  final bool becomesAlwaysStocked;

  const ActualStockMasterLine({
    required this.masterId,
    required this.masterName,
    required this.stockMode,
    required this.becomesAlwaysStocked,
    this.stockState,
  });
}

/// FEATURE_2612_13 / D45 · D80 ① — a seller's ledger balance.
class SellerBalanceLine {
  final int sellerId;
  final String sellerName;
  final int productId;
  final int onHand;

  const SellerBalanceLine({
    required this.sellerId,
    required this.sellerName,
    required this.productId,
    required this.onHand,
  });
}

/// FEATURE_2612_13 / D31 — web `ActualStockOffPreviewResponse`.
class ActualStockOffPreview {
  final List<ActualStockMasterLine> masters;

  const ActualStockOffPreview({required this.masters});
}

/// FEATURE_2612_13 / D32 — web `ProductActualStockResponse`.
class ProductActualStock {
  final int productId;
  final String productName;
  final bool actualStock;
  final bool perSeller;
  final String? actualStockSince;
  final int? unitStock;
  final List<SellerStockLine> sellerStocks;
  final List<ActualStockMasterLine> masters;

  const ProductActualStock({
    required this.productId,
    required this.productName,
    required this.actualStock,
    required this.perSeller,
    required this.sellerStocks,
    required this.masters,
    this.actualStockSince,
    this.unitStock,
  });
}

/// FEATURE_2612_13 / D80 ② — one seller's number.
class SellerStockLine {
  final int sellerId;
  final String sellerName;
  final int unitStock;

  const SellerStockLine({
    required this.sellerId,
    required this.sellerName,
    required this.unitStock,
  });
}

/// FEATURE_2612_13 / D45 — a counted number (request line).
class ActualStockCount {
  final int productId;
  final int sellerId;
  final int quantity;

  const ActualStockCount({
    required this.productId,
    required this.sellerId,
    required this.quantity,
  });
}

/// Web `MasterProductPageResponse`.
class MasterProductPage {
  final List<MasterProduct> content;
  final int totalElements;
  final int totalPages;
  final int number;
  final int size;

  const MasterProductPage({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.number,
    required this.size,
  });
}

/// FEATURE_2612_04 / R4: master count per stock tab (`stock-state-counts`).
class MasterStockStateCounts {
  final int all;
  final int inStock;
  final int partial;
  final int soldOut;
  final int stopped;

  const MasterStockStateCounts({
    required this.all,
    required this.inStock,
    required this.partial,
    required this.soldOut,
    required this.stopped,
  });
}

/// Web `MasterProductByComponents`.
class MasterByComponents {
  final int id;
  final String name;
  final int optionCount;

  const MasterByComponents({
    required this.id,
    required this.name,
    required this.optionCount,
  });
}

class MasterComponentRef {
  final int productId;
  final String productName;

  const MasterComponentRef(
      {required this.productId, required this.productName});
}

/// Web `MasterProductByAnyComponent`.
class MasterByAnyComponent {
  final int id;
  final String name;
  final List<MasterComponentRef> components;

  const MasterByAnyComponent({
    required this.id,
    required this.name,
    required this.components,
  });
}

/// Web `MasterCategoryResponse`. The repository returns `null` when unset.
class MasterCategory {
  final int categoryId;
  final String categoryName;

  const MasterCategory({required this.categoryId, required this.categoryName});
}

/// Web `CategoryAttribute`. [inputType] = 'TEXT' | 'SELECT' | 'NUMBER'.
class CategoryAttribute {
  final String name;
  final bool required;
  final String inputType;
  final List<String> options;
  final String? basicUnit;

  /// Coupang choice-group number (web `groupNumber`, backend 2026-08-30).
  /// Required attributes sharing one number are satisfied by any one of them.
  /// `null` = no group (the backend turns "NONE" and blank into null).
  final String? groupNumber;

  const CategoryAttribute({
    required this.name,
    required this.required,
    required this.inputType,
    required this.options,
    this.basicUnit,
    this.groupNumber,
  });
}

/// Web `CategoryNotice`.
class CategoryNotice {
  final String key;
  final String label;
  final bool required;
  final String? groupName;

  const CategoryNotice({
    required this.key,
    required this.label,
    required this.required,
    this.groupName,
  });
}

/// Web `CategoryMetaValues`.
class CategoryMetaValues {
  final Map<String, String> attributes;
  final Map<String, String> notices;
  final String? noticeGroup;

  const CategoryMetaValues({
    required this.attributes,
    required this.notices,
    this.noticeGroup,
  });
}

/// Web `CategoryMetaResponse`.
class CategoryMeta {
  final List<CategoryAttribute> attributes;
  final List<CategoryNotice> notices;
  final CategoryMetaValues values;

  const CategoryMeta({
    required this.attributes,
    required this.notices,
    required this.values,
  });
}

/// Web `CategoryMetaSchemaResponse`.
class CategoryMetaSchema {
  final List<CategoryAttribute> attributes;
  final List<CategoryNotice> notices;

  const CategoryMetaSchema({required this.attributes, required this.notices});
}

/// Web `MatrixCell`.
class MatrixCell {
  final int productListingId;
  final String name;
  final String registrationName;

  /// FEATURE_2611_11 / D24: true = [registrationName] is the automatic name
  /// (the panel shows 「자동」).
  final bool registrationNameAuto;
  final String? platformProductId;
  final num? sellingPrice;

  /// FEATURE_2610_26 / D50: the Auction price of the same option on an ESM cell
  /// ([sellingPrice] = Gmarket); null elsewhere.
  final num? auctionSellingPrice;
  final String? status;
  final String? categoryCode;
  final String? categoryName;
  final bool? usesOwnCategory;
  final bool? needsMarketSync;

  /// FEATURE_2610_36 / D14: the Coupang bundle type this listing has on the
  /// market (`SINGLE` · `AB`); null = not known yet.
  final String? marketBundleType;

  /// FEATURE_2611_27 / D20 — true = this group uses the market values.
  final bool? usesMarketAttributes;
  final bool? usesMarketTags;
  final bool? usesMarketShipping;

  const MatrixCell({
    required this.productListingId,
    required this.name,
    required this.registrationName,
    this.registrationNameAuto = true,
    this.platformProductId,
    this.sellingPrice,
    this.auctionSellingPrice,
    this.status,
    this.categoryCode,
    this.categoryName,
    this.usesOwnCategory,
    this.needsMarketSync,
    this.marketBundleType,
    this.usesMarketAttributes,
    this.usesMarketTags,
    this.usesMarketShipping,
  });
}

/// Web `MatrixRow`.
class MatrixRow {
  final int sellerId;
  final String sellerName;
  final String platform;
  final int accountId;
  final String accountLabel;
  final bool registered;
  final MatrixCell? cell;
  final List<MatrixCell>? cells;

  const MatrixRow({
    required this.sellerId,
    required this.sellerName,
    required this.platform,
    required this.accountId,
    required this.accountLabel,
    required this.registered,
    this.cell,
    this.cells,
  });
}

/// Web `ListingMatrixResponse`.
class ListingMatrix {
  final int masterId;
  final String masterName;
  final List<MatrixRow> rows;
  final String? masterCategoryName;

  const ListingMatrix({
    required this.masterId,
    required this.masterName,
    required this.rows,
    this.masterCategoryName,
  });
}

/// Web `ShippingForceApplyResponse`.
class ShippingForceApplyResult {
  final int affectedChannels;
  // FEATURE_2610_13 / D120: changed 11st listings whose re-price failed.
  final int priceRecalcFailedCount;

  const ShippingForceApplyResult({
    required this.affectedChannels,
    this.priceRecalcFailedCount = 0,
  });
}

// ── Requests ─────────────────────────────────────────────────────────────
// A web `?` field (undefined = key omitted) is `null` in Dart = key omitted
// when serialized.

class MasterOptionRequestItem {
  final int productId;
  final int quantity;

  const MasterOptionRequestItem(
      {required this.productId, required this.quantity});
}

/// Web `MasterOptionRequest`. ⚠️ Omitting [stockQuantity] clears it to unset
/// (same as the web).
class MasterOptionRequest {
  final String name;
  final List<MasterOptionRequestItem> items;
  final int? deliveryId;
  final int? packageId;
  final Map<String, String>? categoryAttributes;
  final Map<String, String>? categoryNotices;
  final int? stockQuantity;

  const MasterOptionRequest({
    required this.name,
    required this.items,
    this.deliveryId,
    this.packageId,
    this.categoryAttributes,
    this.categoryNotices,
    this.stockQuantity,
  });
}

/// Web `MasterProductRequest`.
class MasterProductRequest {
  final String name;
  final List<int> componentProductIds;
  final Map<String, String>? fieldValues;
  final int? defaultDeliveryId;
  final int? defaultPackageId;
  final List<MasterOptionRequest>? options;

  const MasterProductRequest({
    required this.name,
    required this.componentProductIds,
    this.fieldValues,
    this.defaultDeliveryId,
    this.defaultPackageId,
    this.options,
  });
}

/// Web `MasterProductUpdateRequest`.
class MasterProductUpdateRequest {
  final String? name;
  final Map<String, String>? fieldValues;
  final List<int>? componentProductIds;
  final int? defaultDeliveryId;
  final int? defaultPackageId;

  const MasterProductUpdateRequest({
    this.name,
    this.fieldValues,
    this.componentProductIds,
    this.defaultDeliveryId,
    this.defaultPackageId,
  });
}

/// Web `MasterCompositionOptionSpec`.
class MasterCompositionOptionSpec {
  final int? optionId;
  final String name;
  final List<MasterOptionRequestItem> items;

  const MasterCompositionOptionSpec({
    required this.name,
    required this.items,
    this.optionId,
  });
}

/// Web `MasterCompositionRequest`.
class MasterCompositionRequest {
  final List<int> componentProductIds;
  final List<MasterCompositionOptionSpec> options;

  const MasterCompositionRequest({
    required this.componentProductIds,
    required this.options,
  });
}

/// Web `CategoryAttributesRequest`. The [noticeGroup] key is sent even when
/// null (web `?? null`).
class CategoryAttributesRequest {
  final Map<String, String> attributes;
  final Map<String, String> notices;
  final String? noticeGroup;

  const CategoryAttributesRequest({
    required this.attributes,
    required this.notices,
    this.noticeGroup,
  });
}

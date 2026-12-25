// Channel registration / approval / option domain types — web
// `domain/entities/ListingRegistrationEntity.ts` (@09208a0).
// Status and source strings keep the web union values (ListingStatusCode,
// GeneratedSourceCode).

/// Web `ListingStatus`.
abstract final class ListingStatusCode {
  static const draft = 'DRAFT';
  static const submitted = 'SUBMITTED';
  static const selling = 'SELLING';
  static const rejected = 'REJECTED';
  static const suspended = 'SUSPENDED';
}

/// Web `GeneratedSource` · `priceSource` · `optionNameSource`.
abstract final class GeneratedSourceCode {
  static const auto = 'AUTO';
  static const manualOverride = 'MANUAL_OVERRIDE';

  /// FEATURE_2611_11 / D7 · D23: taken from the market (thumbnail 「마켓 이미지」 ·
  /// detail 「마켓 상세」). Only `source` / `thumbnailSource` carry it.
  static const market = 'MARKET';
}

/// Web `MarketSyncResponse` — 「마켓 기준으로 맞추기」 result
/// (FEATURE_2611_11 / D9 · D11 · D35).
class MarketSyncResult {
  /// 「노출상품명」 after the sync.
  final String name;

  /// Stored 「등록상품명」 after the sync; null = the automatic name is used.
  final String? registrationName;

  /// Why the photos were left as they were (the server's guidance text, e.g.
  /// the 11st photo read notice); null = no notice.
  final String? imageNotice;

  const MarketSyncResult({
    required this.name,
    this.registrationName,
    this.imageNotice,
  });
}

/// Web `OptionPrice`.
class OptionPrice {
  final int optionId;
  final String? optionName;
  final num sellingPrice;
  final bool? active;
  final bool? onMarket;
  final int? stockQuantity;
  final int maxStock;
  final String? priceSource;
  final String? optionNameSource;
  final bool? channelOnly;

  /// FEATURE_2610_26 / D50: on a Gmarket · Auction (ESM) listing [sellingPrice]
  /// is the Gmarket price and this is the Auction price; null on every other
  /// platform.
  final num? auctionSellingPrice;

  /// FEATURE_2610_26 / D53 ②: origin of [auctionSellingPrice]; null elsewhere.
  final String? auctionPriceSource;

  const OptionPrice({
    required this.optionId,
    required this.sellingPrice,
    required this.maxStock,
    this.optionName,
    this.active,
    this.onMarket,
    this.stockQuantity,
    this.priceSource,
    this.optionNameSource,
    this.channelOnly,
    this.auctionSellingPrice,
    this.auctionPriceSource,
  });
}

/// Web `GeneratedProductResponse`.
class GeneratedProduct {
  final int productListingId;
  final String? thumbnailUrl;
  final String? detailHtml;
  final String source;
  final String thumbnailSource;
  final Map<String, String> fieldValues;
  final List<String> tags;
  // FEATURE_2612_18 / D4 · D20: computed by the server — the app never merges
  // or cuts tags again. [sentTags] null = an old server response = unread.
  final List<String> masterTags;
  final List<String>? sentTags;
  final List<String> cutTags;
  final int tagLimit;
  final bool tagsLockedOnMarket;
  final List<OptionPrice> optionPrices;
  final Map<String, String>? shippingOverride;
  final bool? shippingReady;
  final int? detailTemplateId;
  // FEATURE_2610_13 / D120 · FEATURE_2610_26 / D65: 1 when this 11st or ESM
  // listing's re-price failed after a shipping save, else 0.
  final int priceRecalcFailedCount;

  const GeneratedProduct({
    required this.productListingId,
    required this.source,
    required this.thumbnailSource,
    required this.fieldValues,
    required this.tags,
    required this.optionPrices,
    this.masterTags = const [],
    this.sentTags,
    this.cutTags = const [],
    this.tagLimit = 0,
    this.tagsLockedOnMarket = false,
    this.thumbnailUrl,
    this.detailHtml,
    this.shippingOverride,
    this.shippingReady,
    this.detailTemplateId,
    this.priceRecalcFailedCount = 0,
  });
}

/// Web `ChannelAddResponse`.
class ChannelAddResult {
  final int productListingId;
  final String status;
  final GeneratedProduct generated;
  final String? categoryWarning;

  const ChannelAddResult({
    required this.productListingId,
    required this.status,
    required this.generated,
    this.categoryWarning,
  });
}

/// Web `BatchChannelAddRequest.targets[]`.
class ChannelTarget {
  final int sellerId;
  final String platform;

  const ChannelTarget({required this.sellerId, required this.platform});
}

/// Web `BatchChannelAddResult`.
class BatchChannelAddItem {
  final int sellerId;
  final String platform;
  final bool success;
  final int? productListingId;
  final String? errorMessage;

  const BatchChannelAddItem({
    required this.sellerId,
    required this.platform,
    required this.success,
    this.productListingId,
    this.errorMessage,
  });
}

/// Web `BatchChannelAddResponse`.
class BatchChannelAddResult {
  final int requested;
  final int succeeded;
  final int failed;
  final List<BatchChannelAddItem> results;

  const BatchChannelAddResult({
    required this.requested,
    required this.succeeded,
    required this.failed,
    required this.results,
  });
}

/// Web `ListingRegisterResponse`.
class ListingRegisterResult {
  final int productListingId;
  final String status;
  final String? platformProductId;

  /// FEATURE_2610_34 / D9 · D18: one line for the upload success notice;
  /// null unless the registration went out without 총 수량.
  final String? grandTotalNotice;

  const ListingRegisterResult({
    required this.productListingId,
    required this.status,
    this.platformProductId,
    this.grandTotalNotice,
  });
}

/// FEATURE_2611_25 / §3-1: one differing option of an option-level line.
class ListingUpdatePreviewOption {
  final int productListingOptionId;
  final String optionName;
  final String coupangValue;
  final String oclyxValue;

  const ListingUpdatePreviewOption({
    required this.productListingOptionId,
    required this.optionName,
    required this.coupangValue,
    required this.oclyxValue,
  });
}

/// FEATURE_2611_25 / §3-1: one item that differs from Coupang (or that oclyx
/// cannot build — [selectable] = false, D15).
class ListingUpdatePreviewLine {
  final String key;
  final String label;
  final bool selectable;
  final String? unavailableReason;
  final String? coupangValue;
  final String? oclyxValue;
  final List<ListingUpdatePreviewOption> options;

  const ListingUpdatePreviewLine({
    required this.key,
    required this.label,
    required this.selectable,
    required this.options,
    this.unavailableReason,
    this.coupangValue,
    this.oclyxValue,
  });
}

/// FEATURE_2611_25 / D31: one option check row of the update sheet.
class ListingUpdateOptionLine {
  final int productListingOptionId;
  final String optionName;
  final bool checked;

  const ListingUpdateOptionLine({
    required this.productListingOptionId,
    required this.optionName,
    required this.checked,
  });
}

/// FEATURE_2611_25 / §3-1: `GET …/update-request/preview`.
class ListingUpdatePreview {
  final int productListingId;
  final List<ListingUpdatePreviewLine> items;
  final bool approvalPending;
  final bool mixedBundle;
  final List<ListingUpdateOptionLine> optionLines;

  const ListingUpdatePreview({
    required this.productListingId,
    required this.items,
    required this.approvalPending,
    required this.mixedBundle,
    required this.optionLines,
  });
}

/// FEATURE_2611_25 / §3-2: `POST …/update-request` body — item keys to
/// overwrite and listing option ids to send.
class ListingUpdateSelection {
  final List<String> overwrite;
  final List<int> addOptions;

  const ListingUpdateSelection({
    required this.overwrite,
    required this.addOptions,
  });
}

/// Web `ListingStatusOption`. [approvalStatus] = 'APPROVED' | 'NOT_APPROVED'.
class ListingStatusOption {
  final int optionId;
  final String approvalStatus;
  final String? platformOptionId;

  const ListingStatusOption({
    required this.optionId,
    required this.approvalStatus,
    this.platformOptionId,
  });
}

/// Web `ListingStatusResponse`.
class ListingStatusResult {
  final int productListingId;
  final String status;
  final List<ListingStatusOption> options;
  final String? reviewNote;
  final String? reviewNoteState;

  const ListingStatusResult({
    required this.productListingId,
    required this.status,
    required this.options,
    this.reviewNote,
    this.reviewNoteState,
  });
}

/// Web `MasterApprovalRefreshResult` — one picked listing's line of the
/// master-wide approval refresh (FEATURE_2610_38 / D10). [outcome] =
/// 'REFRESHED' | 'SKIPPED' | 'FAILED'. [status] · [reviewNote] ·
/// [reviewNoteState] are filled on REFRESHED only, [message] on SKIPPED ·
/// FAILED only.
class MasterApprovalRefreshLine {
  final int productListingId;
  final String platform;
  final String outcome;
  final String? status;
  final String? reviewNote;
  final String? reviewNoteState;
  final String? message;

  const MasterApprovalRefreshLine({
    required this.productListingId,
    required this.platform,
    required this.outcome,
    this.status,
    this.reviewNote,
    this.reviewNoteState,
    this.message,
  });
}

/// Web `MasterApprovalRefreshResponse` (FEATURE_2610_38 / D10). [requested] =
/// ids received; [results] = one line per id, in the order received.
class MasterApprovalRefreshResult {
  final int requested;
  final int refreshed;
  final int skipped;
  final int failed;
  final List<MasterApprovalRefreshLine> results;

  const MasterApprovalRefreshResult({
    required this.requested,
    required this.refreshed,
    required this.skipped,
    required this.failed,
    required this.results,
  });
}

/// Web `PropagateResponse`.
class PropagateResult {
  final int propagated;
  final int skipped;
  final int failed;

  const PropagateResult({
    required this.propagated,
    required this.skipped,
    required this.failed,
  });
}

/// Web `ChannelSyncTotals`.
class ChannelSyncTotals {
  final int affectedChannels;
  final int missingOptions;
  final int channelOnlyOptions;
  final int quantityMismatch;

  const ChannelSyncTotals({
    required this.affectedChannels,
    required this.missingOptions,
    required this.channelOnlyOptions,
    required this.quantityMismatch,
  });
}

/// Web `ChannelSyncChannel`.
class ChannelSyncChannel {
  final int listingId;
  final String sellerName;
  final String platform;
  final bool onMarket;
  final List<String> missingOptions;
  final List<String> channelOnlyOptions;
  final List<String> marketChannelOnlyOptions;
  final List<String> quantityMismatchOptions;

  const ChannelSyncChannel({
    required this.listingId,
    required this.sellerName,
    required this.platform,
    required this.onMarket,
    required this.missingOptions,
    required this.channelOnlyOptions,
    required this.marketChannelOnlyOptions,
    required this.quantityMismatchOptions,
  });
}

/// Web `ChannelSyncPreview`.
class ChannelSyncPreview {
  final bool inSync;
  final ChannelSyncTotals totals;
  final List<ChannelSyncChannel> channels;

  const ChannelSyncPreview({
    required this.inSync,
    required this.totals,
    required this.channels,
  });
}

/// Web `ListingOptionSummary`.
class ListingOptionSummary {
  final int optionId;
  final String optionName;
  final num sellingPrice;
  final bool active;
  final String approvalStatus;
  final int? stockQuantity;
  final int maxStock;
  final String? priceSource;
  final String? optionNameSource;
  final bool? channelOnly;
  final String? platformOptionId;
  final int? masterOptionId;

  /// FEATURE_2610_26 / D50: the Auction price of an ESM option ([sellingPrice]
  /// = Gmarket); null elsewhere.
  final num? auctionSellingPrice;

  /// FEATURE_2610_26 / D53 ②: origin of [auctionSellingPrice]; null elsewhere.
  final String? auctionPriceSource;

  // FEATURE_2612_13 / D62: MASTER_SOLD_OUT · CHANNEL · null = selling.
  final String? salePause;

  const ListingOptionSummary({
    required this.optionId,
    required this.optionName,
    required this.sellingPrice,
    required this.active,
    required this.approvalStatus,
    required this.maxStock,
    this.stockQuantity,
    this.priceSource,
    this.optionNameSource,
    this.channelOnly,
    this.platformOptionId,
    this.masterOptionId,
    this.auctionSellingPrice,
    this.auctionPriceSource,
    this.salePause,
  });
}

/// Web `ListingOptionsResponse`.
class ListingOptions {
  final int productListingId;
  final String status;
  final List<ListingOptionSummary> options;
  final bool? needsResync;
  final String? registrationName;

  const ListingOptions({
    required this.productListingId,
    required this.status,
    required this.options,
    this.needsResync,
    this.registrationName,
  });
}

/// Web `MasterChannelOptionCell`.
class ChannelOptionCell {
  final int productListingId;
  final String? platformProductId;
  final String status;
  final List<ListingOptionSummary> options;

  const ChannelOptionCell({
    required this.productListingId,
    required this.status,
    required this.options,
    this.platformProductId,
  });
}

/// Web `MasterChannelOptionsResponse`.
class MasterChannelOptions {
  final int masterId;
  final List<ChannelOptionCell> cells;

  const MasterChannelOptions({required this.masterId, required this.cells});
}

/// Web `OptionStocksRequest.stocks[]` — [stockQuantity] null = back to
/// inherited (the key is still sent).
class OptionStockChange {
  final int optionId;
  final int? stockQuantity;

  const OptionStockChange({required this.optionId, this.stockQuantity});
}

/// Web `OptionPricesRequest.prices[]` — [sellingPrice] null = back to the
/// auto-calculated price (the key is still sent).
class OptionPriceChange {
  final int optionId;
  final num? sellingPrice;

  /// FEATURE_2610_26 / D53 ②: true on an ESM option — then
  /// [auctionSellingPrice] is sent too (null = back to the calculated Auction
  /// price); false leaves the key out.
  final bool esm;
  final num? auctionSellingPrice;

  const OptionPriceChange({
    required this.optionId,
    this.sellingPrice,
    this.esm = false,
    this.auctionSellingPrice,
  });
}

/// Web `OptionNamesRequest.names[]` — [optionName] null = back to the master
/// option name (the key is still sent).
class OptionNameChange {
  final int optionId;
  final String? optionName;

  const OptionNameChange({required this.optionId, this.optionName});
}

class ChannelPriceFailure {
  final String optionName;
  final String message;

  const ChannelPriceFailure({required this.optionName, required this.message});
}

/// Web `ChannelPriceUpdateResponse`.
class ChannelPriceUpdateResult {
  final ListingOptions listing;
  final int pushed;
  final List<String> skipped;
  final List<ChannelPriceFailure> failed;

  const ChannelPriceUpdateResult({
    required this.listing,
    required this.pushed,
    required this.skipped,
    required this.failed,
  });
}

/// One option whose stock the market refused — the stock IS saved
/// (FEATURE_2611_19 / D6).
class ChannelStockFailure {
  final String optionName;
  final String message;

  const ChannelStockFailure({required this.optionName, required this.message});
}

/// Web `ChannelStockUpdateResponse` (FEATURE_2611_19 / D7) — the price result's
/// shape, but [failed] = saved and refused by the market. On a platform without
/// a stock push all three are empty / 0 and `listing.needsResync` keeps its old
/// meaning.
class ChannelStockUpdateResult {
  final ListingOptions listing;
  final int pushed;
  final List<String> skipped;
  final List<ChannelStockFailure> failed;

  const ChannelStockUpdateResult({
    required this.listing,
    required this.pushed,
    required this.skipped,
    required this.failed,
  });
}

class ImportPreviewComponent {
  final int productId;
  final String? brand;
  final String productName;

  const ImportPreviewComponent({
    required this.productId,
    required this.productName,
    this.brand,
  });
}

class ImportPreviewOption {
  final String itemName;
  final String? vendorItemId;
  final String? sellerProductItemId;
  final num salePrice;
  final int? stockQuantity;

  const ImportPreviewOption({
    required this.itemName,
    required this.salePrice,
    this.vendorItemId,
    this.sellerProductItemId,
    this.stockQuantity,
  });
}

/// Web `ImportPreviewResponse`.
class ImportPreview {
  final String productName;
  final String status;
  final String categoryCode;
  final bool categoryMatched;
  final String? categoryWarning;
  final List<String> channelTags;
  final bool reusesExistingListing;
  final List<ImportPreviewComponent> components;
  final List<ImportPreviewOption> options;

  const ImportPreview({
    required this.productName,
    required this.status,
    required this.categoryCode,
    required this.categoryMatched,
    required this.channelTags,
    required this.reusesExistingListing,
    required this.components,
    required this.options,
    this.categoryWarning,
  });
}

/// Web `ImportOptionSpec` (request). The [vendorItemId] key is sent even when
/// null.
class ImportOptionSpec {
  final String? vendorItemId;
  final String itemName;
  final String masterOptionName;
  final List<MasterItemQuantity> components;

  const ImportOptionSpec({
    required this.itemName,
    required this.masterOptionName,
    required this.components,
    this.vendorItemId,
  });
}

/// A `{productId, quantity}` pair — component quantity in an import request.
class MasterItemQuantity {
  final int productId;
  final int quantity;

  const MasterItemQuantity({required this.productId, required this.quantity});
}

/// Web `DetachedListing`.
class DetachedListing {
  final int productListingId;
  final String platformProductId;
  final String name;
  final String status;

  const DetachedListing({
    required this.productListingId,
    required this.platformProductId,
    required this.name,
    required this.status,
  });
}

/// Web `MarketOption`.
class MarketOption {
  final String? itemName;
  final String? vendorItemId;
  final String? sellerProductItemId;
  final num? salePrice;
  final int? linkedOptionId;
  final String? linkedOptionName;

  const MarketOption({
    this.itemName,
    this.vendorItemId,
    this.sellerProductItemId,
    this.salePrice,
    this.linkedOptionId,
    this.linkedOptionName,
  });
}

/// Web `ApplyOptionNamesResponse`.
class ApplyOptionNamesResult {
  final int updatedCells;
  final int updatedOptions;
  final List<String> warnings;

  const ApplyOptionNamesResult({
    required this.updatedCells,
    required this.updatedOptions,
    required this.warnings,
  });
}

/// Web `ChannelApplyOptionNamesResponse`.
class ChannelApplyOptionNamesResult {
  final int updatedOptions;
  final List<String> skippedAwaitingId;

  const ChannelApplyOptionNamesResult({
    required this.updatedOptions,
    required this.skippedAwaitingId,
  });
}

/// Web `MasterFromChannelOption`.
class MasterFromChannelOption {
  final String itemName;
  final String? platformOptionId;
  final String? sellerProductItemId;
  final num salePrice;
  final int? stockQuantity;
  final Map<String, String> attributes;

  const MasterFromChannelOption({
    required this.itemName,
    required this.salePrice,
    required this.attributes,
    this.platformOptionId,
    this.sellerProductItemId,
    this.stockQuantity,
  });
}

/// Web `MasterFromChannelPreview`.
class MasterFromChannelPreview {
  final String? productName;
  final String? suggestedMasterName;
  final String status;
  final String? categoryCode;
  final int? suggestedCategoryId;
  final String? suggestedCategoryName;
  final bool categoryResolved;
  final List<MasterFromChannelOption> options;
  final Map<String, String> commonAttributes;
  final Map<String, String> notices;
  final String? noticeGroup;
  final bool reusesExistingListing;

  const MasterFromChannelPreview({
    required this.status,
    required this.categoryResolved,
    required this.options,
    required this.commonAttributes,
    required this.notices,
    required this.reusesExistingListing,
    this.productName,
    this.suggestedMasterName,
    this.categoryCode,
    this.suggestedCategoryId,
    this.suggestedCategoryName,
    this.noticeGroup,
  });
}

/// Web `SiteMargin` — the margin of one price on one site (FEATURE_2610_27 /
/// D2 · D5 · D11 · D12 · FEATURE_2610_28 / D7 · D12 · D13 · D21 · D22). Every
/// amount is null and [components] is empty when the margin cannot be
/// calculated; [reason] then says why.
class SiteMargin {
  /// 'COUPANG' · 'ELEVENST' · 'GMARKET' · 'AUCTION' (FEATURE_2610_28 / D21).
  final String site;

  /// KST wall clock 'yyyy-MM-ddTHH:mm:ss…' (D32); null = never confirmed, and
  /// always null on a preview.
  final String? marketPriceAt;

  /// The price live on the market; null = unknown.
  final num? marketPrice;
  final num? systemPrice;

  /// marketPrice ?? systemPrice (D2); for a preview = the price typed in.
  final num? judgedPrice;

  /// true = no market price, the system price was judged (D2).
  final bool marketPriceMissing;
  final num? costSum;

  /// FEATURE_2610_28 / D7 · D14 · D15: the components behind [costSum], in BOM
  /// order.
  final List<CostComponent> components;
  final num? delivery;
  final num? box;

  /// FEATURE_2610_28 / D12: the sale commission rate with VAT (0.119 = 11.9%).
  final num? commissionRate;

  /// FEATURE_2610_28 / D12: the sale commission in won.
  final num? commissionAmount;

  /// FEATURE_2610_28 / D12: the 11st · ESM delivery-fee commission in won; 0
  /// on every other site.
  final num? shippingFeeCommission;

  /// [commissionAmount] + [shippingFeeCommission].
  final num? feeAmount;
  final num? marginAmount;

  /// 0.1234 = 12.34%.
  final num? marginRate;
  final num? breakEvenPrice;

  /// FEATURE_2610_28 / D13: the margin preset's minimum amount; null = unset.
  final num? minMarginAmount;

  /// FEATURE_2610_28 / D13: the margin preset's minimum rate; null = unset.
  final num? minMarginRate;

  /// Under the margin preset's minimum amount or rate (D5).
  final bool below;
  final String? reason;

  const SiteMargin({
    required this.site,
    required this.marketPriceMissing,
    required this.components,
    required this.below,
    this.marketPriceAt,
    this.marketPrice,
    this.systemPrice,
    this.judgedPrice,
    this.costSum,
    this.delivery,
    this.box,
    this.commissionRate,
    this.commissionAmount,
    this.shippingFeeCommission,
    this.feeAmount,
    this.marginAmount,
    this.marginRate,
    this.breakEvenPrice,
    this.minMarginAmount,
    this.minMarginRate,
    this.reason,
  });
}

/// Web `CostComponent` — one component of [SiteMargin.costSum]
/// (FEATURE_2610_28 / D7 · D14); [unitPrice] · [amount] null = 「단가 없음」.
class CostComponent {
  final String productName;
  final int quantity;
  final num? unitPrice;
  final num? amount;

  const CostComponent({
    required this.productName,
    required this.quantity,
    this.unitPrice,
    this.amount,
  });
}

/// Web `OptionMargin` — one option of `GET …/margins` (FEATURE_2610_27 / D3 ·
/// FEATURE_2610_28 / D20).
class OptionMargin {
  final int optionId;
  final String optionName;

  /// One per site — Gmarket then Auction on an ESM option (FEATURE_2610_28 /
  /// D20 · D21).
  final List<SiteMargin> sites;

  const OptionMargin({
    required this.optionId,
    required this.optionName,
    required this.sites,
  });
}

/// Web `ListingMarginResponse`.
class ListingMargins {
  final int listingId;
  final String platform;
  final List<OptionMargin> options;

  const ListingMargins({
    required this.listingId,
    required this.platform,
    required this.options,
  });
}

/// FEATURE_2611_27 / D27 — the `group` values of `POST …/use-master-values`.
const String kMarketValueGroupAttributes = 'ATTRIBUTES';
const String kMarketValueGroupTags = 'TAGS';
const String kMarketValueGroupShipping = 'SHIPPING';

import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:flutter_oklyn_mobile/core/error/failure.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/detail_content.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/listing_registration.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/master_product.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/master_support.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/repositories/master_product_repository.dart';

/// The only gateway the six master product screens use to call the server (thin delegation) — FEATURE_2609_80.
class MasterProductUseCase {
  final MasterProductRepository repository;

  MasterProductUseCase({required this.repository});

  /// M1
  Future<Either<Failure, MasterProductPage>> listMasters(
          {required int page,
          required int size,
          required String sort,
          String? search,
          MasterStockState? stockState}) =>
      repository.listMasters(
          page: page,
          size: size,
          sort: sort,
          search: search,
          stockState: stockState);

  /// M2
  Future<Either<Failure, MasterProduct>> getMaster(int id) =>
      repository.getMaster(id);

  /// M3
  Future<Either<Failure, List<MasterByComponents>>> findByComponents(
          List<int> productIds) =>
      repository.findByComponents(productIds);

  /// M4
  Future<Either<Failure, List<MasterByAnyComponent>>> findByAnyComponent(
          List<int> productIds) =>
      repository.findByAnyComponent(productIds);

  /// M5
  Future<Either<Failure, MasterProduct>> createMaster(
          MasterProductRequest request) =>
      repository.createMaster(request);

  /// M6
  Future<Either<Failure, MasterProduct>> updateMaster(
          int id, MasterProductUpdateRequest request) =>
      repository.updateMaster(id, request);

  /// M7
  Future<Either<Failure, MasterProduct>> updateComposition(
          int id, MasterCompositionRequest request) =>
      repository.updateComposition(id, request);

  /// M8
  Future<Either<Failure, Unit>> deleteMaster(int id) =>
      repository.deleteMaster(id);

  /// M9
  Future<Either<Failure, MasterOption>> addOption(
          int id, MasterOptionRequest request) =>
      repository.addOption(id, request);

  /// M10
  Future<Either<Failure, MasterOption>> updateOption(
          int id, int optionId, MasterOptionRequest request) =>
      repository.updateOption(id, optionId, request);

  /// M11
  Future<Either<Failure, Unit>> deleteOption(int id, int optionId) =>
      repository.deleteOption(id, optionId);

  /// M12
  Future<Either<Failure, ListingMatrix>> getMatrix(int id) =>
      repository.getMatrix(id);

  /// M13
  Future<Either<Failure, MasterChannelOptions>> getChannelOptions(int id) =>
      repository.getChannelOptions(id);

  /// M14
  Future<Either<Failure, MasterCategory?>> getMasterCategory(int id) =>
      repository.getMasterCategory(id);

  /// M15
  Future<Either<Failure, MasterCategory?>> setMasterCategory(
          int id, int categoryId) =>
      repository.setMasterCategory(id, categoryId);

  /// FEATURE_2610_12 / D48: the master's own platform categories (「개별 지정」).
  Future<Either<Failure, List<CategoryMapping>>> getMasterPlatformCategories(
          int id) =>
      repository.getMasterPlatformCategories(id);

  /// M17
  Future<Either<Failure, CategoryMeta>> getCategoryMeta(
          int id, String platform) =>
      repository.getCategoryMeta(id, platform);

  /// M18 — FEATURE_2610_12 / D45: [platformCategoryCode] = a 「개별 지정」 code.
  Future<Either<Failure, CategoryMetaSchema>> getCategorySchema(
          int categoryId, String platform, {String? platformCategoryCode}) =>
      repository.getCategorySchema(categoryId, platform,
          platformCategoryCode: platformCategoryCode);

  /// M19
  Future<Either<Failure, Unit>> setCategoryAttributes(
          int id, CategoryAttributesRequest request) =>
      repository.setCategoryAttributes(id, request);

  /// M20
  Future<Either<Failure, MasterProduct>> updateMasterTags(
          int id, List<String> tags) =>
      repository.updateMasterTags(id, tags);

  /// M21
  Future<Either<Failure, Unit>> updateRegistrationNameSuffix(int id,
          {required bool? enabled, required String? suffix}) =>
      repository.updateRegistrationNameSuffix(id,
          enabled: enabled, suffix: suffix);

  /// M22
  Future<Either<Failure, MasterProduct>> updateMasterShippingOverride(
          int id, Map<String, String> override) =>
      repository.updateMasterShippingOverride(id, override);

  /// M23
  Future<Either<Failure, ShippingForceApplyResult>>
      applyShippingOverrideToChannels(int id, List<int> listingIds) =>
          repository.applyShippingOverrideToChannels(id, listingIds);

  /// L1
  Future<Either<Failure, ChannelAddResult>> addChannel(int masterId,
          {required int sellerId, required String platform}) =>
      repository.addChannel(masterId, sellerId: sellerId, platform: platform);

  /// L2
  Future<Either<Failure, BatchChannelAddResult>> addChannelsBatch(
          int masterId, List<ChannelTarget> targets) =>
      repository.addChannelsBatch(masterId, targets);

  /// L3
  Future<Either<Failure, ListingRegisterResult>> registerListing(
          int listingId) =>
      repository.registerListing(listingId);

  /// L4
  Future<Either<Failure, ListingRegisterResult>> requestListingUpdate(
          int listingId,
          {ListingUpdateSelection? selection}) =>
      repository.requestListingUpdate(listingId, selection: selection);

  /// L4b
  // ignore: lines_longer_than_80_chars
  Future<Either<Failure, ListingUpdatePreview>> getUpdatePreview(int listingId) =>
      repository.getUpdatePreview(listingId);

  /// L5
  Future<Either<Failure, ListingStatusResult>> fetchListingStatus(
          int listingId) =>
      repository.fetchListingStatus(listingId);

  /// L6
  Future<Either<Failure, GeneratedProduct>> getGenerated(int listingId) =>
      repository.getGenerated(listingId);

  /// L7
  Future<Either<Failure, GeneratedProduct>> regenerate(int listingId) =>
      repository.regenerate(listingId);

  /// L8
  Future<Either<Failure, GeneratedProduct>> overrideListingThumbnail(
          int listingId, File file) =>
      repository.overrideListingThumbnail(listingId, file);

  /// L9
  Future<Either<Failure, GeneratedProduct>> clearListingThumbnail(
          int listingId) =>
      repository.clearListingThumbnail(listingId);

  /// L10
  Future<Either<Failure, GeneratedProduct>> updateListingFieldValues(
          int listingId, Map<String, String> fieldValues) =>
      repository.updateListingFieldValues(listingId, fieldValues);

  /// L11
  Future<Either<Failure, Unit>> updateDisplayName(int listingId, String name) =>
      repository.updateDisplayName(listingId, name);

  /// FEATURE_2611_11 / D5: null clears the stored 「등록상품명」.
  Future<Either<Failure, Unit>> updateRegistrationName(
          int listingId, String? registrationName) =>
      repository.updateRegistrationName(listingId, registrationName);

  /// FEATURE_2611_11 / D9 · D11: 「마켓 기준으로 맞추기」.
  Future<Either<Failure, MarketSyncResult>> syncFromMarket(int listingId) =>
      repository.syncFromMarket(listingId);

  /// L12
  Future<Either<Failure, GeneratedProduct>> updateListingTags(
          int listingId, List<String> tags) =>
      repository.updateListingTags(listingId, tags);

  /// L13
  Future<Either<Failure, GeneratedProduct>> updateListingShippingOverride(
          int listingId, Map<String, String> override) =>
      repository.updateListingShippingOverride(listingId, override);

  /// L14
  Future<Either<Failure, ShippingSettings>> getInheritedShipping(
          int listingId) =>
      repository.getInheritedShipping(listingId);

  /// L15
  Future<Either<Failure, PropagateResult>> propagate(int masterId) =>
      repository.propagate(masterId);

  /// L16
  Future<Either<Failure, ChannelSyncPreview>> getChannelSyncPreview(
          int masterId) =>
      repository.getChannelSyncPreview(masterId);

  /// L17
  Future<Either<Failure, String>> previewDetail(int listingId,
          {int? templateId}) =>
      repository.previewDetail(listingId, templateId: templateId);

  /// L18
  Future<Either<Failure, GeneratedProduct>> overrideDetailHtml(
          int listingId, String html) =>
      repository.overrideDetailHtml(listingId, html);

  /// L19
  Future<Either<Failure, GeneratedProduct>> clearDetailHtml(int listingId) =>
      repository.clearDetailHtml(listingId);

  /// L20
  Future<Either<Failure, DetailTemplate>> getResolvedDetailTemplate(
          int listingId) =>
      repository.getResolvedDetailTemplate(listingId);

  /// L21
  Future<Either<Failure, GeneratedProduct>> updateDetailTemplate(
          int listingId, int? templateId) =>
      repository.updateDetailTemplate(listingId, templateId);

  /// L22
  Future<Either<Failure, ListingOptions>> getListingOptions(int listingId) =>
      repository.getListingOptions(listingId);

  /// L23
  Future<Either<Failure, ListingOptions>> setActiveOptions(
          int listingId, List<int> activeOptionIds) =>
      repository.setActiveOptions(listingId, activeOptionIds);

  /// L24
  Future<Either<Failure, ChannelStockUpdateResult>> setOptionStocks(
          int listingId, List<OptionStockChange> stocks) =>
      repository.setOptionStocks(listingId, stocks);

  /// L25
  Future<Either<Failure, ChannelPriceUpdateResult>> setOptionPrices(
          int listingId, List<OptionPriceChange> prices) =>
      repository.setOptionPrices(listingId, prices);

  /// L26
  Future<Either<Failure, ListingOptions>> setOptionNames(
          int listingId, List<OptionNameChange> names) =>
      repository.setOptionNames(listingId, names);

  /// L27
  Future<Either<Failure, ApplyOptionNamesResult>> applyMasterOptionNames(
          int masterId) =>
      repository.applyMasterOptionNames(masterId);

  /// L28
  Future<Either<Failure, ChannelApplyOptionNamesResult>>
      applyMasterOptionNamesToListing(int listingId) =>
          repository.applyMasterOptionNamesToListing(listingId);

  /// L29
  Future<Either<Failure, ImportPreview>> importPreview(int masterId,
          {required int sellerId,
          required String platform,
          required String platformProductId}) =>
      repository.importPreview(masterId,
          sellerId: sellerId,
          platform: platform,
          platformProductId: platformProductId);

  /// L30
  Future<Either<Failure, ChannelAddResult>> importListing(int masterId,
          {required int sellerId,
          required String platform,
          required String platformProductId,
          required List<ImportOptionSpec> options}) =>
      repository.importListing(masterId,
          sellerId: sellerId,
          platform: platform,
          platformProductId: platformProductId,
          options: options);

  /// L31
  Future<Either<Failure, List<DetachedListing>>> findDetachedListings(
          int masterId,
          {required int sellerId,
          required String platform,
          String? keyword}) =>
      repository.findDetachedListings(masterId,
          sellerId: sellerId, platform: platform, keyword: keyword);

  /// L32
  Future<Either<Failure, List<MarketOption>>> getMarketOptions(int listingId) =>
      repository.getMarketOptions(listingId);

  /// L33
  Future<Either<Failure, ListingStatusOption>> linkMarketOption(
          int listingId, int optionId, String vendorItemId) =>
      repository.linkMarketOption(listingId, optionId, vendorItemId);

  /// L34
  Future<Either<Failure, Unit>> unlinkChannel(int masterId, int listingId) =>
      repository.unlinkChannel(masterId, listingId);

  /// L35
  Future<Either<Failure, Unit>> deleteDraftChannel(
          int masterId, int listingId) =>
      repository.deleteDraftChannel(masterId, listingId);

  /// L36
  Future<Either<Failure, Unit>> setCategorySource(int listingId,
          {required bool useMasterCategory}) =>
      repository.setCategorySource(listingId,
          useMasterCategory: useMasterCategory);

  /// L37
  Future<Either<Failure, MasterFromChannelPreview>> masterFromChannelPreview(
          {required int sellerId,
          required String platform,
          required String platformProductId}) =>
      repository.masterFromChannelPreview(
          sellerId: sellerId,
          platform: platform,
          platformProductId: platformProductId);

  /// S1
  Future<Either<Failure, List<DetailTemplate>>> listDetailTemplates() =>
      repository.listDetailTemplates();

  /// S2
  Future<Either<Failure, MasterPoolImage>> uploadPoolImage(
          int masterId, File file) =>
      repository.uploadPoolImage(masterId, file);

  /// S3
  Future<Either<Failure, List<MasterPoolImage>>> listPoolImages(int masterId) =>
      repository.listPoolImages(masterId);

  /// S4
  Future<Either<Failure, Unit>> deletePoolImage(int masterId, int imageId) =>
      repository.deletePoolImage(masterId, imageId);

  /// S5
  Future<Either<Failure, List<MasterPoolImage>>> setZoneImages(
          int masterId, String zoneId, List<int> imageIds) =>
      repository.setZoneImages(masterId, zoneId, imageIds);

  /// S6
  Future<Either<Failure, Unit>> setSourceImage(int masterId, int? imageId) =>
      repository.setSourceImage(masterId, imageId);

  /// S7
  Future<Either<Failure, List<MasterPoolImage>>> importProductImages(
          int masterId, List<int> productImageIds) =>
      repository.importProductImages(masterId, productImageIds);

  /// S8
  Future<Either<Failure, List<ProductGalleryImage>>> listProductImages(
          int productId) =>
      repository.listProductImages(productId);

  /// S9
  Future<Either<Failure, List<StandardCategory>>> getStandardCategories() =>
      repository.getStandardCategories();

  /// S10
  Future<Either<Failure, StandardCategory>> getStandardCategory(int id) =>
      repository.getStandardCategory(id);

  /// S11
  Future<Either<Failure, List<CategoryTreeNode>>> browseCategoryTree(
          {int? parentId}) =>
      repository.browseCategoryTree(parentId: parentId);

  /// S12
  Future<Either<Failure, List<CategoryMapping>>> getCategoryMappings(
          int categoryId) =>
      repository.getCategoryMappings(categoryId);

  /// S13
  Future<Either<Failure, List<ThumbnailTemplateSummary>>>
      listThumbnailTemplates() => repository.listThumbnailTemplates();

  /// S14
  Future<Either<Failure, List<DetailImageGroup>>> listDetailImageGroups() =>
      repository.listDetailImageGroups();

  /// S15
  Future<Either<Failure, List<MasterBox>>> getPurchasedBoxes() =>
      repository.getPurchasedBoxes();

  /// S16
  Future<Either<Failure, List<OutboundPlace>>> listOutboundPlaces(
          int accountId) =>
      repository.listOutboundPlaces(accountId);

  /// S17
  Future<Either<Failure, List<ReturnCenter>>> listReturnCenters(
          int accountId) =>
      repository.listReturnCenters(accountId);

  /// S18
  Future<Either<Failure, ShippingSettings>> getShippingConfig(int accountId) =>
      repository.getShippingConfig(accountId);

  /// S19
  Future<Either<Failure, ShippingSettings>> upsertShippingConfig(
          int accountId, ShippingSettings settings) =>
      repository.upsertShippingConfig(accountId, settings);

  /// L38 — FEATURE_2610_13 / D104.
  Future<Either<Failure, Map<String, String>>> getInheritedElevenstShipping(
          int listingId) =>
      repository.getInheritedElevenstShipping(listingId);

  /// S20 — FEATURE_2610_13 / D84.
  Future<Either<Failure, Map<String, String>>> getElevenstShippingConfig(
          int accountId) =>
      repository.getElevenstShippingConfig(accountId);

  /// S21 — Right = the D120 failed count.
  Future<Either<Failure, int>> upsertElevenstShippingConfig(
          int accountId, Map<String, String> settings) =>
      repository.upsertElevenstShippingConfig(accountId, settings);

  /// S22 — FEATURE_2610_13 / D98.
  Future<Either<Failure, List<AccountPlatform>>> listAccountPlatforms() =>
      repository.listAccountPlatforms();

  /// M24 — FEATURE_2610_13 / D97.
  Future<Either<Failure, ElevenstNotification>> previewElevenstNotice(
          String group, Map<String, String> notices) =>
      repository.previewElevenstNotice(group, notices);

  /// L39 — FEATURE_2610_26 / D36.
  Future<Either<Failure, Map<String, String>>> getInheritedEsmShipping(
          int listingId) =>
      repository.getInheritedEsmShipping(listingId);

  /// S23 — FEATURE_2610_26 / D36.
  Future<Either<Failure, Map<String, String>>> getEsmShippingConfig(
          int accountId) =>
      repository.getEsmShippingConfig(accountId);

  /// S24 — Right = the D65 failed count.
  Future<Either<Failure, int>> upsertEsmShippingConfig(
          int accountId, Map<String, String> settings) =>
      repository.upsertEsmShippingConfig(accountId, settings);

  /// S25 — FEATURE_2610_26 / D37.
  Future<Either<Failure, List<EsmChoice>>> listEsmBundlePolicies(
          int accountId, String placeNo) =>
      repository.listEsmBundlePolicies(accountId, placeNo);

  /// S26 — FEATURE_2610_26 / D37 · D68.
  Future<Either<Failure, List<EsmChoice>>> listEsmDispatchPolicies(
          int accountId) =>
      repository.listEsmDispatchPolicies(accountId);

  /// S27 — FEATURE_2610_26 / D37.
  Future<Either<Failure, List<EsmChoice>>> listEsmDeliveryCompanies(
          int accountId) =>
      repository.listEsmDeliveryCompanies(accountId);

  /// M25 — FEATURE_2610_26 / D56.
  Future<Either<Failure, EsmNotification>> previewEsmNotice(
          String group, Map<String, String> notices) =>
      repository.previewEsmNotice(group, notices);

  /// FEATURE_2610_24 / D42.
  Future<Either<Failure, Map<String, String>>> getInheritedLotteonShipping(
          int listingId) =>
      repository.getInheritedLotteonShipping(listingId);

  /// FEATURE_2610_24 / D42.
  Future<Either<Failure, Map<String, String>>> getLotteonShippingConfig(
          int accountId) =>
      repository.getLotteonShippingConfig(accountId);

  /// FEATURE_2610_24 / D65 · D66 — Right = the failed re-price count.
  Future<Either<Failure, int>> upsertLotteonShippingConfig(
          int accountId, Map<String, String> settings) =>
      repository.upsertLotteonShippingConfig(accountId, settings);

  /// FEATURE_2610_24 / D43.
  Future<Either<Failure, List<LotteonChoice>>> listLotteonFeePolicies(
          int accountId) =>
      repository.listLotteonFeePolicies(accountId);

  /// FEATURE_2610_24 / D56.
  Future<Either<Failure, LotteonNotification>> previewLotteonNotice(
          String group, Map<String, String> notices) =>
      repository.previewLotteonNotice(group, notices);

  /// L40 — FEATURE_2610_27 / D1 · D10.
  Future<Either<Failure, ListingMargins>> getListingMargins(int listingId) =>
      repository.getListingMargins(listingId);

  /// L41 — FEATURE_2610_27 / D6 · D20 · FEATURE_2610_28 / D20 · D21.
  Future<Either<Failure, SiteMargin>> previewMargin(int listingId, int optionId,
          {required num price, required String site}) =>
      repository.previewMargin(listingId, optionId, price: price, site: site);

  /// L42 — FEATURE_2610_38 / D2 · D9.
  Future<Either<Failure, MasterApprovalRefreshResult>> fetchMasterStatus(
          int masterId, List<int> listingIds) =>
      repository.fetchMasterStatus(masterId, listingIds);

  /// L43
  Future<Either<Failure, Unit>> useMasterValues(int listingId, String group) =>
      repository.useMasterValues(listingId, group);

  /// S28 — FEATURE_2610_34 / D20.
  Future<Either<Failure, Unit>> clearGrandTotalOmitted(String code) =>
      repository.clearGrandTotalOmitted(code);

  /// FEATURE_2612_03 E1
  Future<Either<Failure, List<MasterStockResult>>> soldOut(
          List<int> masterIds) =>
      repository.soldOut(masterIds);

  /// FEATURE_2612_13 E1P
  Future<Either<Failure, SoldOutPreview>> soldOutPreview(
          List<int> masterIds) =>
      repository.soldOutPreview(masterIds);

  /// FEATURE_2612_03 E2 · FEATURE_2612_13 D67
  Future<Either<Failure, List<MasterStockResult>>> releaseSoldOut(
          List<int> masterIds,
          {required bool reviveChannelPauses}) =>
      repository.releaseSoldOut(masterIds,
          reviveChannelPauses: reviveChannelPauses);

  /// FEATURE_2612_13 E2P
  Future<Either<Failure, ReleasePreview>> releasePreview(
          List<int> masterIds) =>
      repository.releasePreview(masterIds);

  /// FEATURE_2612_17 / D3
  Future<Either<Failure, List<MasterStockResult>>> stopSale(
          List<int> masterIds) =>
      repository.stopSale(masterIds);

  /// FEATURE_2612_17 / D5
  Future<Either<Failure, List<MasterStockResult>>> resumeSale(
          List<int> masterIds,
          {required bool reviveChannelPauses}) =>
      repository.resumeSale(masterIds,
          reviveChannelPauses: reviveChannelPauses);

  /// FEATURE_2612_03 E6 (FEATURE_2612_13: no body)
  Future<Either<Failure, MasterStockResult>> releaseChannelSoldOut(
          int id, int listingId) =>
      repository.releaseChannelSoldOut(id, listingId);

  /// FEATURE_2612_13 E7
  Future<Either<Failure, MasterStockResult>> pauseChannel(
          int id, int listingId) =>
      repository.pauseChannel(id, listingId);

  /// FEATURE_2612_13 E8
  Future<Either<Failure, ActualStockOnPreview>> actualStockOnPreview(
          List<int> productIds) =>
      repository.actualStockOnPreview(productIds);

  /// FEATURE_2612_13 E9
  Future<Either<Failure, List<MasterStockResult>>> turnOnActualStock(
          List<int> productIds,
          {required bool perSeller,
          required List<ActualStockCount> counts}) =>
      repository.turnOnActualStock(productIds,
          perSeller: perSeller, counts: counts);

  /// FEATURE_2612_13 E10
  Future<Either<Failure, ActualStockOffPreview>> actualStockOffPreview(
          List<int> productIds) =>
      repository.actualStockOffPreview(productIds);

  /// FEATURE_2612_13 E11
  Future<Either<Failure, List<MasterStockResult>>> turnOffActualStock(
          List<int> productIds,
          {required bool reviveChannelPauses,
          int? releaseMasterId,
          MasterStockState? releaseMasterState}) =>
      repository.turnOffActualStock(productIds,
          releaseMasterId: releaseMasterId,
          reviveChannelPauses: reviveChannelPauses,
          releaseMasterState: releaseMasterState);

  /// FEATURE_2612_13 E12
  Future<Either<Failure, ProductActualStock>> getProductActualStock(
          int productId) =>
      repository.getProductActualStock(productId);

  /// FEATURE_2612_13 E13
  Future<Either<Failure, List<MasterStockResult>>> changeActualStockMethod(
          int productId,
          {required bool perSeller}) =>
      repository.changeActualStockMethod(productId, perSeller: perSeller);

  /// FEATURE_2612_13 E14
  Future<Either<Failure, List<MasterStockResult>>> clearSalePauses(
          List<int> listingOptionIds) =>
      repository.clearSalePauses(listingOptionIds);

  /// FEATURE_2612_13 / D66 — typed lines of a raw `pausedOptions` list.
  Future<Either<Failure, List<PausedOptionView>>> pausedOptionsFromRaw(
          List<Object?> raw) =>
      repository.pausedOptionsFromRaw(raw);

  /// FEATURE_2612_04 R4
  Future<Either<Failure, MasterStockStateCounts>> getStockStateCounts(
          {String? search}) =>
      repository.getStockStateCounts(search: search);
}

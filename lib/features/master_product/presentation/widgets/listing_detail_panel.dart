import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/listing_registration.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/usecases/master_product_usecase.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/logic/master_format.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/utils/failure_text.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/widgets/copy_id_button.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/widgets/listing_margin.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/widgets/market_option_link_sheet.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/widgets/tag_chips_input.dart';
import 'package:flutter_oklyn_mobile/shared/themes/app_colors.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/info_bubble_icon.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';

const String _channelOnlyReason = '마스터 옵션이 없는 채널 전용 옵션입니다';
const String _optionLinkUnknownReason =
    '채널별 옵션을 불러오지 못해 연결된 마스터 옵션을 알 수 없습니다';
/// FEATURE_2610_13 / D128 · D130, FEATURE_2610_26 / D41 and FEATURE_2610_24 /
/// D32: platforms whose [마켓 옵션 연결] is disabled, and why.
const Map<String, String> _optionLinkUnsupportedReasons = {
  'ELEVENST': '11번가 옵션 연결은 아직 지원하지 않습니다',
  'ESM': 'G마켓 · 옥션 옵션 연결은 아직 지원하지 않습니다',
  'LOTTEON': '롯데ON 옵션 연결은 아직 지원하지 않습니다',
};
const String _optionIdPendingHint = '승인 후 부여';

// Tag texts (FEATURE_2612_18 / D6 · D7 · D10 · D11 · D13 · D15 · D16).
const String _tagLoadingText =
    '태그 확인 중';
const String _tagUnreadText =
    '태그를 읽지 못했습니다';
const String _tagNotAcceptedSummary =
    '태그 안 받는 마켓';
const String _tagNotAcceptedNotice =
    '이 마켓은 검색 태그를 받지 않습니다.';
const String _tagLockedSummary =
    '태그는 판매자센터에서 관리';
const String _tagLockedNotice =
    '롯데ON은 처음 올릴 때만 태그를 보냅니다. 올린 뒤에는 판매자센터에서 고쳐 주세요.';
const String _tagEditHint =
    '마스터 태그는 자동으로 함께 보냅니다. 이 상품에만 더할 태그를 넣으세요.';
const String _tagMarketNote =
    '마스터 태그는 붙지 않습니다.';
const String _tagMarketEditHint =
    '마켓에서 가져온 태그를 고칩니다. 마스터 태그는 붙지 않습니다.';

/// What the tag block shows (FEATURE_2612_18 / D20).
enum _TagKind { loading, unread, notAccepted, locked, market, merged }

/// Why an option already on the market cannot be switched off (approved
/// market options are never physically deleted — the backend answers 400).
const String kMarketOptionLockReason = '마켓에 등록된 옵션은 뺄 수 없습니다.';

/// Web `formatWon` — shared by the listing row and the option picker sheet.
String formatWon(num v) => '${koNumber(v)}원';

/// Web `formatSitePrices` — one option's price text (FEATURE_2610_26 / D48
/// M20): 「G {G마켓 price} · 옥션 {옥션 price}」 on a Gmarket · Auction (ESM) option
/// ([auctionSellingPrice] != null), otherwise `formatWon(sellingPrice)`.
String formatSitePrices(num sellingPrice, num? auctionSellingPrice) =>
    auctionSellingPrice == null
        ? formatWon(sellingPrice)
        : 'G ${formatWon(sellingPrice)} · 옥션 ${formatWon(auctionSellingPrice)}';

/// Screen shape of one listing option — merges `generated[].optionPrices`
/// (active · market lock · price · stock) with `channel-options` (option ID ·
/// linked master option) — web `ListingOptionView`.
class ListingOptionView {
  final int optionId;
  final String name;
  final num sellingPrice;

  /// FEATURE_2610_26 / D50: the Auction price of an ESM option ([sellingPrice]
  /// = Gmarket); null elsewhere.
  final num? auctionSellingPrice;

  /// A price set by a person, not the auto price (2609_19).
  final bool priceManual;

  /// Effective stock = channel value ?? master cap.
  final int stock;

  /// No channel value — follows the master value (grey).
  final bool stockInherited;
  final bool active;

  /// On the market and active → cannot be switched off (87).
  final bool lockedOff;
  final String? platformOptionId;

  /// `null` with [masterOptionKnown] = channel-only option.
  final int? masterOptionId;

  /// `false` = web `masterOptionId === undefined` (channel options not
  /// loaded / failed → the link is unknown).
  final bool masterOptionKnown;

  const ListingOptionView({
    required this.optionId,
    required this.name,
    required this.sellingPrice,
    required this.priceManual,
    required this.stock,
    required this.stockInherited,
    required this.active,
    required this.lockedOff,
    required this.platformOptionId,
    required this.masterOptionId,
    required this.masterOptionKnown,
    this.auctionSellingPrice,
  });
}

/// Body shown when a listing row is expanded — display name · option cards ·
/// (folded once more) tags / image / detail page — FEATURE_2609_80 / 08.
///
/// **File**: lib/features/master_product/presentation/widgets/listing_detail_panel.dart
/// **Web original**: `master-products/[id]/components/ListingDetailPanel.tsx` @09208a0
///
/// - Display name: [수정] toggles view ↔ edit (blank cannot be saved). Local
///   save only — the market gets it on [수정 요청].
/// - Registration name (FEATURE_2611_11 / D5 · D19 · D24): [수정] stores a
///   name, [자동 이름으로 되돌리기] clears it (「자동」 = automatic name). Not
///   drawn on an 11st or ESM listing. [마켓 기준으로 맞추기] (on market only)
///   takes the names · thumbnail · detail from the market (D9 · D11 · D35).
/// - Option cards: the **only** place that shows option · price · stock. No
///   active checkbox (2609_77/D57) — unused options are dimmed with `(미사용)`.
///   [수정] sends to the master option editor (does not edit here). An empty
///   option ID on a market listing shows [마켓 옵션 연결] — disabled with an ⓘ
///   reason on an 11st or ESM listing (FEATURE_2610_13 / D128 · D130 ·
///   FEATURE_2610_26 / D41).
/// - Tags (FEATURE_2612_18 / D3 · D20): the fold line counts the tags the
///   market gets; unfolded = master tags · channel tags ([수정]) · tags to send
///   · tags cut by the limit. All values come from the server ([gen]) — never
///   merged or cut here.
/// - Margin (FEATURE_2610_27 / D1 · D7 · D10 · D11): a 「마진:」 line on every
///   option card. Asked once when this panel opens and again whenever a save
///   changes a price — never from the market (D13). Tapping it (「▸」 closed ·
///   「▾」 open) opens the breakdown under the margin — one formula per site
///   (FEATURE_2610_28 / D4 · D8 · D9).
///
/// Every save is reflected through the parent reload ([onSaved]).
class ListingDetailPanel extends StatefulWidget {
  final int listingId;
  final String name;
  final String registrationName;

  /// FEATURE_2611_11 / D24: true = [registrationName] is the automatic name.
  final bool registrationNameAuto;

  /// Server values of this listing; null = still loading or failed.
  final GeneratedProduct? gen;

  /// `false` = still loading.
  final bool genLoaded;

  /// The listing sends the tags taken from the market (no master tags).
  final bool usesMarketTags;

  /// The listing is on a market (has a product ID) (2609_74/D13).
  final bool onMarket;

  /// The listing's platform — `'ELEVENST'`, `'ESM'` and `'LOTTEON'` disable
  /// [마켓 옵션 연결] and show the reason in an ⓘ next to it (FEATURE_2610_13 /
  /// D128 · D130 · FEATURE_2610_26 / D41 · FEATURE_2610_24 / D32).
  final String platform;
  final List<ListingOptionView> options;

  /// Options still loading — distinguishes a spinner from "옵션 없음".
  final bool optionsLoading;
  final ValueChanged<int> onEditMasterOption;
  final VoidCallback onSaved;

  /// Thumbnail / detail preview drawn by the parent (inside the folded part).
  final Widget thumbnail;
  final Widget detailThumb;

  const ListingDetailPanel({
    required this.listingId,
    required this.name,
    required this.registrationName,
    required this.registrationNameAuto,
    required this.gen,
    required this.genLoaded,
    required this.usesMarketTags,
    required this.onMarket,
    required this.platform,
    required this.options,
    required this.optionsLoading,
    required this.onEditMasterOption,
    required this.onSaved,
    required this.thumbnail,
    required this.detailThumb,
    super.key,
  });

  @override
  State<ListingDetailPanel> createState() => _ListingDetailPanelState();
}

class _ListingDetailPanelState extends State<ListingDetailPanel> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();
  final TextEditingController _nameController = TextEditingController();

  // Display name
  bool _isEditingName = false;
  String _nameDraft = '';
  bool _savingName = false;
  String _nameError = '';

  // Registration name (FEATURE_2611_11 / D5)
  final TextEditingController _regNameController = TextEditingController();
  bool _isEditingRegName = false;
  String _regNameDraft = '';
  bool _savingRegName = false;
  String _regNameError = '';

  // 「마켓 기준으로 맞추기」 (FEATURE_2611_11 / D9 · D11 · D35)
  bool _syncing = false;
  String _syncError = '';

  // Channel raw tags
  bool _isEditingTags = false;
  List<String> _tagsDraft = [];
  bool _savingTags = false;
  String _tagsError = '';

  bool _extrasOpen = false;

  // FEATURE_2610_27: margins by option id (null = not loaded yet), the load
  // error and the options whose breakdown is open.
  Map<int, OptionMargin>? _margins;
  String _marginsError = '';
  Set<int> _openMargins = {};

  @override
  void initState() {
    super.initState();
    _nameDraft = widget.name;
    unawaited(_loadMargins());
  }

  /// A save reloads the options with new prices → this key changes → the
  /// margins are asked again.
  static String _priceKey(List<ListingOptionView> options) => options
      .map((o) => '${o.optionId}:${o.sellingPrice}:${o.auctionSellingPrice}')
      .join('|');

  @override
  void didUpdateWidget(covariant ListingDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listingId != widget.listingId ||
        _priceKey(oldWidget.options) != _priceKey(widget.options)) {
      unawaited(_loadMargins());
    }
  }

  Future<void> _loadMargins() async {
    final res = await _useCase.getListingMargins(widget.listingId);
    if (!mounted) {
      return;
    }
    setState(() {
      res.fold(
        (failure) =>
            _marginsError = failureText(failure, '마진을 불러오지 못했습니다.'),
        (margins) {
          _marginsError = '';
          _margins = {for (final m in margins.options) m.optionId: m};
        },
      );
    });
  }

  void _toggleMargin(int optionId) => setState(() {
        final next = {..._openMargins};
        if (!next.remove(optionId)) {
          next.add(optionId);
        }
        _openMargins = next;
      });

  @override
  void dispose() {
    _nameController.dispose();
    _regNameController.dispose();
    super.dispose();
  }

  String get _trimmedName => _nameDraft.trim();

  void _startEditName() => setState(() {
        _nameDraft = widget.name;
        _nameController.text = widget.name;
        _nameError = '';
        _isEditingName = true;
      });

  Future<void> _saveName() async {
    if (_trimmedName.isEmpty) {
      return;
    }
    setState(() {
      _savingName = true;
      _nameError = '';
    });
    final res = await _useCase.updateDisplayName(widget.listingId, _trimmedName);
    if (!mounted) {
      return;
    }
    res.fold(
      (_) => setState(() {
        _nameError = '노출상품명 저장에 실패했습니다.';
        _savingName = false;
      }),
      (_) {
        setState(() {
          _isEditingName = false;
          _savingName = false;
        });
        widget.onSaved();
      },
    );
  }

  /// Registration name is not drawn on 11st · ESM · LotteON listings (D19 ·
  /// FEATURE_2610_24 / D53).
  bool get _showRegName =>
      widget.platform != 'ELEVENST' &&
      widget.platform != 'ESM' &&
      widget.platform != 'LOTTEON';

  String get _trimmedRegName => _regNameDraft.trim();

  void _startEditRegName() => setState(() {
        _regNameDraft = widget.registrationName;
        _regNameController.text = widget.registrationName;
        _regNameError = '';
        _isEditingRegName = true;
      });

  /// [value] null = back to the automatic name.
  Future<void> _saveRegName(String? value) async {
    setState(() {
      _savingRegName = true;
      _regNameError = '';
    });
    final res = await _useCase.updateRegistrationName(widget.listingId, value);
    if (!mounted) {
      return;
    }
    res.fold(
      (_) => setState(() {
        _regNameError = '등록상품명 저장에 실패했습니다.';
        _savingRegName = false;
      }),
      (_) {
        setState(() {
          _isEditingRegName = false;
          _savingRegName = false;
        });
        widget.onSaved();
      },
    );
  }

  Future<void> _syncFromMarket() async {
    setState(() {
      _syncing = true;
      _syncError = '';
    });
    final res = await _useCase.syncFromMarket(widget.listingId);
    if (!mounted) {
      return;
    }
    res.fold(
      (failure) => setState(() {
        _syncError = failureText(failure, '마켓 기준으로 맞추지 못했습니다.');
        _syncing = false;
      }),
      (result) {
        setState(() => _syncing = false);
        // PLAN R24: onSaved() reloads the list and removes this panel, so the
        // success result is shown as a toast before calling it.
        showSuccessToast(context, '마켓 기준으로 맞췄습니다.');
        final notice = result.imageNotice;
        if (notice != null && notice.isNotEmpty) {
          showErrorToast(context, notice);
        }
        widget.onSaved();
      },
    );
  }

  void _startEditTags() => setState(() {
        _tagsDraft = widget.gen?.tags ?? const [];
        _tagsError = '';
        _isEditingTags = true;
      });

  Future<void> _saveTags() async {
    setState(() {
      _savingTags = true;
      _tagsError = '';
    });
    final res = await _useCase.updateListingTags(widget.listingId, _tagsDraft);
    if (!mounted) {
      return;
    }
    res.fold(
      (_) => setState(() {
        _tagsError = '태그 저장에 실패했습니다.';
        _savingTags = false;
      }),
      (_) {
        setState(() {
          _isEditingTags = false;
          _savingTags = false;
        });
        widget.onSaved();
      },
    );
  }

  Future<void> _openLink(ListingOptionView o) async {
    final linked = await showMarketOptionLinkSheet(
      context,
      listingId: widget.listingId,
      optionId: o.optionId,
      optionName: o.name,
    );
    if (linked) {
      widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(48, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _nameRow(context),
          const SizedBox(height: 12),
          if (_showRegName) ...[
            _regNameRow(context),
            const SizedBox(height: 12),
          ],
          if (widget.onMarket) ...[
            _marketSyncRow(context),
            const SizedBox(height: 12),
          ],
          _optionsBox(context),
          const SizedBox(height: 12),
          _extras(context),
        ],
      ),
    );
  }

  Widget _nameRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const _FieldLabel('노출상품명'),
        if (_isEditingName) ...[
          TextField(
            controller: _nameController,
            enabled: !_savingName,
            onChanged: (next) => setState(() => _nameDraft = next),
          ),
          OutlinedButton(
            onPressed:
                _savingName || _trimmedName.isEmpty ? null : _saveName,
            style: _smallOutlined(foreground: AppColors.infoForeground),
            child: _savingName ? const AppBusyLabel('저장 중') : const Text('저장'),
          ),
          OutlinedButton(
            onPressed: _savingName
                ? null
                : () => setState(() => _isEditingName = false),
            style: _smallOutlined(),
            child: const Text('취소'),
          ),
        ] else ...[
          Text(
            widget.name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          OutlinedButton(
            onPressed: _startEditName,
            style: _smallOutlined(),
            child: const Text('수정'),
          ),
        ],
        if (_nameError.isNotEmpty)
          Text(_nameError, style: TextStyle(fontSize: 12, color: scheme.error)),
      ],
    );
  }

  /// Registration name line (FEATURE_2611_11 / D5 · D24) — same shape as
  /// [_nameRow].
  Widget _regNameRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const _FieldLabel('등록상품명'),
        if (_isEditingRegName) ...[
          TextField(
            controller: _regNameController,
            enabled: !_savingRegName,
            onChanged: (next) => setState(() => _regNameDraft = next),
          ),
          OutlinedButton(
            onPressed: _savingRegName || _trimmedRegName.isEmpty
                ? null
                : () => _saveRegName(_trimmedRegName),
            style: _smallOutlined(foreground: AppColors.infoForeground),
            child:
                _savingRegName ? const AppBusyLabel('저장 중') : const Text('저장'),
          ),
          OutlinedButton(
            onPressed: _savingRegName
                ? null
                : () => setState(() => _isEditingRegName = false),
            style: _smallOutlined(),
            child: const Text('취소'),
          ),
        ] else ...[
          Text(
            widget.registrationName,
            style: const TextStyle(fontSize: 14),
          ),
          if (widget.registrationNameAuto)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '자동',
                style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
              ),
            ),
          OutlinedButton(
            onPressed: _savingRegName ? null : _startEditRegName,
            style: _smallOutlined(),
            child: const Text('수정'),
          ),
          if (!widget.registrationNameAuto)
            OutlinedButton(
              onPressed: _savingRegName ? null : () => _saveRegName(null),
              style: _smallOutlined(),
              child: _savingRegName
                  ? const AppBusyLabel('자동 이름으로 되돌리기')
                  : const Text('자동 이름으로 되돌리기'),
            ),
        ],
        if (_regNameError.isNotEmpty)
          Text(
            _regNameError,
            style: TextStyle(fontSize: 12, color: scheme.error),
          ),
      ],
    );
  }

  /// [마켓 기준으로 맞추기] line (FEATURE_2611_11 / D9 · D11 · D35) — no
  /// confirm dialog (PLAN R20).
  Widget _marketSyncRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton(
          onPressed: _syncing ? null : _syncFromMarket,
          style: _smallOutlined(),
          child: _syncing
              ? const AppBusyLabel('맞추는 중')
              : const Text('마켓 기준으로 맞추기'),
        ),
        if (_syncError.isNotEmpty)
          Text(_syncError, style: TextStyle(fontSize: 12, color: scheme.error)),
      ],
    );
  }

  Widget _optionsBox(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final options = widget.options;
    Widget content;
    if (widget.optionsLoading && options.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: AppBusyLabel('옵션 불러오는 중', size: 12),
      );
    } else if (options.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          '옵션 없음',
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final o in options) _optionCard(context, o),
        ],
      );
    }
    return content;
  }

  Widget _optionCard(BuildContext context, ListingOptionView o) {
    final scheme = Theme.of(context).colorScheme;
    final dim = o.active ? null : scheme.onSurfaceVariant;
    final labelStyle = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    final editReason = !o.masterOptionKnown
        ? _optionLinkUnknownReason
        : o.masterOptionId == null
            ? _channelOnlyReason
            : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: o.name),
                  if (!o.active)
                    const TextSpan(
                      text: ' (미사용)',
                      style: TextStyle(fontSize: 10),
                    ),
                ],
              ),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: dim,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('가격:', style: labelStyle),
                Text(
                  formatSitePrices(o.sellingPrice, o.auctionSellingPrice),
                  style: TextStyle(
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: dim,
                  ),
                ),
                // A person-set price marker (different rule from stock grey).
                if (o.priceManual)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warningSurface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '수동',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.warningForeground,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            _marginLine(context, o),
            const SizedBox(height: 2),
            Wrap(
              spacing: 4,
              children: [
                Text('재고:', style: labelStyle),
                Text(
                  '${o.stock}',
                  style: TextStyle(
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: o.active && !o.stockInherited
                        ? null
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('옵션 ID:', style: labelStyle),
                ..._optionIdCell(context, o),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: o.masterOptionId == null
                        ? null
                        : () => widget.onEditMasterOption(o.masterOptionId!),
                    style: _smallOutlined(),
                    child: const Text('수정'),
                  ),
                  if (editReason != null) InfoBubbleIcon(message: editReason),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// FEATURE_2610_27 / D11: 「마진:」 + the margin (tap = breakdown below it).
  Widget _marginLine(BuildContext context, ListingOptionView o) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    final margins = _margins;
    final m = margins?[o.optionId];
    final List<Widget> value;
    if (_marginsError.isNotEmpty) {
      value = [
        Text('–', style: labelStyle),
        InfoBubbleIcon(message: _marginsError, size: 14),
      ];
    } else if (margins == null) {
      value = const [
        SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ];
    } else if (m == null) {
      value = [Text('–', style: labelStyle)];
    } else {
      value = [
        InkWell(
          onTap: () => _toggleMargin(o.optionId),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(child: MarginSummary(margin: m)),
              const SizedBox(width: 4),
              Text(
                _openMargins.contains(o.optionId) ? '▾' : '▸',
                style: labelStyle,
              ),
            ],
          ),
        ),
      ];
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [Text('마진:', style: labelStyle), ...value],
        ),
        if (m != null && _openMargins.contains(o.optionId)) ...[
          const SizedBox(height: 4),
          MarginBreakdown(margin: m),
        ],
      ],
    );
  }

  List<Widget> _optionIdCell(BuildContext context, ListingOptionView o) {
    final scheme = Theme.of(context).colorScheme;
    final id = o.platformOptionId;
    // An option ID appears only after approval — no warning color.
    if (id != null && id.isNotEmpty) {
      return [
        Text(
          id,
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'monospace',
            fontFeatures: const [FontFeature.tabularFigures()],
            color: scheme.onSurfaceVariant,
          ),
        ),
        CopyIdButton(value: id),
      ];
    }
    if (widget.onMarket && o.masterOptionKnown) {
      // On a market but the option ID is empty → a person links it.
      // FEATURE_2610_13 / D128 · D130 · FEATURE_2610_26 / D41: on an 11st or
      // ESM listing the button stays visible but disabled, with the reason in
      // an ⓘ next to it.
      final unsupported = _optionLinkUnsupportedReasons[widget.platform];
      return [
        OutlinedButton(
          onPressed: unsupported != null ? null : () => _openLink(o),
          style: _smallOutlined(),
          child: const Text('마켓 옵션 연결'),
        ),
        if (unsupported != null)
          InfoBubbleIcon(message: unsupported, size: 14),
      ];
    }
    return [
      Text('–', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
      const InfoBubbleIcon(message: _optionIdPendingHint, size: 14),
    ];
  }

  Widget _extras(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _extrasOpen = !_extrasOpen),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _extrasOpen ? Icons.expand_more : Icons.chevron_right,
                size: 14,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '$_tagSummary · 이미지 · 상세페이지',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_extrasOpen)
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _tagsRow(context),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const _FieldLabel('이미지'),
                    widget.thumbnail,
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const _FieldLabel('상세페이지'),
                    widget.detailThumb,
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// The tag state — the first match wins (FEATURE_2612_18 / D20).
  _TagKind get _tagKind {
    final gen = widget.gen;
    if (!widget.genLoaded) {
      return _TagKind.loading;
    }
    if (gen == null || gen.sentTags == null) {
      return _TagKind.unread;
    }
    if (gen.tagLimit == 0) {
      return _TagKind.notAccepted;
    }
    if (gen.tagsLockedOnMarket) {
      return _TagKind.locked;
    }
    return widget.usesMarketTags ? _TagKind.market : _TagKind.merged;
  }

  /// Tag part of the fold line.
  String get _tagSummary => switch (_tagKind) {
        _TagKind.loading => _tagLoadingText,
        _TagKind.unread => _tagUnreadText,
        _TagKind.notAccepted => _tagNotAcceptedSummary,
        _TagKind.locked => _tagLockedSummary,
        _TagKind.market ||
        _TagKind.merged =>
          '태그 ${widget.gen?.sentTags?.length ?? 0}개',
      };

  Widget _tagEditor(BuildContext context, String hint) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TagChipsInput(
          tags: _tagsDraft,
          onChanged: (next) => setState(() => _tagsDraft = next),
          disabled: _savingTags,
        ),
        const SizedBox(height: 4),
        Text(
          hint,
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: _savingTags ? null : _saveTags,
              style: _smallOutlined(foreground: AppColors.infoForeground),
              child:
                  _savingTags ? const AppBusyLabel('저장 중') : const Text('저장'),
            ),
            OutlinedButton(
              onPressed: _savingTags
                  ? null
                  : () => setState(() => _isEditingTags = false),
              style: _smallOutlined(),
              child: const Text('취소'),
            ),
          ],
        ),
      ],
    );
  }

  /// One titled tag list. [editor] takes the place of the chips and [note].
  Widget _tagGroup(
    BuildContext context, {
    required String title,
    required List<String> tags,
    bool faded = false,
    Widget? action,
    String? note,
    Widget? editor,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final mutedStyle = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(title, style: mutedStyle),
            if (action != null) action,
          ],
        ),
        const SizedBox(height: 4),
        if (editor != null)
          editor
        else ...[
          if (tags.isEmpty)
            Text('없음', style: mutedStyle)
          else
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final tag in tags)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      tag,
                      style:
                          faded ? mutedStyle : const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          if (note != null) Text(note, style: mutedStyle),
        ],
      ],
    );
  }

  Widget _tagsRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kind = _tagKind;
    final notice = switch (kind) {
      _TagKind.loading => _tagLoadingText,
      _TagKind.unread => _tagUnreadText,
      _TagKind.notAccepted => _tagNotAcceptedNotice,
      _TagKind.locked => _tagLockedNotice,
      _TagKind.market || _TagKind.merged => null,
    };
    final isMarket = kind == _TagKind.market;
    final gen = widget.gen;
    final tags = gen?.tags ?? const <String>[];
    final masterTags = gen?.masterTags ?? const <String>[];
    final sentTags = gen?.sentTags ?? const <String>[];
    final cutTags = gen?.cutTags ?? const <String>[];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        const _FieldLabel('태그'),
        if (notice != null)
          Text(
            notice,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isMarket) ...[
                _tagGroup(
                  context,
                  title: '마스터 태그 ${masterTags.length}개',
                  tags: masterTags,
                ),
                const SizedBox(height: 8),
              ],
              _tagGroup(
                context,
                title: isMarket
                    ? '마켓에서 가져온 태그 ${tags.length}개'
                    : '채널 추가 ${tags.length}개',
                tags: tags,
                action: _isEditingTags
                    ? null
                    : OutlinedButton(
                        onPressed: _startEditTags,
                        style: _smallOutlined(),
                        child: const Text('수정'),
                      ),
                note: isMarket ? _tagMarketNote : null,
                editor: _isEditingTags
                    ? _tagEditor(
                        context,
                        isMarket ? _tagMarketEditHint : _tagEditHint,
                      )
                    : null,
              ),
              const SizedBox(height: 8),
              _tagGroup(
                context,
                title: '마켓에 보낼 태그 ${sentTags.length}개',
                tags: sentTags,
              ),
              if (cutTags.isNotEmpty) ...[
                const SizedBox(height: 8),
                _tagGroup(
                  context,
                  title: '개수 제한(${gen?.tagLimit ?? 0}개)으로 빠지는 태그 '
                      '${cutTags.length}개',
                  tags: cutTags,
                  faded: true,
                ),
              ],
              if (_tagsError.isNotEmpty)
                Text(
                  _tagsError,
                  style: TextStyle(fontSize: 12, color: scheme.error),
                ),
            ],
          ),
      ],
    );
  }
}

ButtonStyle _smallOutlined({Color? foreground}) => OutlinedButton.styleFrom(
      visualDensity: VisualDensity.compact,
      foregroundColor: foreground,
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
    );

/// Left label of a panel line (web `w-16 text-xs font-semibold text-gray-500`).
class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 64,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
}

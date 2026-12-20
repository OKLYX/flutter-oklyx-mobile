import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/listing_registration.dart';
import '../../domain/entities/master_product.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/master_tool_args.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/utils/failure_text.dart';
import 'package:flutter_oklyn_mobile/shared/themes/app_colors.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_confirm_dialog.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/scaffold_with_nav_bar.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_page_body.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_state_views.dart';

/// Per-channel (cell) option stock page (102/103) — FEATURE_2609_80 / 08.
///
/// **File**: lib/features/master_product/presentation/pages/channel_stock_page.dart
/// **Web original**: `master-products/[id]/components/ChannelStockModal.tsx` @09208a0
///
/// The master option stock is the default; this page lowers it for **this
/// channel only**.
/// - Blank = inherit (master value), `0` = sold out — two different values.
/// - The cap (`maxStock`) is the backend SSOT — never recomputed here.
/// - Save = one bulk PUT with the changed rows only. No change = close without
///   a request (the backend rejects an empty array with 400).
/// - Inactive options are hidden.
///
/// Result: `true` once something was saved (`null` = closed without saving).
/// FEATURE_2611_19 / D7 · D8: a Coupang, LotteON, 11st or ESM listing sends
/// the saved stock to the market right away and returns pushed / skipped /
/// failed — nothing skipped or failed closes the page, otherwise the lines
/// stay (a failed line = saved, the market refused).
/// ⚠️ `needsResync` (other platforms, not DRAFT) stays open with a notice
/// after saving.
/// FEATURE_2612_03: stockMode decides the row — alwaysStocked =
/// [판매중]/[품절] (legacy numbers keep the field); channel-only rows keep
/// the field. actual = state text only; [이 채널 일시 정지] = E7 ·
/// [이 채널 재개] = E6 (FEATURE_2612_13 / D68 · D75). alwaysStocked =
/// [이 채널 품절] (0 for every active row) · [품절 해제] = E6.
/// FEATURE_2612_04 / D7 · D18 · D23: one button — [품절 해제] when every
/// active row is 0 or the master is sold out, else [이 채널 품절]; 409 → D25.
/// FEATURE_2612_17 / D12: a stopped master hides the top button and shows
/// [kSaleStoppedMessage]; saving stock numbers stays allowed.
class ChannelStockPage extends StatefulWidget {
  final ChannelStockArgs args;

  const ChannelStockPage({required this.args, super.key});

  @override
  State<ChannelStockPage> createState() => _ChannelStockPageState();
}

class _ChannelStockPageState extends State<ChannelStockPage> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();
  // One controller per option id (R2).
  final Map<int, TextEditingController> _controllers = {};

  List<ListingOptionSummary> _rows = [];
  // Per-row input buffer. '' = inherit (sent as null).
  Map<int, String> _draft = {};
  bool _isLoading = true;
  bool _isSaving = false;
  String _error = '';
  String _notice = '';
  bool? _result;
  ChannelStockUpdateResult? _saveResult;
  // FEATURE_2612_03: 'SOLD_OUT' · 'RELEASE' · null.
  String? _stockBusy;
  MasterStockResult? _stockResult;
  // FEATURE_2612_04 / R12: refreshed by _load (args only seeds it).
  bool _masterSoldOut = false;
  // FEATURE_2612_17 / D12: refreshed by _load (args only seeds it).
  bool _saleStopped = false;

  @override
  void initState() {
    super.initState();
    _masterSoldOut = widget.args.masterSoldOut;
    _saleStopped = widget.args.saleStopped;
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant ChannelStockPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.args.listingId != widget.args.listingId) {
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(int optionId) =>
      _controllers.putIfAbsent(optionId, TextEditingController.new);

  // Hide inactive options and reseed the input buffer from the server values.
  // ⚠️ `0` (sold out) must stay `0`, never collapse into ''.
  void _applyOptions(List<ListingOptionSummary> options) {
    final visible = options.where((o) => o.active).toList();
    _rows = visible;
    _draft = {
      for (final o in visible) o.optionId: o.stockQuantity?.toString() ?? '',
    };
    for (final o in visible) {
      _controllerFor(o.optionId).text = _draft[o.optionId]!;
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    final optionsFuture = _useCase.getListingOptions(widget.args.listingId);
    final masterFuture = _useCase.getMaster(widget.args.masterId);
    final res = await optionsFuture;
    final masterRes = await masterFuture;
    if (!mounted) {
      return;
    }
    setState(() {
      res.fold(
        (_) => _error = '옵션 재고를 불러오지 못했습니다.',
        (listing) => _applyOptions(listing.options),
      );
      masterRes.fold(
        (_) {},
        (master) {
          _masterSoldOut =
              soldOutStateOf(master.options) == MasterSoldOutState.soldOut;
          _saleStopped = master.stockState == MasterStockState.stopped;
        },
      );
      _isLoading = false;
    });
  }

  void _close() => context.pop(_result);

  String _valueOf(int optionId) => _draft[optionId] ?? '';

  int? _numberOf(int optionId) => int.tryParse(_valueOf(optionId));

  // ⚠️ '' (inherit) and 0 (sold out) are compared as different values.
  bool _isDirty(ListingOptionSummary r) {
    final value = _valueOf(r.optionId);
    if (value == '') {
      return r.stockQuantity != null;
    }
    return _numberOf(r.optionId) != r.stockQuantity;
  }

  bool _isOver(ListingOptionSummary r) {
    final value = _valueOf(r.optionId);
    return value != '' && (_numberOf(r.optionId) ?? 0) > r.maxStock;
  }

  List<ListingOptionSummary> get _dirty => _rows.where(_isDirty).toList();

  bool get _invalid => _rows.any(_isOver);

  Future<void> _handleSave() async {
    final dirty = _dirty;
    if (dirty.isEmpty) {
      _close();
      return;
    }
    setState(() {
      _isSaving = true;
      _error = '';
      // Clear the previous lines — an old failure would read as new.
      _saveResult = null;
    });
    final res = await _useCase.setOptionStocks(
      widget.args.listingId,
      [
        for (final r in dirty)
          OptionStockChange(
            optionId: r.optionId,
            stockQuantity:
                _valueOf(r.optionId) == '' ? null : _numberOf(r.optionId),
          ),
      ],
    );
    if (!mounted) {
      return;
    }
    res.fold(
      // Surface the backend 400 text (over the cap, not in this listing …).
      (failure) => setState(() {
        _error = failureText(failure, '재고 저장에 실패했습니다.');
        _isSaving = false;
      }),
      (saved) {
        _result = true;
        // FEATURE_2611_19 / D7 · D8: a Coupang, LotteON, 11st or ESM listing
        // sends the saved stock right away (needsResync = false). For other
        // platforms needsResync keeps its old rule (not DRAFT) and the notice
        // asks for [수정 요청].
        if (saved.listing.needsResync == true) {
          setState(() {
            _notice = '등록된 셀입니다 — 마켓 반영은 [수정 요청]이 필요합니다.';
            _applyOptions(saved.listing.options);
            _isSaving = false;
          });
          return;
        }
        setState(() {
          _applyOptions(saved.listing.options);
          _saveResult = saved;
          _isSaving = false;
        });
        if (saved.failed.isEmpty && saved.skipped.isEmpty) {
          _close();
        }
      },
    );
  }

  // FEATURE_2612_03 / D4 · D38: [이 채널 품절] = the existing bulk PUT with
  // 0 for every active option of this listing. The page stays open.
  Future<void> _handleChannelSoldOut() async {
    setState(() {
      _stockBusy = 'SOLD_OUT';
      _error = '';
      _saveResult = null;
      _stockResult = null;
    });
    final res = await _useCase.setOptionStocks(
      widget.args.listingId,
      [
        for (final r in _rows)
          OptionStockChange(optionId: r.optionId, stockQuantity: 0),
      ],
    );
    if (!mounted) {
      return;
    }
    res.fold(
      (failure) => setState(() {
        _error = failureText(failure, '품절 처리에 실패했습니다.');
        _stockBusy = null;
      }),
      (saved) {
        _result = true;
        setState(() {
          _applyOptions(saved.listing.options);
          if (saved.listing.needsResync == true) {
            _notice = '등록된 셀입니다 — 마켓 반영은 [수정 요청]이 필요합니다.';
          } else {
            _saveResult = saved;
          }
          _stockBusy = null;
        });
      },
    );
  }

  // [품절 해제] · [이 채널 재개] — E6 (FEATURE_2612_13 / D52 · D68).
  Future<void> _handleRelease() async {
    await _runRelease();
  }

  // The only E6 call of this page.
  Future<void> _runRelease() async {
    setState(() {
      _stockBusy = 'RELEASE';
      _error = '';
      _stockResult = null;
    });
    final res = await _useCase.releaseChannelSoldOut(
      widget.args.masterId,
      widget.args.listingId,
    );
    if (!mounted) {
      return;
    }
    final failure = res.fold((f) => f, (_) => null);
    if (failure != null) {
      if (isStockStateChanged(failure)) {
        setState(() => _stockBusy = null);
        await _showStaleAlert(
            failureText(failure, kStockStateChangedMessage));
        return;
      }
      setState(() {
        _error = failureText(failure, '품절 해제에 실패했습니다.');
        _stockBusy = null;
      });
      return;
    }
    _result = true;
    setState(() {
      _stockResult = res.toNullable();
      _stockBusy = null;
    });
    await _load();
  }

  // FEATURE_2612_13 / D68: [이 채널 일시 정지] of an ACTUAL master = E7.
  Future<void> _handleChannelPause() async {
    setState(() {
      _stockBusy = 'SOLD_OUT';
      _error = '';
      _stockResult = null;
    });
    final res = await _useCase.pauseChannel(
      widget.args.masterId,
      widget.args.listingId,
    );
    if (!mounted) {
      return;
    }
    final failure = res.fold((f) => f, (_) => null);
    if (failure != null) {
      setState(() {
        _error = failureText(failure, '품절 처리에 실패했습니다.');
        _stockBusy = null;
      });
      return;
    }
    _result = true;
    setState(() {
      _stockResult = res.toNullable();
      _stockBusy = null;
    });
    await _load();
  }

  Future<void> _showStaleAlert(String message) async {
    await showAppConfirmDialog(
      context,
      title: '품절 해제',
      message: message,
      confirmText: '새로 불러오기',
      showCancel: false,
    );
    _result = true;
    if (mounted) {
      await _load();
    }
  }

  void _setDraft(int optionId, String value) {
    setState(() => _draft = {..._draft, optionId: value});
    _controllerFor(optionId).text = value;
  }

  bool _isLinked(ListingOptionSummary r) =>
      r.masterOptionId != null && r.channelOnly != true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final saveResult = _saveResult;
    final stockResult = _stockResult;
    final actual = widget.args.stockMode == MasterStockMode.actual;
    final hasChannelOnly = _rows.any((r) => !_isLinked(r));
    final stockLocked = _isLoading || _isSaving || _stockBusy != null;
    final channelIsSoldOut = channelSoldOut(_masterSoldOut, [
      for (final r in _rows) r.stockQuantity,
    ]);
    final channelPaused =
        _rows.any((r) => _isLinked(r) && r.salePause != null);
    final VoidCallback stockAction;
    final String stockLabel;
    if (actual) {
      stockAction = channelPaused ? _handleRelease : _handleChannelPause;
      stockLabel = channelPaused ? '이 채널 재개' : '이 채널 일시 정지';
    } else {
      stockAction = channelIsSoldOut ? _handleRelease : _handleChannelSoldOut;
      stockLabel = channelIsSoldOut ? '품절 해제' : '이 채널 품절';
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _close();
        }
      },
      child: ScaffoldWithNavBar(
        title: '채널별 재고 설정',
        navBarIndex: 2,
        onBackPressed: _close,
        body: AppPageBody(
          children: [
            Text(
              widget.args.channelLabel,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            if (_error.isNotEmpty) ...[
              AppErrorBox(message: _error),
              const SizedBox(height: 16),
            ],
            if (stockResult != null) ...[
              for (final line in masterStockResultLines([stockResult])) ...[
                _Banner(
                  text: line,
                  background: scheme.surfaceContainerLow,
                  foreground: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 12),
            ],
            if (_notice.isNotEmpty) ...[
              _Banner(
                text: _notice,
                background: AppColors.warningSurface,
                foreground: AppColors.warningForeground,
              ),
              const SizedBox(height: 16),
            ],
            if (saveResult != null) ...[
              if (saveResult.pushed > 0) ...[
                _Banner(
                  text: '마켓에 ${saveResult.pushed}건 반영했습니다.',
                  background: AppColors.successSurface,
                  foreground: AppColors.successForeground,
                ),
                const SizedBox(height: 4),
              ],
              if (saveResult.skipped.isNotEmpty) ...[
                _Banner(
                  text: '아직 마켓에 없는 옵션은 저장만 했습니다: '
                      '${saveResult.skipped.join(', ')}. [마켓에 올리기] 시 '
                      '이 재고로 올라갑니다.',
                  background: scheme.surfaceContainerLow,
                  foreground: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
              ],
              for (final f in saveResult.failed) ...[
                _Banner(
                  text: '마켓 반영 실패(저장은 됨): ${f.optionName} — ${f.message}. '
                      '다음 [수정 요청] 때 이 재고로 나갑니다.',
                  background: scheme.errorContainer,
                  foreground: scheme.error,
                ),
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 12),
            ],
            if (_isLoading)
              const SizedBox(
                height: 128,
                child: Center(child: AppBusyLabel('불러오는 중...', size: 24)),
              )
            else if (_rows.isEmpty)
              const AppEmpty('이 채널에 재고를 설정할 활성 옵션이 없습니다.')
            else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_saleStopped)
                    Text(
                      kSaleStoppedMessage,
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                    )
                  else
                    OutlinedButton(
                      onPressed: stockLocked ? null : stockAction,
                      child: _stockBusy != null
                          ? const AppBusyLabel('처리 중...')
                          : Text(stockLabel),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (actual)
                Text(
                  '실제 재고 마스터는 채널마다 숫자를 넣지 않습니다 — '
                  '이 채널 일시 정지 · 재개만 합니다.',
                  style:
                      TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                )
              else if (hasChannelOnly)
                Text(
                  '비우면 마스터 재고를 그대로 사용하고, 0은 품절입니다. 마스터 재고보다 크게 설정할 수 '
                  '없습니다.',
                  style:
                      TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                ),
              const SizedBox(height: 12),
              for (final r in _rows) ...[
                _rowFor(context, r),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _isSaving ? null : _close,
                  child: const Text('취소'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _isLoading ||
                          _isSaving ||
                          _invalid ||
                          _dirty.isEmpty
                      ? null
                      : _handleSave,
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child:
                      _isSaving ? const AppBusyLabel('저장 중...') : const Text('저장'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // FEATURE_2612_03 / D30 · D36 · D45: the row kind by stock mode.
  Widget _rowFor(BuildContext context, ListingOptionSummary r) {
    if (!_isLinked(r)) {
      return _row(context, r);
    }
    if (widget.args.stockMode == MasterStockMode.actual) {
      return _actualRow(context, r);
    }
    final saved = r.stockQuantity;
    if (saved != null && saved != 0) {
      return _row(context, r, legacy: true);
    }
    return _toggleRow(context, r);
  }

  Widget _rowFrame(BuildContext context, List<Widget> children) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      );

  Widget _toggleRow(BuildContext context, ListingOptionSummary r) {
    final soldOut = _valueOf(r.optionId) == '0';
    final masterZero = r.maxStock == 0;
    final style = FilledButton.styleFrom(visualDensity: VisualDensity.compact);
    final outlined =
        OutlinedButton.styleFrom(visualDensity: VisualDensity.compact);
    final onSelling =
        masterZero ? null : () => _setDraft(r.optionId, '');
    void onSoldOut() => _setDraft(r.optionId, '0');
    return _rowFrame(context, [
      Row(
        children: [
          Expanded(
            child: Text(r.optionName, style: const TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 8),
          if (soldOut)
            OutlinedButton(
              onPressed: onSelling,
              style: outlined,
              child: const Text('판매중'),
            )
          else
            FilledButton(
              onPressed: onSelling,
              style: style,
              child: const Text('판매중'),
            ),
          const SizedBox(width: 8),
          if (soldOut)
            FilledButton(
              onPressed: onSoldOut,
              style: style,
              child: const Text('품절'),
            )
          else
            OutlinedButton(
              onPressed: onSoldOut,
              style: outlined,
              child: const Text('품절'),
            ),
        ],
      ),
      if (masterZero) ...[
        const SizedBox(height: 4),
        const Text(
          '마스터가 품절이라 이 채널만 팔 수 없습니다 — '
          '[품절 해제]를 쓰세요',
          style: TextStyle(fontSize: 11, color: AppColors.warningForeground),
        ),
      ],
    ]);
  }

  Widget _actualRow(BuildContext context, ListingOptionSummary r) {
    final scheme = Theme.of(context).colorScheme;
    return _rowFrame(context, [
      Row(
        children: [
          Expanded(
            child: Text(r.optionName, style: const TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 8),
          if (r.salePause == null)
            Text(
              '판매 중 · 재고 ${r.stockQuantity ?? r.maxStock}개',
              style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
            )
          else
            _Chip(
              text: salePauseLabel(r.salePause),
              background: scheme.errorContainer,
              foreground: scheme.error,
            ),
        ],
      ),
    ]);
  }

  Widget _row(
    BuildContext context,
    ListingOptionSummary r, {
    bool legacy = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final value = _valueOf(r.optionId);
    final over = _isOver(r);
    Widget? badge;
    if (value == '') {
      badge = const _Chip(
        text: '마스터 재고 기본값 사용중',
        background: AppColors.infoSurface,
        foreground: AppColors.infoForeground,
      );
    } else if (_numberOf(r.optionId) == 0) {
      badge = _Chip(
        text: '품절',
        background: scheme.errorContainer,
        foreground: scheme.error,
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(r.optionName, style: const TextStyle(fontSize: 14)),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                badge,
              ],
              const SizedBox(width: 8),
              SizedBox(
                width: 96,
                child: TextField(
                  controller: _controllerFor(r.optionId),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    hintText: '마스터 ${r.maxStock}',
                  ),
                  onChanged: (next) => setState(
                    () => _draft = {..._draft, r.optionId: next},
                  ),
                ),
              ),
            ],
          ),
          if (over) ...[
            const SizedBox(height: 4),
            Text(
              '마스터 재고(${r.maxStock})보다 클 수 없습니다',
              style: TextStyle(fontSize: 11, color: scheme.error),
            ),
          ],
          if (legacy) ...[
            const SizedBox(height: 4),
            Text(
              '예전에 넣은 재고 — 비우면 9999 로 나갑니다',
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small colored chip (web `rounded px-1.5 py-0.5 text-[11px]`).
class _Chip extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;

  const _Chip({
    required this.text,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: foreground,
          ),
        ),
      );
}

/// Colored line (web `rounded bg-… px-3 py-2 text-sm text-…`).
class _Banner extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;

  const _Banner({
    required this.text,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(text, style: TextStyle(fontSize: 14, color: foreground)),
      );
}

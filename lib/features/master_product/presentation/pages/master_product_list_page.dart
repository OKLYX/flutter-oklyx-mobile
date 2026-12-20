import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_oklyn_mobile/config/router/routes.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/entities/master_product.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/usecases/master_product_usecase.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/master_route_args.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/utils/failure_text.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_confirm_dialog.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/widgets/master_network_image.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/scaffold_with_nav_bar.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_card.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_page_body.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_state_views.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_search_field.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_filter_chip.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/name_text.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_busy_label.dart';

import '../logic/master_stock_format.dart';
import '../widgets/master_section_bar.dart';
import '../widgets/master_stock_badges.dart';
import '../widgets/release_confirm_sheet.dart';
import '../widgets/sale_stop_confirm_sheet.dart';
import '../widgets/sold_out_confirm_sheet.dart';

/// Master product list (FEATURE_2609_80 / 04 — web `master-products/components/MasterProductList.tsx`
/// + `MasterProductSearchCard.tsx` + `masterListQuery.ts` @09208a0).
///
/// **File**: lib/features/master_product/presentation/pages/master_product_list_page.dart
///
/// - The search term is committed by the keyboard search key (no query per keystroke — same as the web).
/// - Sort changes re-query immediately. No page-size picker — infinite scroll, 25 per page (PLAN R-c).
/// - Tapping a row opens the detail. The only row action is [삭제] (hard delete, confirm dialog D32).
/// - FEATURE_2612_03 · 2612_04 · 2612_17: row checkboxes; the stock tab
///   decides the bulk buttons — 「판매 중」 · 「일부 품절」 [품절 처리]
///   [판매 중지], 「품절」 [품절 해제] [판매 중지], 「판매 중지」 [판매 재개],
///   「전체」 none (D6 · D11); loaded rows only.
/// ❌ No [마스터 추가] button on the list (same as the web — the entry is the drawer).
class MasterProductListPage extends StatefulWidget {
  const MasterProductListPage({super.key});

  @override
  State<MasterProductListPage> createState() => _MasterProductListPageState();
}

/// Web `SORT_OPTIONS`.
const List<({String value, String label})> _sortOptions = [
  (value: 'createdAt,desc', label: '등록일 최신순'),
  (value: 'createdAt,asc', label: '등록일 오래된순'),
];

/// Web `DEFAULT_SIZE`.
const int _pageSize = 25;

class _MasterProductListPageState extends State<MasterProductListPage> {
  final MasterProductUseCase _useCase = getIt<MasterProductUseCase>();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  String _sort = _sortOptions.first.value;
  String? _query;
  List<MasterProduct> _masters = [];
  int _page = 0;
  int _totalPages = 0;
  int _totalElements = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String _error = '';
  int? _busyId;
  Set<int> _selected = {};
  bool _stockBusy = false;
  MasterStockState? _stockState;
  MasterStockStateCounts? _counts;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _reload();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  /// Reload from the first page (after search, sort change or delete).
  Future<void> _reload() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    final pending = _useCase.listMasters(
      page: 0,
      size: _pageSize,
      sort: _sort,
      search: _query,
      stockState: _stockState,
    );
    final pendingCounts = _useCase.getStockStateCounts(search: _query);
    final result = await pending;
    final counts = await pendingCounts;
    if (!mounted) {
      return;
    }
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _error = '판매상품 마스터를 불러오지 못했습니다.';
        _counts = null;
      }),
      (page) => setState(() {
        _isLoading = false;
        _counts = counts.toNullable();
        _masters = page.content;
        _selected = {};
        _page = 0;
        _totalPages = page.totalPages;
        _totalElements = page.totalElements;
      }),
    );
  }

  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || _page + 1 >= _totalPages) {
      return;
    }
    setState(() => _isLoadingMore = true);
    final next = _page + 1;
    final result = await _useCase.listMasters(
      page: next,
      size: _pageSize,
      sort: _sort,
      search: _query,
      stockState: _stockState,
    );
    if (!mounted) {
      return;
    }
    result.fold(
      (_) => setState(() {
        _isLoadingMore = false;
        _error = '판매상품 마스터를 불러오지 못했습니다.';
      }),
      (page) => setState(() {
        _isLoadingMore = false;
        _masters = [..._masters, ...page.content];
        _page = next;
        _totalPages = page.totalPages;
        _totalElements = page.totalElements;
      }),
    );
  }

  // FEATURE_2612_04 / D12: a tab change clears the selection, reads page 0.
  void _handleTabChange(String key) {
    final next =
        MasterStockState.values.where((s) => s.wire == key).firstOrNull;
    if (next == _stockState) {
      return;
    }
    setState(() {
      _stockState = next;
      _selected = {};
    });
    _reload();
  }

  void _search() {
    final next = _searchController.text.trim();
    _query = next.isEmpty ? null : next;
    _reload();
  }

  Future<void> _delete(MasterProduct target) async {
    final ok = await showAppConfirmDialog(
      context,
      title: '마스터 삭제',
      message: '${target.name} 을(를) 삭제합니다. 되돌릴 수 없습니다.\n\n'
          '• 옵션 ${target.options.length}개 · 구성상품 ${target.components.length}개와 '
          '사진이 함께 삭제됩니다\n'
          '• 마켓에 올리지 않은 채널은 함께 삭제됩니다\n'
          '• 마켓에 올린 채널이 있으면 삭제되지 않습니다 — 먼저 [연결 해제] 하세요\n'
          '• 연결 해제한 판매상품이 이 마스터의 사진을 쓰고 있었다면 상세 이미지가 깨질 수 있습니다',
      confirmText: '삭제',
      isDangerous: true,
    );
    if (!ok || !mounted) {
      return;
    }
    setState(() {
      _error = '';
      _busyId = target.id;
    });
    final result = await _useCase.deleteMaster(target.id);
    if (!mounted) {
      return;
    }
    setState(() => _busyId = null);
    result.fold(
      (f) => setState(() => _error = failureText(f, '삭제에 실패했습니다.')),
      (_) => _reload(),
    );
  }

  void _toggle(int id) {
    setState(() {
      if (!_selected.remove(id)) {
        _selected.add(id);
      }
    });
  }

  /// Selected ids in screen order.
  List<int> get _selectedIds => _masters
      .where((m) => _selected.contains(m.id))
      .map((m) => m.id)
      .toList();

  Future<void> _handleSoldOut() async {
    final chosen = _masters.where((m) => _selected.contains(m.id)).toList();
    final ids = await showSoldOutConfirmSheet(context,
        masters: chosen, showRelated: false);
    if (ids == null || !mounted) {
      return;
    }
    setState(() {
      _stockBusy = true;
      _error = '';
    });
    final result = await _useCase.soldOut(ids);
    if (!mounted) {
      return;
    }
    await result.fold(
      (f) async =>
          setState(() => _error = failureText(f, '품절 처리에 실패했습니다.')),
      _showResults,
    );
    if (mounted) {
      setState(() => _stockBusy = false);
    }
  }

  /// FEATURE_2612_04 / D17 · D25 · FEATURE_2612_13 / D52 · D67: confirm
  /// sheet first; a 409 shows the reload alert.
  /// The 「판매 중지」 tab resumes instead (FEATURE_2612_17 / D19).
  Future<void> _handleRelease() async {
    final resume = _stockState == MasterStockState.stopped;
    final chosen = _masters.where((m) => _selected.contains(m.id)).toList();
    final revive = await showReleaseConfirmSheet(context,
        masters: chosen, turnOffActualProducts: false, resume: resume);
    if (revive == null || !mounted) {
      return;
    }
    setState(() {
      _stockBusy = true;
      _error = '';
    });
    final result = resume
        ? await _useCase.resumeSale(_selectedIds, reviveChannelPauses: revive)
        : await _useCase.releaseSoldOut(_selectedIds,
            reviveChannelPauses: revive);
    if (!mounted) {
      return;
    }
    await result.fold(
      (f) async {
        if (isStockStateChanged(f)) {
          await _showStaleAlert(
            title: releaseActionLabel(resume: resume),
            message:
                resume ? kSaleStatusChangedMessage : kStockStateChangedMessage,
          );
        } else {
          setState(() => _error = failureText(
              f, '${releaseActionLabel(resume: resume)}에 실패했습니다.'));
        }
      },
      _showResults,
    );
    if (mounted) {
      setState(() => _stockBusy = false);
    }
  }

  /// FEATURE_2612_17 / D14 · D16: confirm sheet first; a 409 shows the
  /// reload alert.
  Future<void> _handleSaleStop() async {
    final chosen = _masters.where((m) => _selected.contains(m.id)).toList();
    final ok = await showSaleStopConfirmSheet(context, masters: chosen);
    if (ok != true || !mounted) {
      return;
    }
    setState(() {
      _stockBusy = true;
      _error = '';
    });
    final result = await _useCase.stopSale(_selectedIds);
    if (!mounted) {
      return;
    }
    await result.fold(
      (f) async {
        if (isStockStateChanged(f)) {
          await _showStaleAlert(
            title: '판매 중지',
            message: kSaleStatusChangedMessage,
          );
        } else {
          setState(() => _error = failureText(f, '판매 중지에 실패했습니다.'));
        }
      },
      _showResults,
    );
    if (mounted) {
      setState(() => _stockBusy = false);
    }
  }

  Future<void> _showStaleAlert({
    required String title,
    required String message,
  }) async {
    await showAppConfirmDialog(
      context,
      title: title,
      message: message,
      confirmText: '새로 불러오기',
      showCancel: false,
    );
    if (mounted) {
      await _reload();
    }
  }

  Future<void> _showResults(List<MasterStockResult> results) async {
    await showAppConfirmDialog(
      context,
      title: '처리 결과',
      message: masterStockResultLines(results).join('\n'),
      showCancel: false,
    );
    if (mounted) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWithNavBar(
      title: '판매상품 마스터 조회',
      navBarIndex: 2,
      showAppBarDrawerButton: false,
      body: AppPageBody(
        controller: _scrollController,
        children: [
          _buildSearchCard(),
          const SizedBox(height: 12),
          MasterSectionBar(
            items: [
              for (final s in kStockTabs)
                MasterSectionItem(
                  key: s?.wire ?? 'ALL',
                  label: stockTabLabel(s, _counts),
                ),
            ],
            selected: _stockState?.wire ?? 'ALL',
            onSelected: _handleTabChange,
          ),
          if (_masters.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildBulkBar(),
          ],
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 12),
            AppErrorBox(message: _error),
          ],
          const SizedBox(height: 12),
          if (_totalElements > 0) ...[
            Text('$_totalElements개의 결과'),
            const SizedBox(height: 8),
          ],
          if (_isLoading)
            const AppLoading()
          else if (_masters.isEmpty)
            AppEmpty(
              _query != null || _stockState != null
                  ? '검색 결과가 없습니다.'
                  : '등록된 판매상품 마스터가 없습니다.',
            )
          else
            for (var i = 0; i < _masters.length; i++) ...[
              if (i > 0) const AppRowGap(),
              _buildRow(_masters[i]),
            ],
          if (_isLoadingMore)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchCard() => AppCard(
        child: Row(
          children: [
            Expanded(
              child: AppSearchField(
                controller: _searchController,
                hintText: '이름 · 상품ID · 옵션ID',
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
              ),
            ),
            const SizedBox(width: 8),
            AppFilterChip<String>(
              label: _sortOptions.firstWhere((o) => o.value == _sort).label,
              value: _sort,
              options: [
                for (final option in _sortOptions)
                  AppFilterOption(option.value, option.label),
              ],
              highlighted: _sort != _sortOptions.first.value,
              onSelected: (next) {
                if (next == _sort) {
                  return;
                }
                setState(() => _sort = next);
                _reload();
              },
            ),
          ],
        ),
      );

  Widget _buildBulkBar() {
    final allChecked = _masters.every((m) => _selected.contains(m.id));
    final disabled = _selected.isEmpty || _stockBusy;
    final stopped = _stockState == MasterStockState.stopped;
    return AppCard(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Checkbox(
            value: allChecked,
            onChanged: (_) => setState(() {
              _selected =
                  allChecked ? {} : {for (final m in _masters) m.id};
            }),
          ),
          const Text('전체 선택'),
          Text('선택 ${_selected.length}개'),
          if (_stockState == MasterStockState.inStock ||
              _stockState == MasterStockState.partial)
            OutlinedButton(
              onPressed: disabled ? null : _handleSoldOut,
              child: _stockBusy
                  ? const AppBusyLabel('처리 중...')
                  : const Text('품절 처리'),
            ),
          if (_stockState == MasterStockState.soldOut || stopped)
            OutlinedButton(
              onPressed: disabled ? null : _handleRelease,
              child: _stockBusy
                  ? const AppBusyLabel('처리 중...')
                  : Text(releaseActionLabel(resume: stopped)),
            ),
          if (_stockState != null && !stopped)
            OutlinedButton(
              onPressed: disabled ? null : _handleSaleStop,
              child: const Text('판매 중지'),
            ),
        ],
      ),
    );
  }

  Widget _buildRow(MasterProduct m) {
    final soldOutText = soldOutChannelsText(m.soldOutChannels);
    return AppCard.row(
          onTap: () => context.pushNamed(
            Routes.masterProductDetail,
            pathParameters: {'id': '${m.id}'},
            extra: const MasterDetailArgs(),
          ),
            child: Row(
              children: [
                Checkbox(
                  value: _selected.contains(m.id),
                  onChanged: (_) => _toggle(m.id),
                ),
                MasterNetworkImage(
                    url: m.sourceImageUrl, width: 48, height: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NameText(
                        name: m.name,
                        kind: NameKind.product,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text('구성상품: ${m.components.length}'),
                      Text('옵션: ${m.options.length}'),
                      const SizedBox(height: 4),
                      MasterStockBadges(
                        stockMode: m.stockMode,
                        stockState: m.stockState,
                        shortageUnits: m.shortageUnits,
                      ),
                      if (soldOutText != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          soldOutText,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: _busyId == m.id ? null : () => _delete(m),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: const Text('삭제'),
                ),
              ],
            ),
      );
  }
}

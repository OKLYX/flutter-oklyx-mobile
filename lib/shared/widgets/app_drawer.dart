import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_oklyn_mobile/config/router/routes.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/features/alert/presentation/bloc/alert_summary_bloc.dart';
import 'package:flutter_oklyn_mobile/features/alert/presentation/bloc/alert_summary_event.dart';
import 'package:flutter_oklyn_mobile/features/alert/presentation/bloc/alert_summary_state.dart';
import 'package:flutter_oklyn_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_oklyn_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/presentation/bloc/purchase_setting_bloc.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/presentation/bloc/purchase_setting_event.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/presentation/bloc/purchase_setting_state.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/alert_badge.dart';
import 'package:flutter_oklyn_mobile/features/seller_debt/presentation/'
    'widgets/seller_debt_drawer_item.dart';

/// 전 페이지 공통 Drawer.
///
/// 🔴 **StatefulWidget 인 이유**: Scaffold 의 drawer 는 **열릴 때 빌드**되므로 `initState` 가
/// 곧 "열림" 트리거다 — 배지 숫자를 여기서 갱신한다([AlertSummaryBloc]).
/// 타이머·`onDrawerChanged` 배선을 새로 만들지 말 것(FEATURE_2609_49 / D9).
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  void initState() {
    super.initState();
    // Drawer 가 열릴 때마다 한 번. 닫혀 있는 동안은 폴링하지 않는다.
    context.read<AlertSummaryBloc>().add(LoadAlertSummary());
    // FEATURE_2610_09 D71 ②: 「재고 조회」 shows only while the stock link is on.
    context.read<PurchaseSettingBloc>().add(LoadPurchaseSetting());
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  child: const Text(
                    'Menu',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
          ExpansionTile(
            shape: const Border(),
            title: const Text('판매상품'),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('판매상품 마스터 조회'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.masterProductsPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('판매상품 마스터 등록'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.masterProductNewPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('판매상품 조회'),
                  onTap: () {
                    Navigator.pop(context);
                    context.goNamed(Routes.salesProducts);
                  },
                ),
              ),
            ],
          ),
          BlocBuilder<AlertSummaryBloc, AlertSummaryState>(
            builder: (context, alerts) => ExpansionTile(
            shape: const Border(),
            // 접혀 있으면 항목이 안 보이므로 헤더에 합계를 둔다. ExpansionTile 의 trailing 은
            // 화살표가 쓰므로 title 안에 넣는다.
            title: Row(
              children: [
                const Text('주문관리'),
                AlertBadge(count: alerts.total),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('출고관리'),
                  // 결제완료 주문 수 = 발주처리 대기(2609_51 D7, 2026-09-16 단위 변경).
                  // ⚠️ 알림의 새 주문 건수와 같은 주문 단위지만, 이쪽은 기간 상한이 없어 더 클 수 있다.
                  trailing: AlertBadge(count: alerts.paidOrders),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.shipmentManagementPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('주문내역'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.orderHistoryPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  // 라벨은 지금부터 '반품/교환' — 교환 탭이 붙어도 메뉴 이름이 바뀌지 않는다.
                  title: const Text('반품/교환'),
                  // ⚠️ 목록 화면의 행 수와 다를 수 있다 — 배지는 전 타입·전 기간이다.
                  trailing: AlertBadge(count: alerts.openClaims),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.claimListPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('고객문의'),
                  trailing: AlertBadge(count: alerts.unansweredInquiries),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.inquiryListPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('주문관리 설정'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.orderSettingsPath);
                  },
                ),
              ),
            ],
          ),
          ),
          ExpansionTile(
            shape: const Border(),
            title: const Text('구매관리'),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('구매목록'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.listToShopPath);
                  },
                ),
              ),
            ],
          ),
          ExpansionTile(
            shape: const Border(),
            title: const Text('상품관리'),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('상품등록'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.productRegisterPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('상품조회'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.productSearchPath);
                  },
                ),
              ),
            ],
          ),
          ExpansionTile(
            shape: const Border(),
            title: const Text('재고관리'),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('입고·조정'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.stockInOutPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('출고 확인'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.stockOutboundPath);
                  },
                ),
              ),
              // FEATURE_2611_33 D3: 「입고 작업」 before 「포장 작업」, stock link on only.
              BlocBuilder<PurchaseSettingBloc, PurchaseSettingState>(
                builder: (context, setting) => setting.stockLinked == true
                    ? Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: ListTile(
                          title: const Text('입고 작업'),
                          onTap: () {
                            Navigator.pop(context);
                            context.go(Routes.stockIntakePath);
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              // FEATURE_2611_34 D4: 「출고 작업」 right after 「입고 작업」,
              // stock link on only.
              BlocBuilder<PurchaseSettingBloc, PurchaseSettingState>(
                builder: (context, setting) => setting.stockLinked == true
                    ? Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: ListTile(
                          title: const Text('출고 작업'),
                          onTap: () {
                            Navigator.pop(context);
                            context.go(Routes.stockOutboundWorkPath);
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              // FEATURE_2611_03 D25 · D31: packing screens, no stock-link gate.
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('포장 작업'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.stockPackingPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('포장 이력'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.stockPackingHistoryPath);
                  },
                ),
              ),
              BlocBuilder<PurchaseSettingBloc, PurchaseSettingState>(
                builder: (context, setting) => setting.stockLinked == true
                    ? Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: ListTile(
                          title: const Text('재고 조회'),
                          onTap: () {
                            Navigator.pop(context);
                            context.go(Routes.stockSearchPath);
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              // FEATURE_2610_19 D148 ①: 「일별 입출고 내역」 follows 「재고 조회」
              // under the same stock link condition.
              BlocBuilder<PurchaseSettingBloc, PurchaseSettingState>(
                builder: (context, setting) => setting.stockLinked == true
                    ? Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: ListTile(
                          title: const Text('일별 입출고 내역'),
                          onTap: () {
                            Navigator.pop(context);
                            context.go(Routes.stockDailyPath);
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          ExpansionTile(
            shape: const Border(),
            title: const Text('정산관리'),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('매출'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.salesSummaryPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('택배비 내역'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.shippingCostsPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('정산 내역'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.settlementPayoutsPath);
                  },
                ),
              ),
              const SellerDebtDrawerItem(),
            ],
          ),
          ExpansionTile(
            shape: const Border(),
            title: const Text('비용관리'),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('택배비'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.carrierRatePath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('택배사 관리'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.carrierPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('상자비'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.packageSearchPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('카테고리'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.categoryListPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('수수료'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.commissionRatePath);
                  },
                ),
              ),
            ],
          ),
          ExpansionTile(
            shape: const Border(),
            title: const Text('판매자 관리'),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('판매자 관리'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.sellerPath);
                  },
                ),
              ),
            ],
          ),
          ExpansionTile(
            shape: const Border(),
            title: const Text('회원관리'),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('회원등록'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.userRegisterPath);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: ListTile(
                  title: const Text('회원관리'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.userManagePath);
                  },
                ),
              ),
            ],
          ),
              ],
            ),
          ),
          // The bottom nav bar is overlaid on the drawer (ScaffoldWithNavBar
          // Stack), so sit the button just above it, not a fixed 120px gap.
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              kBottomNavigationBarHeight +
                  MediaQuery.of(context).viewPadding.bottom +
                  8,
            ),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  getIt<AuthBloc>().add(const LogoutRequested());
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                child: const Text('로그아웃'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

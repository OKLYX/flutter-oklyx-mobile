import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';

import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_oklyn_mobile/features/claim/domain/entities/claim.dart';
import 'package:flutter_oklyn_mobile/features/claim/presentation/pages/claim_list_page.dart';
import 'package:flutter_oklyn_mobile/features/claim/presentation/pages/claim_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/domain/entities/inquiry.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/presentation/pages/inquiry_list_page.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/presentation/pages/inquiry_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/bloc/sales_shipped_only_cubit.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/pages/channel_sales_page.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/pages/product_profit_page.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/pages/sales_summary_page.dart';
import 'package:flutter_oklyn_mobile/features/settlement/presentation/pages/payout_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/settlement/presentation/pages/payout_list_page.dart';
import '../../features/shipping_cost/presentation/pages/'
    'shipping_cost_page.dart';
import 'package:flutter_oklyn_mobile/features/seller_debt/presentation/'
    'pages/seller_debt_page.dart';
import '../../features/shipping_cost/presentation/pages/'
    'shipping_cost_unknown_page.dart';
import '../../features/shipping_cost/domain/entities/shipping_cost.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/bloc/category_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/bloc/category_list_event.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/bloc/category_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/bloc/category_detail_event.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/pages/category_list_page.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/pages/category_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/pages/package_search_page.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/pages/package_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/pages/carrier_rate_search_page.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/pages/carrier_rate_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/bloc/carrier_rate_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/bloc/carrier_rate_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/bloc/carrier_rate_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/bloc/carrier_rate_detail_event.dart';
import 'package:flutter_oklyn_mobile/features/carrier/presentation/pages/carrier_list_page.dart';
import 'package:flutter_oklyn_mobile/features/carrier/presentation/bloc/carrier_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier/presentation/bloc/carrier_list_event.dart';
import 'package:flutter_oklyn_mobile/features/carrier/presentation/bloc/carrier_form_bloc.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/pages/seller_search_page.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/pages/seller_create_page.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/pages/seller_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/bloc/seller_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/bloc/seller_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/bloc/seller_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/bloc/seller_detail_event.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/presentation/pages/commission_rate_search_page.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/presentation/pages/commission_rate_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/presentation/bloc/commission_rate_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/presentation/bloc/commission_rate_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/presentation/bloc/commission_rate_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/bloc/package_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/bloc/package_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/bloc/package_detail_event.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/bloc/package_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/product/presentation/pages/product_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/product/presentation/pages/product_register_page.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/presentation/pages/stock_balance_page.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/presentation/pages/stock_entry_page.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/presentation/pages/stock_intake_page.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/presentation/pages/stock_outbound_page.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/presentation/pages/stock_outbound_work_page.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/presentation/pages/stock_daily_page.dart';
import 'package:flutter_oklyn_mobile/features/packing/presentation/pages/packing_history_page.dart';
import 'package:flutter_oklyn_mobile/features/packing/presentation/pages/packing_page.dart';
import 'package:flutter_oklyn_mobile/features/user/domain/entities/user.dart';
import 'package:flutter_oklyn_mobile/features/user/presentation/pages/user_edit_page.dart';
import 'package:flutter_oklyn_mobile/shared/pages/dashboard_page.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/presentation/pages/purchase_list_page.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/presentation/pages/purchase_product_detail_page.dart';
import 'package:flutter_oklyn_mobile/shared/pages/not_found_page.dart';
import 'package:flutter_oklyn_mobile/shared/pages/notification_page.dart';
import 'package:flutter_oklyn_mobile/shared/pages/product_search_page.dart';
import 'package:flutter_oklyn_mobile/shared/pages/splash_page.dart';
import 'package:flutter_oklyn_mobile/shared/pages/user_manage_page.dart';
import 'package:flutter_oklyn_mobile/shared/pages/user_register_page.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/presentation/pages/product_listing_search_page.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/presentation/pages/product_listing_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/presentation/pages/product_listing_edit_page.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/pages/order_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/order/domain/entities/order_item.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/pages/order_history_page.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/pages/order_settings_page.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/pages/shipment_management_page.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/presentation/pages/reserved_shipment_page.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/presentation/pages/shipping_label_preview_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/master_product_list_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/master_composition_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/master_detail_edit_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/master_tool_args.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/channel_field_values_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/channel_option_name_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/channel_price_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/channel_shipping_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/elevenst_channel_shipping_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/elevenst_shipping_config_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/esm_channel_shipping_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/esm_shipping_config_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/lotteon_channel_shipping_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/lotteon_shipping_config_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/channel_stock_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/market_product_add_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/master_shipping_config_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/master_route_args.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/master_detail_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/master_create_page.dart';
import 'package:flutter_oklyn_mobile/features/master_product/presentation/pages/master_from_market_page.dart';

import 'routes.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  /// FEATURE_2612_13 / D66: app-wide dialogs (「다시 팔기」) open on it.
  static GlobalKey<NavigatorState> get rootNavigatorKey => _rootNavigatorKey;

  static GoRouter get router => _goRouter;

  static final GoRouter _goRouter = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.splashPath,
    debugLogDiagnostics: true,
    redirect: _handleRedirect,
    routes: _routes,
    errorBuilder: (context, state) => const NotFoundPage(),
  );

  static String? _handleRedirect(context, state) =>
      null; // TODO: Phase 5 - Add authentication check

  static final List<RouteBase> _routes = [
    GoRoute(
      name: Routes.splash,
      path: Routes.splashPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: SplashPage(),
      ),
    ),
    GoRoute(
      name: Routes.login,
      path: Routes.loginPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: LoginPage(),
      ),
    ),
    GoRoute(
      name: Routes.dashboard,
      path: Routes.dashboardPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: DashboardPage(),
      ),
    ),
    GoRoute(
      name: Routes.listToShop,
      path: Routes.listToShopPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: PurchaseListPage(),
      ),
    ),
    GoRoute(
      name: Routes.purchaseProductDetail,
      path: Routes.purchaseProductDetailPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: PurchaseProductDetailPage(
          args: state.extra! as PurchaseProductDetailArgs,
        ),
      ),
    ),
    GoRoute(
      name: Routes.notification,
      path: Routes.notificationPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: NotificationPage(),
      ),
    ),
    GoRoute(
      name: Routes.productRegister,
      path: Routes.productRegisterPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ProductRegisterPage(),
      ),
    ),
    GoRoute(
      name: Routes.productSearch,
      path: Routes.productSearchPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: ProductSearchPage(),
      ),
    ),
    GoRoute(
      name: Routes.productDetail,
      path: Routes.productDetailPath,
      pageBuilder: (context, state) {
        final productId = int.parse(state.pathParameters['productId']!);
        // extra `true` = opened from an order detail line (FEATURE_2611_15 /
        // D7); missing or anything else = every other entry.
        return NoTransitionPage(
          child: ProductDetailPage(
            productId: productId,
            fromOrderDetail: state.extra == true,
          ),
        );
      },
    ),
    // 재고 화면 3종 (FEATURE_2609_28 D22) — 옛 입출고 경로를 그대로 이어받는다.
    GoRoute(
      name: Routes.stockInOut,
      path: Routes.stockInOutPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: StockEntryPage(),
      ),
    ),
    GoRoute(
      name: Routes.stockOutbound,
      path: Routes.stockOutboundPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: StockOutboundPage(),
      ),
    ),
    GoRoute(
      name: Routes.stockIntake,
      path: Routes.stockIntakePath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: StockIntakePage(),
      ),
    ),
    GoRoute(
      name: Routes.stockOutboundWork,
      path: Routes.stockOutboundWorkPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: StockOutboundWorkPage(),
      ),
    ),
    GoRoute(
      name: Routes.stockPacking,
      path: Routes.stockPackingPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: PackingPage(),
      ),
      routes: [
        GoRoute(
          name: Routes.stockPackingOrderDetail,
          path: 'order-detail',
          pageBuilder: (context, state) => NoTransitionPage(
            // extra = the tapped parcel id (FEATURE_2611_07 / D30).
            child: OrderDetailPage.packing(parcelId: state.extra as int?),
          ),
        ),
      ],
    ),
    GoRoute(
      name: Routes.stockPackingHistory,
      path: Routes.stockPackingHistoryPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: PackingHistoryPage(),
      ),
    ),
    // The three sales tabs share one 「출고 전 주문 제외」 Cubit; leaving them
    // drops it, so coming back starts off (FEATURE_2611_04 / D9).
    ShellRoute(
      pageBuilder: (context, state, child) => NoTransitionPage(
        child: BlocProvider(
          create: (_) => getIt<SalesShippedOnlyCubit>(),
          child: child,
        ),
      ),
      routes: [
        GoRoute(
          name: Routes.salesSummary,
          path: Routes.salesSummaryPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SalesSummaryPage(),
          ),
        ),
        GoRoute(
          name: Routes.salesByChannel,
          path: Routes.salesByChannelPath,
          pageBuilder: (context, state) {
            final query = state.uri.queryParameters;
            return NoTransitionPage(
              child: ChannelSalesPage(
                from: query['from'],
                to: query['to'],
                accountId: int.tryParse(query['accountId'] ?? ''),
              ),
            );
          },
        ),
        GoRoute(
          name: Routes.salesByProduct,
          path: Routes.salesByProductPath,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProductProfitPage(),
          ),
        ),
      ],
    ),
    GoRoute(
      name: Routes.shippingCosts,
      path: Routes.shippingCostsPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ShippingCostPage(),
      ),
      // extra = the tapped range (FEATURE_2612_01 R8) · the tapped parcel id
      // (R10).
      routes: [
        GoRoute(
          name: Routes.shippingCostUnknowns,
          path: 'unknown-amounts',
          pageBuilder: (context, state) => NoTransitionPage(
            child: ShippingCostUnknownPage(
                query: state.extra as ShippingCostUnknownQuery?),
          ),
          routes: [
            GoRoute(
              name: Routes.shippingCostUnknownOrderDetail,
              path: 'order-detail',
              pageBuilder: (context, state) => NoTransitionPage(
                child: OrderDetailPage.packing(parcelId: state.extra as int?),
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      name: Routes.sellerDebts,
      path: Routes.sellerDebtsPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: SellerDebtPage(),
      ),
    ),
    GoRoute(
      name: Routes.settlementPayouts,
      path: Routes.settlementPayoutsPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: PayoutListPage(),
      ),
      routes: [
        GoRoute(
          name: Routes.settlementPayoutDetail,
          path: ':id',
          pageBuilder: (context, state) => NoTransitionPage(
            child: PayoutDetailPage(
              payoutId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ),
      ],
    ),
    GoRoute(
      name: Routes.stockSearch,
      path: Routes.stockSearchPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: StockBalancePage(),
      ),
    ),
    GoRoute(
      name: Routes.stockDaily,
      path: Routes.stockDailyPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: StockDailyPage(),
      ),
    ),
    GoRoute(
      name: Routes.userRegister,
      path: Routes.userRegisterPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: UserRegisterPage(),
      ),
    ),
    GoRoute(
      name: Routes.userManage,
      path: Routes.userManagePath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: UserManagePage(),
      ),
    ),
    GoRoute(
      name: Routes.userEdit,
      path: Routes.userEditPath,
      pageBuilder: (context, state) {
        final user = state.extra as User;
        return NoTransitionPage(
          child: UserEditPage(user: user),
        );
      },
    ),
    GoRoute(
      name: Routes.packageSearch,
      path: Routes.packageSearchPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: MultiBlocProvider(
          providers: [
            BlocProvider<PackageListBloc>(
              create: (context) => GetIt.instance<PackageListBloc>(),
            ),
            BlocProvider<PackageCreateBloc>(
              create: (context) => GetIt.instance<PackageCreateBloc>(),
            ),
          ],
          child: const PackageSearchPage(),
        ),
      ),
    ),
    GoRoute(
      name: Routes.packageDetail,
      path: Routes.packageDetailPath,
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return NoTransitionPage(
          child: BlocProvider<PackageDetailBloc>(
            create: (context) =>
                GetIt.instance<PackageDetailBloc>()..add(LoadPackageDetail(id)),
            child: PackageDetailPage(packageId: id),
          ),
        );
      },
    ),
    GoRoute(
      name: Routes.categoryList,
      path: Routes.categoryListPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: BlocProvider(
          create: (context) => getIt<CategoryListBloc>(),
          child: const CategoryListPage(),
        ),
      ),
    ),
    GoRoute(
      name: Routes.categoryDetail,
      path: Routes.categoryDetailPath,
      pageBuilder: (context, state) {
        final categoryId = int.parse(state.pathParameters['id']!);
        return NoTransitionPage(
          child: MultiBlocProvider(
            providers: [
              BlocProvider<CategoryListBloc>(
                create: (context) =>
                    getIt<CategoryListBloc>()..add(FetchCategoriesRequested()),
              ),
              BlocProvider<CategoryDetailBloc>(
                create: (context) => getIt<CategoryDetailBloc>()
                  ..add(FetchCategoryRequested(categoryId: categoryId)),
              ),
            ],
            child: CategoryDetailPage(categoryId: categoryId),
          ),
        );
      },
    ),
    GoRoute(
      name: Routes.carrierRate,
      path: Routes.carrierRatePath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: MultiBlocProvider(
          providers: [
            BlocProvider<CarrierRateListBloc>(
              create: (context) => GetIt.instance<CarrierRateListBloc>(),
            ),
            BlocProvider<CarrierRateCreateBloc>(
              create: (context) => GetIt.instance<CarrierRateCreateBloc>(),
            ),
            BlocProvider<CarrierRateDetailBloc>(
              create: (context) => GetIt.instance<CarrierRateDetailBloc>(),
            ),
          ],
          child: const CarrierRateSearchPage(),
        ),
      ),
    ),
    GoRoute(
      name: Routes.carrierRateDetail,
      path: Routes.carrierRateDetailPath,
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return NoTransitionPage(
          child: MultiBlocProvider(
            providers: [
              BlocProvider<CarrierRateDetailBloc>(
                create: (context) => GetIt.instance<CarrierRateDetailBloc>()
                  ..add(LoadCarriersDetail())
                  ..add(FetchCarrierRateDetail(id)),
              ),
              BlocProvider<CarrierRateListBloc>(
                create: (context) => GetIt.instance<CarrierRateListBloc>(),
              ),
            ],
            child: CarrierRateDetailPage(carrierRateId: id),
          ),
        );
      },
    ),
    GoRoute(
      name: Routes.carrier,
      path: Routes.carrierPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: MultiBlocProvider(
          providers: [
            BlocProvider<CarrierListBloc>(
              create: (context) =>
                  GetIt.instance<CarrierListBloc>()..add(FetchCarriers()),
            ),
            BlocProvider<CarrierFormBloc>(
              create: (context) => GetIt.instance<CarrierFormBloc>(),
            ),
          ],
          child: const CarrierListPage(),
        ),
      ),
    ),
    GoRoute(
      name: Routes.seller,
      path: Routes.sellerPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: BlocProvider<SellerListBloc>.value(
          value: GetIt.instance<SellerListBloc>(),
          child: const SellerSearchPage(),
        ),
      ),
      routes: [
        GoRoute(
          name: Routes.sellerCreate,
          path: 'create',
          pageBuilder: (context, state) => NoTransitionPage(
            child: BlocProvider<SellerCreateBloc>(
              create: (context) => GetIt.instance<SellerCreateBloc>(),
              child: const SellerCreatePage(),
            ),
          ),
        ),
        GoRoute(
          name: Routes.sellerDetail,
          path: ':id',
          pageBuilder: (context, state) {
            final id = int.parse(state.pathParameters['id'] ?? '0');
            return NoTransitionPage(
              child: MultiBlocProvider(
                providers: [
                  BlocProvider<SellerDetailBloc>(
                    create: (context) => GetIt.instance<SellerDetailBloc>()
                      ..add(LoadSellerDetail(id)),
                  ),
                  BlocProvider<SellerListBloc>.value(
                    value: GetIt.instance<SellerListBloc>(),
                  ),
                ],
                child: SellerDetailPage(sellerId: id),
              ),
            );
          },
        ),
      ],
    ),
    GoRoute(
      name: Routes.commissionRate,
      path: Routes.commissionRatePath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: MultiBlocProvider(
          providers: [
            BlocProvider<CommissionRateListBloc>(
              create: (context) => GetIt.instance<CommissionRateListBloc>(),
            ),
            BlocProvider<CommissionRateCreateBloc>(
              create: (context) => GetIt.instance<CommissionRateCreateBloc>(),
            ),
            BlocProvider<CommissionRateDetailBloc>(
              create: (context) => GetIt.instance<CommissionRateDetailBloc>(),
            ),
          ],
          child: const CommissionRateSearchPage(),
        ),
      ),
    ),
    GoRoute(
      name: Routes.commissionRateDetail,
      path: Routes.commissionRateDetailPath,
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return NoTransitionPage(
          child: MultiBlocProvider(
            providers: [
              BlocProvider<CommissionRateListBloc>(
                create: (context) => GetIt.instance<CommissionRateListBloc>(),
              ),
              BlocProvider<CommissionRateDetailBloc>(
                create: (context) => GetIt.instance<CommissionRateDetailBloc>(),
              ),
            ],
            child: CommissionRateDetailPage(commissionRateId: id),
          ),
        );
      },
    ),
    GoRoute(
      name: Routes.salesProducts,
      path: Routes.salesProductsPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ProductListingSearchPage(),
      ),
      routes: [
        GoRoute(
          name: 'salesProductsDetail',
          path: 'detail/:id',
          pageBuilder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return NoTransitionPage(
              child: ProductListingDetailPage(id: id),
            );
          },
        ),
        GoRoute(
          name: Routes.salesProductsEdit,
          path: 'edit/:id',
          pageBuilder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return NoTransitionPage(
              child: ProductListingEditPage(id: id),
            );
          },
        ),
      ],
    ),
    GoRoute(
      name: Routes.shipmentManagement,
      path: Routes.shipmentManagementPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ShipmentManagementPage(),
      ),
    ),
    GoRoute(
      name: Routes.orderHistory,
      path: Routes.orderHistoryPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: OrderHistoryPage(),
      ),
      routes: [
        GoRoute(
          name: Routes.orderHistoryDetail,
          path: 'detail',
          pageBuilder: (context, state) {
            // Takes the tapped OrderItem as extra; the page reads the order by
            // that line (FEATURE_2611_07 / D18).
            final order = state.extra as OrderItem?;
            return NoTransitionPage(
              child: OrderDetailPage(order: order),
            );
          },
        ),
      ],
    ),
    GoRoute(
      name: Routes.claimList,
      path: Routes.claimListPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ClaimListPage(),
      ),
      routes: [
        GoRoute(
          name: Routes.claimDetail,
          path: 'detail',
          pageBuilder: (context, state) {
            // Uses the Claim passed as extra from the list (no detail re-read).
            final claim = state.extra as Claim?;
            return NoTransitionPage(
              child: ClaimDetailPage(claim: claim),
            );
          },
        ),
      ],
    ),
    GoRoute(
      name: Routes.inquiryList,
      path: Routes.inquiryListPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: InquiryListPage(),
      ),
      routes: [
        GoRoute(
          name: Routes.inquiryDetail,
          path: 'detail',
          pageBuilder: (context, state) {
            // 목록에서 extra 로 전달한 Inquiry — **헤더를 먼저 그리는 용도**다.
            // 스레드·관련 주문은 상세 진입 후 단건 API 가 채운다(PLAN 2609_36 M1).
            final inquiry = state.extra as Inquiry?;
            return NoTransitionPage(
              child: InquiryDetailPage(inquiry: inquiry),
            );
          },
        ),
      ],
    ),
    GoRoute(
      name: Routes.shippingLabelPreview,
      path: Routes.shippingLabelPreviewPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ShippingLabelPreviewPage(),
      ),
    ),
    GoRoute(
      name: Routes.shippingLabelPreviewInternal,
      path: Routes.shippingLabelPreviewInternalPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ShippingLabelPreviewPage(internal: true),
      ),
    ),
    GoRoute(
      name: Routes.reservedShipment,
      path: Routes.reservedShipmentPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ReservedShipmentPage(),
      ),
    ),
    GoRoute(
      name: Routes.orderSettings,
      path: Routes.orderSettingsPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: OrderSettingsPage(),
      ),
    ),
    GoRoute(
      name: Routes.masterProducts,
      path: Routes.masterProductsPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: MasterProductListPage(),
      ),
    ),
    GoRoute(
      name: Routes.masterProductComposition,
      path: Routes.masterProductCompositionPath,
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return NoTransitionPage(child: MasterCompositionPage(masterId: id));
      },
    ),
    GoRoute(
      name: Routes.masterProductDetailEdit,
      path: Routes.masterProductDetailEditPath,
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        final listingId = int.parse(state.pathParameters['listingId']!);
        return NoTransitionPage(
          child: MasterDetailEditPage(masterId: id, listingId: listingId),
        );
      },
    ),
    GoRoute(
      name: Routes.masterChannelFieldValues,
      path: Routes.masterChannelFieldValuesPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: ChannelFieldValuesPage(
          args: state.extra! as ChannelFieldValuesArgs,
        ),
      ),
    ),
    GoRoute(
      name: Routes.masterChannelStock,
      path: Routes.masterChannelStockPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: ChannelStockPage(args: state.extra! as ChannelStockArgs),
      ),
    ),
    GoRoute(
      name: Routes.masterChannelPrice,
      path: Routes.masterChannelPricePath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: ChannelPricePage(args: state.extra! as ChannelOptionsArgs),
      ),
    ),
    GoRoute(
      name: Routes.masterChannelOptionName,
      path: Routes.masterChannelOptionNamePath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: ChannelOptionNamePage(args: state.extra! as ChannelOptionsArgs),
      ),
    ),
    GoRoute(
      name: Routes.masterChannelShipping,
      path: Routes.masterChannelShippingPath,
      pageBuilder: (context, state) {
        final args = state.extra! as ChannelShippingArgs;
        // FEATURE_2610_13 / D104: an 11st listing edits only the 11st keys;
        // FEATURE_2610_26 / D36: an ESM listing only the six ESM keys;
        // FEATURE_2610_24 / D42: a LotteON listing only the three LotteON keys.
        return NoTransitionPage(
          child: switch (args.platform) {
            'ELEVENST' => ElevenstChannelShippingPage(args: args),
            'ESM' => EsmChannelShippingPage(args: args),
            'LOTTEON' => LotteonChannelShippingPage(args: args),
            _ => ChannelShippingPage(args: args),
          },
        );
      },
    ),
    GoRoute(
      name: Routes.masterMarketProductAdd,
      path: Routes.masterMarketProductAddPath,
      pageBuilder: (context, state) => NoTransitionPage(
        child: MarketProductAddPage(args: state.extra! as MarketProductAddArgs),
      ),
    ),
    GoRoute(
      name: Routes.masterShippingConfig,
      path: Routes.masterShippingConfigPath,
      pageBuilder: (context, state) {
        final args = state.extra! as ShippingConfigArgs;
        // FEATURE_2610_13 / D84: an 11st account keeps its own settings map;
        // FEATURE_2610_26 / D36: so does an ESM account;
        // FEATURE_2610_24 / D42: and a LotteON account.
        return NoTransitionPage(
          child: switch (args.account.platform) {
            'ELEVENST' => ElevenstShippingConfigPage(args: args),
            'ESM' => EsmShippingConfigPage(args: args),
            'LOTTEON' => LotteonShippingConfigPage(args: args),
            _ => MasterShippingConfigPage(args: args),
          },
        );
      },
    ),
    GoRoute(
      name: Routes.masterProductDetail,
      path: Routes.masterProductDetailPath,
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        final extra = state.extra;
        return NoTransitionPage(
          child: MasterDetailPage(
            masterId: id,
            args: extra is MasterDetailArgs ? extra : const MasterDetailArgs(),
          ),
        );
      },
    ),
    GoRoute(
      name: Routes.masterProductNew,
      path: Routes.masterProductNewPath,
      pageBuilder: (context, state) {
        final extra = state.extra;
        return NoTransitionPage(
          child: MasterCreatePage(
            args: extra is MasterCreateArgs ? extra : null,
          ),
        );
      },
    ),
    GoRoute(
      name: Routes.masterProductFromMarket,
      path: Routes.masterProductFromMarketPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: MasterFromMarketPage(),
      ),
    ),
    GoRoute(
      name: Routes.notFound,
      path: Routes.notFoundPath,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: NotFoundPage(),
      ),
    ),
  ];
}

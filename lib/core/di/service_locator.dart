import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'package:flutter_oklyn_mobile/core/network/dio_client.dart';
import 'package:flutter_oklyn_mobile/core/network/interceptors/error_interceptor.dart';
import 'package:flutter_oklyn_mobile/core/network/interceptors/request_interceptor.dart';
import 'package:flutter_oklyn_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:flutter_oklyn_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/auth/data/datasources/impl/auth_local_datasource_impl.dart';
import 'package:flutter_oklyn_mobile/features/auth/data/datasources/impl/auth_remote_datasource_impl.dart';
import 'package:flutter_oklyn_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_oklyn_mobile/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:flutter_oklyn_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:flutter_oklyn_mobile/features/auth/domain/usecases/logout_usecase.dart';
import 'package:flutter_oklyn_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_oklyn_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter_oklyn_mobile/features/product/data/datasources/impl/product_remote_datasource_impl.dart';
import 'package:flutter_oklyn_mobile/features/product/data/datasources/product_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/product/data/repositories/product_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/repositories/product_repository.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/check_barcode_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/scan_barcode_from_image_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/get_product_detail_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/get_products_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/register_product_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/update_product_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/delete_product_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/product_image_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/get_purchase_places_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/domain/usecases/product_barcode_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product/presentation/bloc/product_bloc.dart';
import 'package:flutter_oklyn_mobile/features/product/presentation/bloc/product_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/product/presentation/bloc/product_image_gallery_bloc.dart';
import 'package:flutter_oklyn_mobile/features/product/presentation/bloc/product_register_bloc.dart';
import 'package:flutter_oklyn_mobile/features/product/presentation/bloc/purchase_place_bloc.dart';
import 'package:flutter_oklyn_mobile/features/user/data/datasources/user_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/user/data/repositories/user_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/user/domain/repositories/user_repository.dart';
import 'package:flutter_oklyn_mobile/features/user/domain/usecases/check_email_usecase.dart';
import 'package:flutter_oklyn_mobile/features/user/domain/usecases/create_user_usecase.dart';
import 'package:flutter_oklyn_mobile/features/user/domain/usecases/get_users_usecase.dart';
import 'package:flutter_oklyn_mobile/features/user/domain/usecases/update_user_usecase.dart';
import 'package:flutter_oklyn_mobile/features/user/presentation/bloc/user_register_bloc.dart';
import 'package:flutter_oklyn_mobile/features/user/presentation/bloc/user_manage_bloc.dart';
import 'package:flutter_oklyn_mobile/features/user/presentation/bloc/user_edit_bloc.dart';
import 'package:flutter_oklyn_mobile/features/package/data/datasources/package_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/package/data/repositories/package_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/package/domain/repositories/package_repository.dart';
import 'package:flutter_oklyn_mobile/features/package/domain/usecases/create_package_usecase.dart';
import 'package:flutter_oklyn_mobile/features/package/domain/usecases/get_packages_usecase.dart';
import 'package:flutter_oklyn_mobile/features/package/domain/usecases/update_package_usecase.dart';
import 'package:flutter_oklyn_mobile/features/package/domain/usecases/delete_package_usecase.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/bloc/package_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/bloc/package_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/package/presentation/bloc/package_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/data/datasources/carrier_rate_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/data/repositories/carrier_rate_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/domain/repositories/carrier_rate_repository.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/domain/usecases/get_carrier_rates_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/domain/usecases/get_carrier_rate_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/domain/usecases/create_carrier_rate_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/domain/usecases/update_carrier_rate_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/domain/usecases/delete_carrier_rate_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/bloc/carrier_rate_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/bloc/carrier_rate_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier_rate/presentation/bloc/carrier_rate_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier/data/datasources/carrier_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/carrier/data/repositories/carrier_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/repositories/carrier_repository.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/usecases/get_carriers_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/usecases/create_carrier_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/usecases/update_carrier_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/usecases/delete_carrier_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/usecases/get_platform_codes_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/usecases/create_platform_code_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/usecases/update_platform_code_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier/domain/usecases/delete_platform_code_usecase.dart';
import 'package:flutter_oklyn_mobile/features/carrier/presentation/bloc/carrier_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier/presentation/bloc/carrier_form_bloc.dart';
import 'package:flutter_oklyn_mobile/features/carrier/presentation/bloc/platform_code_bloc.dart';
import 'package:flutter_oklyn_mobile/features/category/data/datasources/category_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/category/data/repositories/category_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/category/domain/repositories/category_repository.dart';
import 'package:flutter_oklyn_mobile/features/category/domain/usecases/delete_category_usecase.dart';
import 'package:flutter_oklyn_mobile/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:flutter_oklyn_mobile/features/category/domain/usecases/get_category_usecase.dart';
import 'package:flutter_oklyn_mobile/features/category/domain/usecases/update_category_usecase.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/bloc/category_event_bloc.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/bloc/category_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/category/presentation/bloc/category_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/data/datasources/commission_rate_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/data/datasources/impl/commission_rate_remote_datasource_impl.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/data/repositories/commission_rate_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/domain/repositories/commission_rate_repository.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/domain/usecases/get_commission_rates_usecase.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/domain/usecases/get_commission_rate_usecase.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/domain/usecases/create_commission_rate_usecase.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/domain/usecases/update_commission_rate_usecase.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/domain/usecases/delete_commission_rate_usecase.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/presentation/bloc/commission_rate_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/presentation/bloc/commission_rate_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/commission_rate/presentation/bloc/commission_rate_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/seller/data/datasources/seller_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/seller/data/repositories/seller_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/repositories/seller_repository.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/get_sellers_usecase.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/create_seller_usecase.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/get_seller_by_id_usecase.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/update_seller_usecase.dart';
import 'package:flutter_oklyn_mobile/features/seller/domain/usecases/delete_seller_usecase.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/bloc/seller_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/bloc/seller_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/seller/presentation/bloc/seller_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/data/datasources/product_listing_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/data/repositories/product_listing_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/domain/repositories/product_listing_repository.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/domain/usecases/product_listing_usecase.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/presentation/bloc/product_listing_create_bloc.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/presentation/bloc/product_listing_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/product_listing/presentation/bloc/product_listing_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/order/data/datasources/order_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/order/data/repositories/order_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/order/domain/repositories/order_repository.dart';
import 'package:flutter_oklyn_mobile/features/order/domain/usecases/order_usecase.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/bloc/elevenst_order_action_bloc.dart';
import '../../features/order/presentation/bloc/lotteon_order_action_bloc.dart';
import '../../features/order/presentation/bloc/lotteon_invoice_edit_cubit.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/bloc/order_acknowledge_bloc.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/bloc/order_cancel_bloc.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/bloc/order_detail_cubit.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/bloc/order_internal_stage_bloc.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/bloc/order_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/bloc/order_refresh_bloc.dart';
import 'package:flutter_oklyn_mobile/features/order/presentation/bloc/order_setting_bloc.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/data/datasources/shipping_label_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/data/repositories/shipping_label_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/domain/repositories/shipping_label_repository.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/domain/usecases/shipping_label_usecase.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/presentation/bloc/manual_shipment_bloc.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/presentation/bloc/order_sheet_bloc.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/presentation/bloc/reserved_shipment_bloc.dart';
import 'package:flutter_oklyn_mobile/features/shipping_label/presentation/bloc/shipping_label_preview_bloc.dart';
import 'package:flutter_oklyn_mobile/features/marketplace_account/data/datasources/marketplace_account_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/marketplace_account/data/repositories/marketplace_account_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/marketplace_account/domain/repositories/marketplace_account_repository.dart';
import 'package:flutter_oklyn_mobile/features/marketplace_account/domain/usecases/get_marketplace_accounts_by_seller_usecase.dart';
import 'package:flutter_oklyn_mobile/features/marketplace_account/domain/usecases/create_marketplace_account_usecase.dart';
import 'package:flutter_oklyn_mobile/features/marketplace_account/domain/usecases/update_marketplace_account_usecase.dart';
import 'package:flutter_oklyn_mobile/features/marketplace_account/domain/usecases/delete_marketplace_account_usecase.dart';
import 'package:flutter_oklyn_mobile/features/marketplace_account/presentation/bloc/marketplace_account_bloc.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/data/datasources/purchase_list_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/data/repositories/purchase_list_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/repositories/purchase_list_repository.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/extract_purchase_list_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/get_completed_purchase_list_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/record_purchase_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/get_recent_purchases_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/adjust_manual_qty_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/add_manual_item_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/change_manual_seller_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/check_purchase_share_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/delete_manual_item_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/get_stock_linked_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/get_seller_cards_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/create_receipt_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/get_receipt_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/update_receipt_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/domain/usecases/attach_receipt_photo_usecase.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/presentation/bloc/purchase_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/purchase_list/presentation/bloc/purchase_setting_bloc.dart';
import 'package:flutter_oklyn_mobile/features/sales/data/datasources/sales_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/sales/domain/repositories/sales_repository.dart';
import 'package:flutter_oklyn_mobile/features/sales/domain/usecases/sales_usecase.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/bloc/channel_sales_bloc.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/bloc/channel_sales_state.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/bloc/product_profit_bloc.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/bloc/sales_shipped_only_cubit.dart';
import 'package:flutter_oklyn_mobile/features/sales/presentation/bloc/sales_summary_bloc.dart';
import '../../features/shipping_cost/'
    'data/datasources/shipping_cost_remote_datasource.dart';
import '../../features/shipping_cost/'
    'data/repositories/shipping_cost_repository_impl.dart';
import '../../features/shipping_cost/'
    'domain/repositories/shipping_cost_repository.dart';
import '../../features/shipping_cost/'
    'domain/usecases/shipping_cost_usecase.dart';
import '../../features/shipping_cost/'
    'presentation/bloc/shipping_cost_cubit.dart';
import '../../features/shipping_cost/'
    'presentation/bloc/shipping_cost_unknown_cubit.dart';
import '../../features/seller_debt/'
    'data/datasources/seller_debt_remote_datasource.dart';
import '../../features/seller_debt/'
    'data/repositories/seller_debt_repository_impl.dart';
import '../../features/seller_debt/'
    'domain/repositories/seller_debt_repository.dart';
import '../../features/seller_debt/'
    'domain/usecases/seller_debt_usecase.dart';
import '../../features/seller_debt/'
    'presentation/bloc/shipping_payer_cubit.dart';
import '../../features/seller_debt/'
    'presentation/bloc/shipping_vat_cubit.dart';
import '../../features/seller_debt/'
    'presentation/bloc/seller_debt_cubit.dart';
import '../../features/seller_debt/'
    'presentation/bloc/seller_debt_menu_cubit.dart';
import 'package:flutter_oklyn_mobile/features/settlement/data/datasources/settlement_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/settlement/data/repositories/settlement_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/settlement/domain/repositories/settlement_repository.dart';
import 'package:flutter_oklyn_mobile/features/settlement/domain/usecases/settlement_usecase.dart';
import 'package:flutter_oklyn_mobile/features/settlement/presentation/bloc/payout_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/settlement/presentation/bloc/payout_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/data/datasources/stock_ledger_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/data/datasources/stock_ledger_remote_datasource_impl.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/data/repositories/stock_ledger_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/repositories/stock_ledger_repository.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/confirm_outbound_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/get_balances_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/get_movements_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/get_outbound_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/get_stock_candidates_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/record_movement_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/domain/usecases/stock_intake_usecase.dart';
import '../../features/stock_ledger/domain/usecases/outbound_work_usecase.dart';
import '../../features/stock_ledger/domain/usecases/claim_work_usecase.dart';
import '../../features/stock_ledger/domain/entities/stock_work.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/presentation/bloc/stock_intake_cubit.dart';
import '../../features/stock_ledger/presentation/bloc/outbound_work_cubit.dart';
import '../../features/stock_ledger/presentation/bloc/claim_work_cubit.dart';
import 'package:flutter_oklyn_mobile/features/stock_ledger/presentation/bloc/stock_ledger_bloc.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/data/datasources/stock_daily_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/data/repositories/stock_daily_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/repositories/stock_daily_repository.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/assign_receipt_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/assign_without_receipt_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/change_seller_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/edit_daily_row_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/fill_outbound_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/get_fill_candidates_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/get_fill_lots_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/get_day_receipts_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/get_stock_daily_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/move_daily_row_date_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/correct_daily_row_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/get_attach_lots_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/attach_daily_row_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/domain/usecases/retype_purchase_price_usecase.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/presentation/bloc/date_move_cubit.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/presentation/bloc/fill_flow_cubit.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/presentation/bloc/purchase_price_cubit.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/presentation/bloc/row_edit_cubit.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/presentation/bloc/row_fill_cubit.dart';
import 'package:flutter_oklyn_mobile/features/stock_daily/presentation/bloc/stock_daily_bloc.dart';
import 'package:flutter_oklyn_mobile/features/packing/data/datasources/packing_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/packing/data/repositories/packing_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/repositories/packing_repository.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/change_parcel_box_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/complete_parcel_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/get_box_candidates_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/get_packing_history_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/get_pending_parcels_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/lookup_packing_barcode_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/mark_parcel_unused_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/restore_parcel_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/domain/usecases/scan_parcel_usecase.dart';
import 'package:flutter_oklyn_mobile/features/packing/presentation/bloc/box_change_cubit.dart';
import 'package:flutter_oklyn_mobile/features/packing/presentation/bloc/packing_bloc.dart';
import 'package:flutter_oklyn_mobile/features/packing/presentation/bloc/packing_history_bloc.dart';
import 'package:flutter_oklyn_mobile/features/claim/data/datasources/claim_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/claim/data/repositories/claim_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/claim/domain/repositories/claim_repository.dart';
import 'package:flutter_oklyn_mobile/features/claim/domain/usecases/claim_usecase.dart';
import 'package:flutter_oklyn_mobile/features/claim/presentation/bloc/claim_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/data/datasources/inquiry_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/data/repositories/inquiry_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/domain/repositories/inquiry_repository.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/domain/usecases/inquiry_usecase.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/presentation/bloc/inquiry_list_bloc.dart';
import 'package:flutter_oklyn_mobile/features/inquiry/presentation/bloc/inquiry_detail_bloc.dart';
import 'package:flutter_oklyn_mobile/features/alert/data/datasources/alert_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/alert/data/repositories/alert_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/alert/domain/repositories/alert_repository.dart';
import 'package:flutter_oklyn_mobile/features/alert/domain/usecases/alert_usecase.dart';
import 'package:flutter_oklyn_mobile/features/alert/presentation/bloc/alert_feed_bloc.dart';
import 'package:flutter_oklyn_mobile/features/alert/presentation/bloc/alert_summary_bloc.dart';
import 'package:flutter_oklyn_mobile/features/master_product/data/datasources/listing_registration_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/master_product/data/datasources/master_api.dart';
import 'package:flutter_oklyn_mobile/features/master_product/data/datasources/master_product_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/master_product/data/datasources/master_support_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/master_product/data/repositories/master_product_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/repositories/master_product_repository.dart';
import 'package:flutter_oklyn_mobile/features/master_product/domain/usecases/master_product_usecase.dart';
import 'package:flutter_oklyn_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:flutter_oklyn_mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:flutter_oklyn_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:flutter_oklyn_mobile/features/dashboard/domain/usecases/dashboard_usecase.dart';
import 'package:flutter_oklyn_mobile/features/dashboard/presentation/bloc/dashboard_bloc.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  _registerAuthLocalServices();
  _registerNetworkServices();
  _registerAuthServices();
  _registerProductServices();
  _registerUserServices();
  _registerCategoryServices();
  _registerPackageServices();
  _registerCarrierRateServices();
  _registerCarrierServices();
  _registerSellerServices();
  _registerMarketplaceAccountServices();
  _registerCommissionRateServices();
  _registerProductListingServices();
  _registerShippingLabelServices();
  _registerOrderServices();
  _registerClaimServices();
  _registerInquiryServices();
  _registerAlertServices();
  _registerPurchaseListServices();
  _registerStockLedgerServices();
  _registerStockDailyServices();
  _registerPackingServices();
  _registerSettlementServices();
  _registerSalesServices();
  _registerSellerDebtServices();
  _registerDashboardServices();
  _registerMasterProductServices();
  _registerErrorHandling();
}

void _registerAuthLocalServices() {
  getIt.registerSingleton<AuthLocalDataSource>(
    AuthLocalDataSourceImpl(
      secureStorage: const FlutterSecureStorage(),
    ),
  );
}

void _registerNetworkServices() {
  getIt.registerSingleton<RequestInterceptor>(
    RequestInterceptor(authLocalDataSource: getIt<AuthLocalDataSource>()),
  );

  getIt.registerSingleton<DioClient>(
    DioClient(),
  );

  getIt<DioClient>().dio.interceptors.insert(
    0,
    getIt<RequestInterceptor>(),
  );
}

void _registerAuthServices() {
  // Data Sources
  getIt.registerSingleton<AuthRemoteDataSource>(
    AuthRemoteDataSourceImpl(dioClient: getIt<DioClient>()),
  );

  // Repository
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      localDataSource: getIt<AuthLocalDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerSingleton<LoginUseCase>(
    LoginUseCase(getIt<AuthRepository>()),
  );
  getIt.registerSingleton<LogoutUseCase>(
    LogoutUseCase(getIt<AuthRepository>()),
  );
  getIt.registerSingleton<GetCurrentUserUseCase>(
    GetCurrentUserUseCase(getIt<AuthRepository>()),
  );

  // AuthBloc
  getIt.registerSingleton<AuthBloc>(
    AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );
}

void _registerProductServices() {
  // Data Sources
  getIt.registerSingleton<ProductRemoteDataSource>(
    ProductRemoteDataSourceImpl(dioClient: getIt<DioClient>()),
  );

  // Repository
  getIt.registerSingleton<ProductRepository>(
    ProductRepositoryImpl(remoteDataSource: getIt<ProductRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerSingleton<GetProductsUseCase>(
    GetProductsUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<GetProductDetailUseCase>(
    GetProductDetailUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<RegisterProductUseCase>(
    RegisterProductUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<CheckBarcodeUseCase>(
    CheckBarcodeUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<ScanBarcodeFromImageUseCase>(
    ScanBarcodeFromImageUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<UpdateProductUseCase>(
    UpdateProductUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<DeleteProductUseCase>(
    DeleteProductUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<ProductImageUseCase>(
    ProductImageUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<GetPurchasePlacesUseCase>(
    GetPurchasePlacesUseCase(getIt<ProductRepository>()),
  );
  getIt.registerSingleton<ProductBarcodeUseCase>(
    ProductBarcodeUseCase(getIt<ProductRepository>()),
  );

  // ProductBloc as factory to allow fresh state per page
  getIt.registerFactory<ProductBloc>(
    () => ProductBloc(getProductsUseCase: getIt<GetProductsUseCase>()),
  );

  // ProductDetailBloc as factory to allow fresh state per page
  getIt.registerFactory<ProductDetailBloc>(
    () => ProductDetailBloc(
      getProductDetailUseCase: getIt<GetProductDetailUseCase>(),
      updateProductUseCase: getIt<UpdateProductUseCase>(),
      deleteProductUseCase: getIt<DeleteProductUseCase>(),
    ),
  );

  // ProductImageGalleryBloc as factory — one per product detail screen.
  getIt.registerFactory<ProductImageGalleryBloc>(
    () => ProductImageGalleryBloc(
      productImageUseCase: getIt<ProductImageUseCase>(),
    ),
  );

  // PurchasePlaceBloc as factory — 물품 등록·상세 화면이 각자 새 인스턴스를 받는다(FEATURE_2609_76).
  getIt.registerFactory<PurchasePlaceBloc>(
    () => PurchasePlaceBloc(
      getPurchasePlacesUseCase: getIt<GetPurchasePlacesUseCase>(),
    ),
  );

  // ProductRegisterBloc as factory to allow fresh state per page
  getIt.registerFactory<ProductRegisterBloc>(
    () => ProductRegisterBloc(
      registerProductUseCase: getIt<RegisterProductUseCase>(),
      checkBarcodeUseCase: getIt<CheckBarcodeUseCase>(),
      scanBarcodeFromImageUseCase: getIt<ScanBarcodeFromImageUseCase>(),
      productImageUseCase: getIt<ProductImageUseCase>(),
    ),
  );
}

void _registerUserServices() {
  // Data Sources
  getIt.registerSingleton<UserRemoteDataSource>(
    UserRemoteDataSourceImpl(getIt<DioClient>()),
  );

  // Repository
  getIt.registerSingleton<UserRepository>(
    UserRepositoryImpl(getIt<UserRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerSingleton<CheckEmailUseCase>(
    CheckEmailUseCase(getIt<UserRepository>()),
  );
  getIt.registerSingleton<CreateUserUseCase>(
    CreateUserUseCase(getIt<UserRepository>()),
  );
  getIt.registerSingleton<GetUsersUseCase>(
    GetUsersUseCase(getIt<UserRepository>()),
  );
  getIt.registerSingleton<UpdateUserUseCase>(
    UpdateUserUseCase(getIt<UserRepository>()),
  );

  // UserRegisterBloc as factory to allow fresh state per page
  getIt.registerFactory<UserRegisterBloc>(
    () => UserRegisterBloc(
      checkEmailUseCase: getIt<CheckEmailUseCase>(),
      createUserUseCase: getIt<CreateUserUseCase>(),
    ),
  );

  // UserManageBloc as factory to allow fresh state per page
  getIt.registerFactory<UserManageBloc>(
    () => UserManageBloc(
      getUsersUseCase: getIt<GetUsersUseCase>(),
    ),
  );

  // UserEditBloc as factory to allow fresh state per page
  getIt.registerFactory<UserEditBloc>(
    () => UserEditBloc(
      checkEmailUseCase: getIt<CheckEmailUseCase>(),
      updateUserUseCase: getIt<UpdateUserUseCase>(),
    ),
  );
}

void _registerPackageServices() {
  // Data Source
  getIt.registerSingleton<PackageRemoteDataSource>(
    PackageRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<PackageRepository>(
    PackageRepositoryImpl(remoteDataSource: getIt<PackageRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerSingleton<GetPackagesUseCase>(
    GetPackagesUseCase(repository: getIt<PackageRepository>()),
  );
  getIt.registerSingleton<CreatePackageUseCase>(
    CreatePackageUseCase(repository: getIt<PackageRepository>()),
  );
  getIt.registerSingleton<UpdatePackageUseCase>(
    UpdatePackageUseCase(repository: getIt<PackageRepository>()),
  );
  getIt.registerSingleton<DeletePackageUseCase>(
    DeletePackageUseCase(repository: getIt<PackageRepository>()),
  );

  // BLoC as factory to allow fresh state per page
  getIt.registerFactory<PackageListBloc>(
    () => PackageListBloc(getPackagesUseCase: getIt<GetPackagesUseCase>()),
  );

  // PackageCreateBloc as factory to allow fresh state per dialog
  getIt.registerFactory<PackageCreateBloc>(
    () => PackageCreateBloc(createPackageUseCase: getIt<CreatePackageUseCase>()),
  );

  // PackageDetailBloc as factory to allow fresh state per page
  getIt.registerFactory<PackageDetailBloc>(
    () => PackageDetailBloc(
      getPackagesUseCase: getIt<GetPackagesUseCase>(),
      updatePackageUseCase: getIt<UpdatePackageUseCase>(),
      deletePackageUseCase: getIt<DeletePackageUseCase>(),
    ),
  );
}

void _registerCarrierRateServices() {
  // Data Source
  getIt.registerSingleton<CarrierRateRemoteDataSource>(
    CarrierRateRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<CarrierRateRepository>(
    CarrierRateRepositoryImpl(remoteDataSource: getIt<CarrierRateRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerSingleton<GetCarrierRatesUseCase>(
    GetCarrierRatesUseCase(repository: getIt<CarrierRateRepository>()),
  );
  getIt.registerSingleton<GetCarrierRateUseCase>(
    GetCarrierRateUseCase(repository: getIt<CarrierRateRepository>()),
  );
  getIt.registerSingleton<CreateCarrierRateUseCase>(
    CreateCarrierRateUseCase(repository: getIt<CarrierRateRepository>()),
  );
  getIt.registerSingleton<UpdateCarrierRateUseCase>(
    UpdateCarrierRateUseCase(repository: getIt<CarrierRateRepository>()),
  );
  getIt.registerSingleton<DeleteCarrierRateUseCase>(
    DeleteCarrierRateUseCase(repository: getIt<CarrierRateRepository>()),
  );

  // BLoC as factory to allow fresh state per page
  getIt.registerFactory<CarrierRateListBloc>(
    () => CarrierRateListBloc(getCarrierRatesUseCase: getIt<GetCarrierRatesUseCase>()),
  );

  // CarrierRateCreateBloc as factory to allow fresh state per dialog
  getIt.registerFactory<CarrierRateCreateBloc>(
    () => CarrierRateCreateBloc(
      createCarrierRateUseCase: getIt<CreateCarrierRateUseCase>(),
      getCarriersUseCase: getIt<GetCarriersUseCase>(),
    ),
  );

  // CarrierRateDetailBloc as factory to allow fresh state per dialog
  getIt.registerFactory<CarrierRateDetailBloc>(
    () => CarrierRateDetailBloc(
      getCarrierRateUseCase: getIt<GetCarrierRateUseCase>(),
      updateCarrierRateUseCase: getIt<UpdateCarrierRateUseCase>(),
      deleteCarrierRateUseCase: getIt<DeleteCarrierRateUseCase>(),
      getCarriersUseCase: getIt<GetCarriersUseCase>(),
    ),
  );
}

void _registerCarrierServices() {
  // Data Source
  getIt.registerSingleton<CarrierRemoteDataSource>(
    CarrierRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<CarrierRepository>(
    CarrierRepositoryImpl(remoteDataSource: getIt<CarrierRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerSingleton<GetCarriersUseCase>(
    GetCarriersUseCase(repository: getIt<CarrierRepository>()),
  );
  getIt.registerSingleton<CreateCarrierUseCase>(
    CreateCarrierUseCase(repository: getIt<CarrierRepository>()),
  );
  getIt.registerSingleton<UpdateCarrierUseCase>(
    UpdateCarrierUseCase(repository: getIt<CarrierRepository>()),
  );
  getIt.registerSingleton<DeleteCarrierUseCase>(
    DeleteCarrierUseCase(repository: getIt<CarrierRepository>()),
  );
  getIt.registerSingleton<GetPlatformCodesUseCase>(
    GetPlatformCodesUseCase(repository: getIt<CarrierRepository>()),
  );
  getIt.registerSingleton<CreatePlatformCodeUseCase>(
    CreatePlatformCodeUseCase(repository: getIt<CarrierRepository>()),
  );
  getIt.registerSingleton<UpdatePlatformCodeUseCase>(
    UpdatePlatformCodeUseCase(repository: getIt<CarrierRepository>()),
  );
  getIt.registerSingleton<DeletePlatformCodeUseCase>(
    DeletePlatformCodeUseCase(repository: getIt<CarrierRepository>()),
  );

  // BLoC - CarrierListBloc as factory to allow fresh state per page
  getIt.registerFactory<CarrierListBloc>(
    () => CarrierListBloc(getCarriersUseCase: getIt<GetCarriersUseCase>()),
  );

  // CarrierFormBloc as factory to allow fresh state per page
  getIt.registerFactory<CarrierFormBloc>(
    () => CarrierFormBloc(
      createCarrierUseCase: getIt<CreateCarrierUseCase>(),
      updateCarrierUseCase: getIt<UpdateCarrierUseCase>(),
      deleteCarrierUseCase: getIt<DeleteCarrierUseCase>(),
    ),
  );

  // PlatformCodeBloc - factoryParam(carrierId) so each expanded section gets its own bloc
  getIt.registerFactoryParam<PlatformCodeBloc, int, void>(
    (carrierId, _) => PlatformCodeBloc(
      carrierId: carrierId,
      getPlatformCodesUseCase: getIt<GetPlatformCodesUseCase>(),
      createPlatformCodeUseCase: getIt<CreatePlatformCodeUseCase>(),
      updatePlatformCodeUseCase: getIt<UpdatePlatformCodeUseCase>(),
      deletePlatformCodeUseCase: getIt<DeletePlatformCodeUseCase>(),
    ),
  );
}

void _registerSellerServices() {
  // Data Source
  getIt.registerSingleton<SellerRemoteDataSource>(
    SellerRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<SellerRepository>(
    SellerRepositoryImpl(remoteDataSource: getIt<SellerRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerSingleton<GetSellersUseCase>(
    GetSellersUseCase(repository: getIt<SellerRepository>()),
  );
  getIt.registerSingleton<CreateSellerUseCase>(
    CreateSellerUseCase(repository: getIt<SellerRepository>()),
  );
  getIt.registerSingleton<GetSellerByIdUseCase>(
    GetSellerByIdUseCase(repository: getIt<SellerRepository>()),
  );
  getIt.registerSingleton<UpdateSellerUseCase>(
    UpdateSellerUseCase(repository: getIt<SellerRepository>()),
  );
  getIt.registerSingleton<DeleteSellerUseCase>(
    DeleteSellerUseCase(repository: getIt<SellerRepository>()),
  );

  // BLoC - SellerListBloc as singleton (shared across pages for list refresh)
  getIt.registerSingleton<SellerListBloc>(
    SellerListBloc(getSellersUseCase: getIt<GetSellersUseCase>()),
  );

  // SellerCreateBloc as factory to allow fresh state per page
  getIt.registerFactory<SellerCreateBloc>(
    () => SellerCreateBloc(createSellerUseCase: getIt<CreateSellerUseCase>()),
  );

  // SellerDetailBloc as factory to allow fresh state per page
  getIt.registerFactory<SellerDetailBloc>(
    () => SellerDetailBloc(
      getSellerByIdUseCase: getIt<GetSellerByIdUseCase>(),
      updateSellerUseCase: getIt<UpdateSellerUseCase>(),
      deleteSellerUseCase: getIt<DeleteSellerUseCase>(),
    ),
  );
}

void _registerMarketplaceAccountServices() {
  // Data Source
  getIt.registerSingleton<MarketplaceAccountRemoteDataSource>(
    MarketplaceAccountRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<MarketplaceAccountRepository>(
    MarketplaceAccountRepositoryImpl(
      remoteDataSource: getIt<MarketplaceAccountRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerSingleton<GetMarketplaceAccountsBySellerUseCase>(
    GetMarketplaceAccountsBySellerUseCase(repository: getIt<MarketplaceAccountRepository>()),
  );
  getIt.registerSingleton<CreateMarketplaceAccountUseCase>(
    CreateMarketplaceAccountUseCase(repository: getIt<MarketplaceAccountRepository>()),
  );
  getIt.registerSingleton<UpdateMarketplaceAccountUseCase>(
    UpdateMarketplaceAccountUseCase(repository: getIt<MarketplaceAccountRepository>()),
  );
  getIt.registerSingleton<DeleteMarketplaceAccountUseCase>(
    DeleteMarketplaceAccountUseCase(repository: getIt<MarketplaceAccountRepository>()),
  );

  // BLoC - factoryParam(sellerId) so each expanded SellerChannelSection gets its own bloc
  getIt.registerFactoryParam<MarketplaceAccountBloc, int, void>(
    (sellerId, _) => MarketplaceAccountBloc(
      sellerId: sellerId,
      getBySellerUseCase: getIt<GetMarketplaceAccountsBySellerUseCase>(),
      createUseCase: getIt<CreateMarketplaceAccountUseCase>(),
      updateUseCase: getIt<UpdateMarketplaceAccountUseCase>(),
      deleteUseCase: getIt<DeleteMarketplaceAccountUseCase>(),
    ),
  );
}

void _registerCommissionRateServices() {
  // Data Source
  getIt.registerSingleton<CommissionRateRemoteDataSource>(
    CommissionRateRemoteDataSourceImpl(getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<CommissionRateRepository>(
    CommissionRateRepositoryImpl(
      getIt<CommissionRateRemoteDataSource>(),
      getIt<CategoryRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerSingleton<GetCommissionRatesUseCase>(
    GetCommissionRatesUseCase(getIt<CommissionRateRepository>()),
  );
  getIt.registerSingleton<GetCommissionRateUseCase>(
    GetCommissionRateUseCase(getIt<CommissionRateRepository>()),
  );
  getIt.registerSingleton<CreateCommissionRateUseCase>(
    CreateCommissionRateUseCase(getIt<CommissionRateRepository>()),
  );
  getIt.registerSingleton<UpdateCommissionRateUseCase>(
    UpdateCommissionRateUseCase(getIt<CommissionRateRepository>()),
  );
  getIt.registerSingleton<DeleteCommissionRateUseCase>(
    DeleteCommissionRateUseCase(getIt<CommissionRateRepository>()),
  );

  // BLoC as factory to allow fresh state per page
  getIt.registerFactory<CommissionRateListBloc>(
    () => CommissionRateListBloc(getIt<GetCommissionRatesUseCase>()),
  );

  // CommissionRateCreateBloc as factory to allow fresh state per dialog
  getIt.registerFactory<CommissionRateCreateBloc>(
    () => CommissionRateCreateBloc(
      getIt<CreateCommissionRateUseCase>(),
      getIt<GetCategoriesUseCase>(),
    ),
  );

  // CommissionRateDetailBloc as factory to allow fresh state per page
  getIt.registerFactory<CommissionRateDetailBloc>(
    () => CommissionRateDetailBloc(
      getIt<GetCommissionRateUseCase>(),
      getIt<UpdateCommissionRateUseCase>(),
      getIt<DeleteCommissionRateUseCase>(),
      getIt<GetCategoriesUseCase>(),
    ),
  );
}

void _registerCategoryServices() {
  // Category Data Layer
  getIt.registerSingleton<CategoryRemoteDataSource>(
    CategoryRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Category Domain Layer
  getIt.registerSingleton<CategoryRepository>(
    CategoryRepositoryImpl(remoteDataSource: getIt<CategoryRemoteDataSource>()),
  );

  // Category Use Cases
  getIt.registerSingleton<GetCategoriesUseCase>(
    GetCategoriesUseCase(repository: getIt<CategoryRepository>()),
  );

  getIt.registerSingleton<GetCategoryUseCase>(
    GetCategoryUseCase(repository: getIt<CategoryRepository>()),
  );

  getIt.registerSingleton<DeleteCategoryUseCase>(
    DeleteCategoryUseCase(repository: getIt<CategoryRepository>()),
  );

  getIt.registerSingleton<UpdateCategoryUseCase>(
    UpdateCategoryUseCase(repository: getIt<CategoryRepository>()),
  );

  // Category Event BLoC - Singleton으로 등록 (모든 category BLoC이 공유)
  getIt.registerSingleton<CategoryEventBloc>(
    CategoryEventBloc(),
  );

  // Category Presentation Layer - CategoryEventBloc 주입
  getIt.registerFactory<CategoryListBloc>(
    () => CategoryListBloc(
      getCategoriesUseCase: getIt<GetCategoriesUseCase>(),
      categoryEventBloc: getIt<CategoryEventBloc>(),
    ),
  );

  getIt.registerFactory<CategoryDetailBloc>(
    () => CategoryDetailBloc(
      getCategoryUseCase: getIt<GetCategoryUseCase>(),
      updateCategoryUseCase: getIt<UpdateCategoryUseCase>(),
      deleteCategoryUseCase: getIt<DeleteCategoryUseCase>(),
      categoryEventBloc: getIt<CategoryEventBloc>(),
    ),
  );
}

void _registerProductListingServices() {
  // Data Source
  getIt.registerSingleton<ProductListingRemoteDataSource>(
    ProductListingRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<ProductListingRepository>(
    ProductListingRepositoryImpl(remoteDataSource: getIt<ProductListingRemoteDataSource>()),
  );

  // Use Case
  getIt.registerSingleton<ProductListingUseCase>(
    ProductListingUseCase(repository: getIt<ProductListingRepository>()),
  );

  // BLoC as factory to allow fresh state per page
  getIt.registerFactory<ProductListingCreateBloc>(
    () => ProductListingCreateBloc(
      productListingUseCase: getIt<ProductListingUseCase>(),
    ),
  );

  getIt.registerFactory<ProductListingListBloc>(
    () => ProductListingListBloc(
      productListingUseCase: getIt<ProductListingUseCase>(),
    ),
  );

  getIt.registerFactory<ProductListingDetailBloc>(
    () => ProductListingDetailBloc(
      productListingUseCase: getIt<ProductListingUseCase>(),
    ),
  );
}

// Shipping Label 은 Order 와 별개 도메인(백엔드 /api/admin/shipping-labels).
// 주문목록 다운로드(preview 페이지)·발송처리 다이얼로그가 사용한다.
void _registerShippingLabelServices() {
  // Data Source
  getIt.registerSingleton<ShippingLabelRemoteDataSource>(
    ShippingLabelRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<ShippingLabelRepository>(
    ShippingLabelRepositoryImpl(
      remoteDataSource: getIt<ShippingLabelRemoteDataSource>(),
    ),
  );

  // Use Case
  getIt.registerSingleton<ShippingLabelUseCase>(
    ShippingLabelUseCase(repository: getIt<ShippingLabelRepository>()),
  );

  // BLoC (V2 preview/편집) as factory to allow fresh state per page.
  // 판매자 드롭다운은 기존 seller 기능의 GetSellersUseCase 를 재사용한다.
  getIt.registerFactory<ShippingLabelPreviewBloc>(
    () => ShippingLabelPreviewBloc(
      useCase: getIt<ShippingLabelUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );

  // BLoC (주문 상세의 단건 시트) as factory — 페이지마다 접힘 상태로 시작.
  getIt.registerFactory<OrderSheetBloc>(
    () => OrderSheetBloc(useCase: getIt<ShippingLabelUseCase>()),
  );

  // BLoC (주문 상세의 단건 발송처리) as factory — 주문마다 새 인스턴스.
  // ⚠️ 싱글턴이면 이전 주문의 result 가 남아 입력이 잠긴 채로 열린다.
  getIt.registerFactory<ManualShipmentBloc>(
    () => ManualShipmentBloc(useCase: getIt<ShippingLabelUseCase>()),
  );

  // BLoC (예약 발송 현황·주문 상세 기록, FEATURE_2609_75) as factory — 진입마다 새로 조회.
  // [예약 취소]가 order 계층이라 OrderUseCase 도 받는다.
  getIt.registerFactory<ReservedShipmentBloc>(
    () => ReservedShipmentBloc(
      useCase: getIt<ShippingLabelUseCase>(),
      orderUseCase: getIt<OrderUseCase>(),
    ),
  );
}

void _registerOrderServices() {
  // Data Source
  getIt.registerSingleton<OrderRemoteDataSource>(
    OrderRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<OrderRepository>(
    OrderRepositoryImpl(remoteDataSource: getIt<OrderRemoteDataSource>()),
  );

  // Use Case
  getIt.registerSingleton<OrderUseCase>(
    OrderUseCase(repository: getIt<OrderRepository>()),
  );

  // BLoC as factory to allow fresh state per page.
  // 판매자 드롭다운은 기존 seller 기능의 GetSellersUseCase 를 재사용한다.
  getIt.registerFactory<OrderListBloc>(
    () => OrderListBloc(
      orderUseCase: getIt<OrderUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );

  // BLoC (발주처리 전송) as factory — 화면·주문마다 새 인스턴스.
  // ⚠️ 싱글턴이면 이전 화면의 result 가 남아 결과 SnackBar 가 다시 뜬다.
  getIt.registerFactory<OrderAcknowledgeBloc>(
    () => OrderAcknowledgeBloc(useCase: getIt<OrderUseCase>()),
  );

  // BLoC (주문 상태 갱신) as factory — 화면·주문마다 새 인스턴스.
  // ⚠️ 싱글턴이면 이전 화면의 result 가 남아 결과 SnackBar 가 다시 뜬다.
  getIt.registerFactory<OrderRefreshBloc>(
    () => OrderRefreshBloc(useCase: getIt<OrderUseCase>()),
  );

  // BLoC (발송 전 주문 취소) as factory — 화면·주문마다 새 인스턴스.
  // ⚠️ 싱글턴이면 이전 주문의 취소 결과·SnackBar 가 다음 주문에 다시 뜬다.
  getIt.registerFactory<OrderCancelBloc>(
    () => OrderCancelBloc(useCase: getIt<OrderUseCase>()),
  );

  // BLoC (11st cancel requests + seller return, FEATURE_2610_17) as factory —
  // a new instance per order detail, so one order's list never shows on the next.
  getIt.registerFactory<ElevenstOrderActionBloc>(
    () => ElevenstOrderActionBloc(useCase: getIt<OrderUseCase>()),
  );
  // FEATURE_2611_23 — the LotteON order-detail writes and the 「송장 수정」
  // sheet: a new instance per order detail / per sheet (R57).
  getIt.registerFactory<LotteonOrderActionBloc>(
    () => LotteonOrderActionBloc(useCase: getIt<OrderUseCase>()),
  );
  getIt.registerFactory<LotteonInvoiceEditCubit>(
    () => LotteonInvoiceEditCubit(
      orderUseCase: getIt<OrderUseCase>(),
      shippingLabelUseCase: getIt<ShippingLabelUseCase>(),
    ),
  );

  // BLoC (내부 발주처리·해제, FEATURE_2609_75) as factory — 화면·주문마다 새 인스턴스.
  // ⚠️ 싱글턴이면 이전 화면의 result 가 남아 결과 SnackBar 가 다시 뜬다.
  getIt.registerFactory<OrderInternalStageBloc>(
    () => OrderInternalStageBloc(useCase: getIt<OrderUseCase>()),
  );

  // BLoC (주문관리 설정, FEATURE_2609_75 / D12) as factory.
  getIt.registerFactory<OrderSettingBloc>(
    () => OrderSettingBloc(useCase: getIt<OrderUseCase>()),
  );

  // Cubit (shared order detail read + picked parcel chip, FEATURE_2611_07 /
  // D18) as factory — a new instance every time the detail opens.
  getIt.registerFactory<OrderDetailCubit>(
    () => OrderDetailCubit(useCase: getIt<OrderUseCase>()),
  );
}

void _registerClaimServices() {
  // Data Source
  getIt.registerSingleton<ClaimRemoteDataSource>(
    ClaimRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<ClaimRepository>(
    ClaimRepositoryImpl(remoteDataSource: getIt<ClaimRemoteDataSource>()),
  );

  // Use Case
  getIt.registerSingleton<ClaimUseCase>(
    ClaimUseCase(repository: getIt<ClaimRepository>()),
  );

  // BLoC as factory to allow fresh state per page.
  // 판매자 드롭다운은 seller 기능의 GetSellersUseCase, 동기화 대상은 order 기능의
  // OrderUseCase.getSyncTargets 를 재사용한다 — 클레임 전용 API 를 새로 만들지 않는다
  // (InquiryListBloc 등록과 같은 모양).
  getIt.registerFactory<ClaimListBloc>(
    () => ClaimListBloc(
      claimUseCase: getIt<ClaimUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
      orderUseCase: getIt<OrderUseCase>(),
    ),
  );
}

void _registerInquiryServices() {
  // Data Source
  getIt.registerSingleton<InquiryRemoteDataSource>(
    InquiryRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<InquiryRepository>(
    InquiryRepositoryImpl(remoteDataSource: getIt<InquiryRemoteDataSource>()),
  );

  // Use Case
  getIt.registerSingleton<InquiryUseCase>(
    InquiryUseCase(repository: getIt<InquiryRepository>()),
  );

  // BLoC as factory to allow fresh state per page.
  // 판매자 드롭다운은 seller 기능의 GetSellersUseCase, 채널(동기화 대상)은 order 기능의
  // OrderUseCase.getSyncTargets 를 재사용한다 — 문의 전용 API 를 새로 만들지 않는다.
  getIt.registerFactory<InquiryListBloc>(
    () => InquiryListBloc(
      inquiryUseCase: getIt<InquiryUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
      orderUseCase: getIt<OrderUseCase>(),
    ),
  );

  // ⚠️ 상세도 factory 다 — 싱글턴이면 이전 문의의 스레드가 다음 문의에 남는다.
  getIt.registerFactory<InquiryDetailBloc>(
    () => InquiryDetailBloc(inquiryUseCase: getIt<InquiryUseCase>()),
  );
}

void _registerAlertServices() {
  // Data Source
  getIt.registerSingleton<AlertRemoteDataSource>(
    AlertRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<AlertRepository>(
    AlertRepositoryImpl(remoteDataSource: getIt<AlertRemoteDataSource>()),
  );

  // Use Case
  getIt.registerSingleton<AlertUseCase>(
    AlertUseCase(repository: getIt<AlertRepository>()),
  );

  // 🔴 BLoC 도 싱글턴이다(이 저장소에서 유일한 예외) — 배지는 앱 전체가 같은 숫자를 봐야 하고,
  // Drawer 는 열릴 때마다 새로 빌드되므로 factory 로 두면 매번 0 에서 다시 시작해 깜빡인다.
  getIt.registerSingleton<AlertSummaryBloc>(
    AlertSummaryBloc(alertUseCase: getIt<AlertUseCase>()),
  );

  // ⚠️ 목록 BLoC 은 관례대로 factory 다(알림 화면 수명과 같이 간다) — 위 싱글턴과 헷갈리지 말 것.
  getIt.registerFactory<AlertFeedBloc>(
    () => AlertFeedBloc(alertUseCase: getIt<AlertUseCase>()),
  );
}

void _registerPurchaseListServices() {
  // Data Source
  getIt.registerSingleton<PurchaseListRemoteDataSource>(
    PurchaseListRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<PurchaseListRepository>(
    PurchaseListRepositoryImpl(
      remoteDataSource: getIt<PurchaseListRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerSingleton<GetPurchaseListUseCase>(
    GetPurchaseListUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<ExtractPurchaseListUseCase>(
    ExtractPurchaseListUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<RecordPurchaseUseCase>(
    RecordPurchaseUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<AdjustManualQtyUseCase>(
    AdjustManualQtyUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<GetCompletedPurchaseListUseCase>(
    GetCompletedPurchaseListUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<AddManualItemUseCase>(
    AddManualItemUseCase(repository: getIt<PurchaseListRepository>()),
  );
  // 최근 구매이력은 BLoC 이 아니라 입고 카드 위젯이 직접 부른다(PLAN 2609_29 D9).
  getIt.registerSingleton<GetRecentPurchasesUseCase>(
    GetRecentPurchasesUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<ChangeManualSellerUseCase>(
    ChangeManualSellerUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<DeleteManualItemUseCase>(
    DeleteManualItemUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<CheckPurchaseShareUseCase>(
    CheckPurchaseShareUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<GetStockLinkedUseCase>(
    GetStockLinkedUseCase(repository: getIt<PurchaseListRepository>()),
  );
  // FEATURE_2610_18: the receipt popup and the receipt sheet call these
  // themselves (not through PurchaseListBloc), like the recent purchases.
  getIt.registerSingleton<GetSellerCardsUseCase>(
    GetSellerCardsUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<CreateReceiptUseCase>(
    CreateReceiptUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<GetReceiptUseCase>(
    GetReceiptUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<UpdateReceiptUseCase>(
    UpdateReceiptUseCase(repository: getIt<PurchaseListRepository>()),
  );
  getIt.registerSingleton<AttachReceiptPhotoUseCase>(
    AttachReceiptPhotoUseCase(repository: getIt<PurchaseListRepository>()),
  );

  // 🔴 Singleton like AlertSummaryBloc (FEATURE_2610_09 D71): the drawer is
  // rebuilt on every opening and must not start from null again.
  getIt.registerSingleton<PurchaseSettingBloc>(
    PurchaseSettingBloc(getStockLinkedUseCase: getIt<GetStockLinkedUseCase>()),
  );

  // BLoC as factory to allow fresh state per page.
  // 판매자 드롭다운/주문동기화는 기존 seller/order 기능 usecase 를 재사용한다.
  getIt.registerFactory<PurchaseListBloc>(
    () => PurchaseListBloc(
      getPurchaseListUseCase: getIt<GetPurchaseListUseCase>(),
      extractPurchaseListUseCase: getIt<ExtractPurchaseListUseCase>(),
      getCompletedPurchaseListUseCase: getIt<GetCompletedPurchaseListUseCase>(),
      recordPurchaseUseCase: getIt<RecordPurchaseUseCase>(),
      adjustManualQtyUseCase: getIt<AdjustManualQtyUseCase>(),
      addManualItemUseCase: getIt<AddManualItemUseCase>(),
      changeManualSellerUseCase: getIt<ChangeManualSellerUseCase>(),
      deleteManualItemUseCase: getIt<DeleteManualItemUseCase>(),
      checkPurchaseShareUseCase: getIt<CheckPurchaseShareUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
      orderUseCase: getIt<OrderUseCase>(),
    ),
  );
}

/// 실물 재고 원장 (FEATURE_2609_28). 옛 재고 스택은 PLAN 2609_28 D21 로 제거됐다.
void _registerStockLedgerServices() {
  // Data Source
  getIt.registerSingleton<StockLedgerRemoteDataSource>(
    StockLedgerRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Repository
  getIt.registerSingleton<StockLedgerRepository>(
    StockLedgerRepositoryImpl(
      remoteDataSource: getIt<StockLedgerRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerSingleton<GetBalancesUseCase>(
    GetBalancesUseCase(repository: getIt<StockLedgerRepository>()),
  );
  getIt.registerSingleton<GetMovementsUseCase>(
    GetMovementsUseCase(repository: getIt<StockLedgerRepository>()),
  );
  getIt.registerSingleton<RecordMovementUseCase>(
    RecordMovementUseCase(repository: getIt<StockLedgerRepository>()),
  );
  getIt.registerSingleton<GetStockCandidatesUseCase>(
    GetStockCandidatesUseCase(repository: getIt<StockLedgerRepository>()),
  );
  getIt.registerSingleton<GetOutboundUseCase>(
    GetOutboundUseCase(repository: getIt<StockLedgerRepository>()),
  );
  getIt.registerSingleton<ConfirmOutboundUseCase>(
    ConfirmOutboundUseCase(repository: getIt<StockLedgerRepository>()),
  );
  getIt.registerSingleton<StockIntakeUseCase>(
    StockIntakeUseCase(repository: getIt<StockLedgerRepository>()),
  );
  getIt.registerSingleton<OutboundWorkUseCase>(
    OutboundWorkUseCase(repository: getIt<StockLedgerRepository>()),
  );
  getIt.registerSingleton<ClaimWorkUseCase>(
    ClaimWorkUseCase(repository: getIt<StockLedgerRepository>()),
  );

  // BLoC as factory — 재고 화면 3종이 각각 새 인스턴스를 받는다.
  // 판매자 드롭다운은 기존 seller 기능의 GetSellersUseCase 를 재사용한다.
  getIt.registerFactory<StockLedgerBloc>(
    () => StockLedgerBloc(
      getBalancesUseCase: getIt<GetBalancesUseCase>(),
      getMovementsUseCase: getIt<GetMovementsUseCase>(),
      recordMovementUseCase: getIt<RecordMovementUseCase>(),
      getStockCandidatesUseCase: getIt<GetStockCandidatesUseCase>(),
      getOutboundUseCase: getIt<GetOutboundUseCase>(),
      confirmOutboundUseCase: getIt<ConfirmOutboundUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );

  // 「입고 작업」 Cubit as factory — a new one for every screen visit.
  getIt.registerFactory<StockIntakeCubit>(
    () => StockIntakeCubit(
      stockIntakeUseCase: getIt<StockIntakeUseCase>(),
      productBarcodeUseCase: getIt<ProductBarcodeUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );
  getIt.registerFactory<OutboundWorkCubit>(
    () => OutboundWorkCubit(
      outboundWorkUseCase: getIt<OutboundWorkUseCase>(),
      stockIntakeUseCase: getIt<StockIntakeUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );
  // 「반품 재입고」 · 「교환 발송」 — the kind comes as param1 (FEATURE_2611_34).
  getIt.registerFactoryParam<ClaimWorkCubit, ClaimWorkKind, void>(
    (kind, _) => ClaimWorkCubit(
      kind: kind,
      claimWorkUseCase: getIt<ClaimWorkUseCase>(),
    ),
  );
}

/// 「일별 입출고 내역」 (FEATURE_2610_19 D119 · D121 · FEATURE_2611_01 D2 ·
/// D7). Sellers come from the seller feature's [GetSellersUseCase], cards
/// from the purchase list's [GetSellerCardsUseCase].
void _registerStockDailyServices() {
  getIt.registerSingleton<StockDailyRemoteDataSource>(
    StockDailyRemoteDataSource(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<StockDailyRepository>(
    StockDailyRepositoryImpl(
      remoteDataSource: getIt<StockDailyRemoteDataSource>(),
    ),
  );
  getIt.registerSingleton<GetStockDailyUseCase>(
    GetStockDailyUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<AssignReceiptUseCase>(
    AssignReceiptUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<AssignWithoutReceiptUseCase>(
    AssignWithoutReceiptUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<ChangeSellerUseCase>(
    ChangeSellerUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<RetypePurchasePriceUseCase>(
    RetypePurchasePriceUseCase(repository: getIt<StockDailyRepository>()),
  );
  // One per sheet (FEATURE_2611_16 / R13).
  getIt.registerFactory<PurchasePriceCubit>(
    () => PurchasePriceCubit(
      getSellerCardsUseCase: getIt<GetSellerCardsUseCase>(),
      retypePurchasePriceUseCase: getIt<RetypePurchasePriceUseCase>(),
    ),
  );
  getIt.registerSingleton<EditDailyRowUseCase>(
    EditDailyRowUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<GetDayReceiptsUseCase>(
    GetDayReceiptsUseCase(repository: getIt<StockDailyRepository>()),
  );
  // One per row sheet (FEATURE_2611_17 / R14).
  getIt.registerFactory<RowEditCubit>(
    () => RowEditCubit(
      getSellerCardsUseCase: getIt<GetSellerCardsUseCase>(),
      getDayReceiptsUseCase: getIt<GetDayReceiptsUseCase>(),
      editDailyRowUseCase: getIt<EditDailyRowUseCase>(),
    ),
  );
  getIt.registerSingleton<MoveDailyRowDateUseCase>(
    MoveDailyRowDateUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<CorrectDailyRowUseCase>(
    CorrectDailyRowUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<GetAttachLotsUseCase>(
    GetAttachLotsUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<AttachDailyRowUseCase>(
    AttachDailyRowUseCase(repository: getIt<StockDailyRepository>()),
  );
  // One per 「날짜 바꾸기」 sheet (FEATURE_2611_21 D9).
  getIt.registerFactory<DateMoveCubit>(
    () => DateMoveCubit(
      moveDailyRowDateUseCase: getIt<MoveDailyRowDateUseCase>(),
      correctDailyRowUseCase: getIt<CorrectDailyRowUseCase>(),
      getAttachLotsUseCase: getIt<GetAttachLotsUseCase>(),
      attachDailyRowUseCase: getIt<AttachDailyRowUseCase>(),
    ),
  );
  getIt.registerSingleton<GetFillCandidatesUseCase>(
    GetFillCandidatesUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<GetFillLotsUseCase>(
    GetFillLotsUseCase(repository: getIt<StockDailyRepository>()),
  );
  getIt.registerSingleton<FillOutboundUseCase>(
    FillOutboundUseCase(repository: getIt<StockDailyRepository>()),
  );
  // One per intake save and one per [입고로 채우기] sheet (FEATURE_2611_22 D3).
  getIt.registerFactory<FillFlowCubit>(
    () => FillFlowCubit(
      getFillCandidatesUseCase: getIt<GetFillCandidatesUseCase>(),
      fillOutboundUseCase: getIt<FillOutboundUseCase>(),
    ),
  );
  getIt.registerFactory<RowFillCubit>(
    () => RowFillCubit(
      getFillLotsUseCase: getIt<GetFillLotsUseCase>(),
      fillOutboundUseCase: getIt<FillOutboundUseCase>(),
    ),
  );
  getIt.registerFactory<StockDailyBloc>(
    () => StockDailyBloc(getStockDailyUseCase: getIt<GetStockDailyUseCase>()),
  );
}

/// 「포장 작업」 · 「포장 이력」 (FEATURE_2611_03 / PLAN D27). Boxes come from
/// the package feature's [GetPackagesUseCase].
void _registerPackingServices() {
  getIt.registerSingleton<PackingRemoteDataSource>(
    PackingRemoteDataSource(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<PackingRepository>(
    PackingRepositoryImpl(
      remoteDataSource: getIt<PackingRemoteDataSource>(),
    ),
  );
  getIt.registerSingleton<ScanParcelUseCase>(
    ScanParcelUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerSingleton<GetPendingParcelsUseCase>(
    GetPendingParcelsUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerSingleton<LookupPackingBarcodeUseCase>(
    LookupPackingBarcodeUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerSingleton<GetBoxCandidatesUseCase>(
    GetBoxCandidatesUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerSingleton<CompleteParcelUseCase>(
    CompleteParcelUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerSingleton<MarkParcelUnusedUseCase>(
    MarkParcelUnusedUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerSingleton<RestoreParcelUseCase>(
    RestoreParcelUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerSingleton<GetPackingHistoryUseCase>(
    GetPackingHistoryUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerSingleton<ChangeParcelBoxUseCase>(
    ChangeParcelBoxUseCase(repository: getIt<PackingRepository>()),
  );
  getIt.registerFactory<PackingBloc>(
    () => PackingBloc(
      getPendingParcelsUseCase: getIt<GetPendingParcelsUseCase>(),
      getPackagesUseCase: getIt<GetPackagesUseCase>(),
      scanParcelUseCase: getIt<ScanParcelUseCase>(),
      lookupPackingBarcodeUseCase: getIt<LookupPackingBarcodeUseCase>(),
      getBoxCandidatesUseCase: getIt<GetBoxCandidatesUseCase>(),
      completeParcelUseCase: getIt<CompleteParcelUseCase>(),
      markParcelUnusedUseCase: getIt<MarkParcelUnusedUseCase>(),
      restoreParcelUseCase: getIt<RestoreParcelUseCase>(),
      getPackingHistoryUseCase: getIt<GetPackingHistoryUseCase>(),
    ),
  );
  getIt.registerFactory<PackingHistoryBloc>(
    () => PackingHistoryBloc(
      getPackingHistoryUseCase: getIt<GetPackingHistoryUseCase>(),
    ),
  );
  // One per sheet (FEATURE_2611_06 / D16).
  getIt.registerFactory<BoxChangeCubit>(
    () => BoxChangeCubit(
      getPackagesUseCase: getIt<GetPackagesUseCase>(),
      createPackageUseCase: getIt<CreatePackageUseCase>(),
      changeParcelBoxUseCase: getIt<ChangeParcelBoxUseCase>(),
    ),
  );
}

/// 「정산관리」 screens (FEATURE_2610_20 / D18). Sellers come from the seller
/// feature's [GetSellersUseCase].
void _registerSettlementServices() {
  getIt.registerSingleton<SettlementRemoteDataSource>(
    SettlementRemoteDataSource(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<SettlementRepository>(
    SettlementRepositoryImpl(
      remoteDataSource: getIt<SettlementRemoteDataSource>(),
    ),
  );
  getIt.registerSingleton<SettlementUseCase>(
    SettlementUseCase(repository: getIt<SettlementRepository>()),
  );
  // Factories — every page gets a fresh state.
  getIt.registerFactory<PayoutListBloc>(
    () => PayoutListBloc(
      settlementUseCase: getIt<SettlementUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );
  getIt.registerFactoryParam<PayoutDetailBloc, int, void>(
    (payoutId, _) => PayoutDetailBloc(
      settlementUseCase: getIt<SettlementUseCase>(),
      payoutId: payoutId,
    ),
  );
}

/// 「매출」 screens (FEATURE_2610_20 / D26). Payouts come from
/// [SettlementUseCase], sellers from [GetSellersUseCase] — no sales copy of
/// either.
void _registerSalesServices() {
  getIt.registerSingleton<SalesRemoteDataSource>(
    SalesRemoteDataSource(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<SalesRepository>(
    SalesRepositoryImpl(remoteDataSource: getIt<SalesRemoteDataSource>()),
  );
  getIt.registerSingleton<SalesUseCase>(
    SalesUseCase(repository: getIt<SalesRepository>()),
  );
  // Factories — every page gets a fresh state.
  getIt.registerFactory<SalesSummaryBloc>(
    () => SalesSummaryBloc(
      salesUseCase: getIt<SalesUseCase>(),
      settlementUseCase: getIt<SettlementUseCase>(),
    ),
  );
  getIt.registerFactoryParam<ChannelSalesBloc, ChannelSalesState, void>(
    (initial, _) => ChannelSalesBloc(
      salesUseCase: getIt<SalesUseCase>(),
      initial: initial,
    ),
  );
  getIt.registerFactory<ProductProfitBloc>(
    () => ProductProfitBloc(
      salesUseCase: getIt<SalesUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );
  // One switch value per visit of the three sales routes (ShellRoute).
  getIt.registerFactory<SalesShippedOnlyCubit>(SalesShippedOnlyCubit.new);
  getIt.registerSingleton<ShippingCostRemoteDataSource>(
    ShippingCostRemoteDataSource(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<ShippingCostRepository>(
    ShippingCostRepositoryImpl(
      remoteDataSource: getIt<ShippingCostRemoteDataSource>(),
    ),
  );
  getIt.registerSingleton<ShippingCostUseCase>(
    ShippingCostUseCase(repository: getIt<ShippingCostRepository>()),
  );
  getIt.registerFactory<ShippingCostCubit>(
    () => ShippingCostCubit(useCase: getIt<ShippingCostUseCase>()),
  );
  getIt.registerFactory<ShippingCostUnknownCubit>(
    () => ShippingCostUnknownCubit(
      useCase: getIt<ShippingCostUseCase>(),
      orderUseCase: getIt<OrderUseCase>(),
    ),
  );
}

/// VAT switches · 「배송비 대납」 · seller debt calls (FEATURE_2612_10).
/// Sellers of the payer pick list come from [GetSellersUseCase].
void _registerSellerDebtServices() {
  getIt.registerSingleton<SellerDebtRemoteDataSource>(
    SellerDebtRemoteDataSource(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<SellerDebtRepository>(
    SellerDebtRepositoryImpl(
      remoteDataSource: getIt<SellerDebtRemoteDataSource>(),
    ),
  );
  getIt.registerSingleton<SellerDebtUseCase>(
    SellerDebtUseCase(repository: getIt<SellerDebtRepository>()),
  );
  // Factories — every widget gets a fresh state.
  getIt.registerFactory<ShippingVatCubit>(
    () => ShippingVatCubit(useCase: getIt<SellerDebtUseCase>()),
  );
  getIt.registerFactory<ShippingPayerCubit>(
    () => ShippingPayerCubit(
      useCase: getIt<SellerDebtUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );
  getIt.registerFactory<SellerDebtCubit>(
    () => SellerDebtCubit(useCase: getIt<SellerDebtUseCase>()),
  );
  getIt.registerFactory<SellerDebtMenuCubit>(
    () => SellerDebtMenuCubit(getSellersUseCase: getIt<GetSellersUseCase>()),
  );
}

/// Dashboard cards (FEATURE_2610_29 / D6). The card data come from the use
/// cases of their own features — no dashboard copy of them.
void _registerDashboardServices() {
  getIt.registerSingleton<DashboardRemoteDataSource>(
    DashboardRemoteDataSource(dio: getIt<DioClient>().dio),
  );
  getIt.registerSingleton<DashboardRepository>(
    DashboardRepositoryImpl(
      remoteDataSource: getIt<DashboardRemoteDataSource>(),
    ),
  );
  getIt.registerSingleton<DashboardUseCase>(
    DashboardUseCase(repository: getIt<DashboardRepository>()),
  );
  // Factory — a fresh state per dashboard entry.
  getIt.registerFactory<DashboardBloc>(
    () => DashboardBloc(
      dashboardUseCase: getIt<DashboardUseCase>(),
      getSellersUseCase: getIt<GetSellersUseCase>(),
    ),
  );
}

/// Six master product screens (FEATURE_2609_80). The three data sources share one request helper, [MasterApi].
/// Screens call only [MasterProductUseCase] — no BLoC is registered (PLAN R1).
void _registerMasterProductServices() {
  final api = MasterApi(dio: getIt<DioClient>().dio);
  getIt.registerSingleton<MasterProductRepository>(
    MasterProductRepositoryImpl(
      masterDataSource: MasterProductRemoteDataSource(api: api),
      listingDataSource: ListingRegistrationRemoteDataSource(api: api),
      supportDataSource: MasterSupportRemoteDataSource(api: api),
    ),
  );
  getIt.registerSingleton<MasterProductUseCase>(
    MasterProductUseCase(repository: getIt<MasterProductRepository>()),
  );
}

void _registerErrorHandling() {
  getIt.registerSingleton<ErrorInterceptor>(
    ErrorInterceptor(
      dio: getIt<DioClient>().dio,
      authRepository: getIt<AuthRepository>(),
      onLogoutRequired: () =>
          getIt<AuthBloc>().add(const SessionExpired()),
    ),
  );

  getIt<DioClient>().dio.interceptors.add(getIt<ErrorInterceptor>());
}

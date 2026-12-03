import 'package:flutter/material.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/app_sheet.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';
import '../../../shipping_label/data/models/carrier_option.dart';
import '../../../shipping_label/domain/usecases/shipping_label_usecase.dart';

/// Toast texts of a carrier pick — shared by the order detail and the
/// 「금액 모름」 list (FEATURE_2612_01 R13).
const String kParcelCarrierSaved = '택배사를 지정했습니다.';
const String kParcelCarrierSaveFailed = '택배사를 지정하지 못했습니다.';

/// What the sheet returned — carrierCode null = 「택배사 모름」 (D17).
class ParcelCarrierChoice {
  final String? carrierCode;

  const ParcelCarrierChoice(this.carrierCode);
}

/// Opens the carrier picker of one parcel and returns the choice.
///
/// **Purpose**: pick the carrier of a parcel whose carrier is 「택배사 모름」
/// or was picked by hand before (FEATURE_2612_01 D10 · D12 · D17).
/// **File**:
/// lib/features/order/presentation/widgets/parcel_carrier_sheet.dart
///
/// **Usage** (order detail `_ParcelListCard` · the 「금액 모름」 list (06)):
/// ```dart
/// final choice = await showParcelCarrierSheet(context,
///     platform: p, currentCode: parcel.carrierCode);
/// if (choice != null) await cubit.pickCarrier(id, choice.carrierCode);
/// ```
///
/// ⚠️ Only registered carriers of the order's market (D12).
/// ⚠️ null result = closed; ParcelCarrierChoice(null) = 「택배사 모름」.
/// ❌ Do not open it for a parcel whose carrierPickable is false — the server
/// refuses (400).
Future<ParcelCarrierChoice?> showParcelCarrierSheet(
  BuildContext context, {
  required String platform,
  required String? currentCode,
}) async {
  final result = await getIt<ShippingLabelUseCase>()
      .getCarrierOptions(platform: platform);
  if (!context.mounted) {
    return null;
  }
  final all = result.fold((_) => null, (list) => list);
  if (all == null) {
    showErrorToast(context, '택배사 목록을 불러오지 못했습니다.');
    return null;
  }
  final options = all.where((o) => o.registered).toList();
  return showAppSheet<ParcelCarrierChoice>(
    context,
    builder: (sheetContext) =>
        ParcelCarrierSheet(options: options, currentCode: currentCode),
  );
}

/// The list inside [showParcelCarrierSheet] — 「택배사 모름」 first, then
/// every registered carrier as 「name (code)」; ✓ marks the current value.
///
/// ❌ Do not open it directly — use [showParcelCarrierSheet].
class ParcelCarrierSheet extends StatelessWidget {
  final List<CarrierOption> options;
  final String? currentCode;

  const ParcelCarrierSheet({
    required this.options,
    required this.currentCode,
    super.key,
  });

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '택배사 고르기',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          ListTile(
            title: const Text('택배사 모름'),
            trailing: currentCode == null ? const Icon(Icons.check) : null,
            onTap: () =>
                Navigator.of(context).pop(const ParcelCarrierChoice(null)),
          ),
          for (final o in options)
            ListTile(
              title: Text('${o.carrierName} (${o.deliveryCompanyCode})'),
              trailing: o.deliveryCompanyCode == currentCode
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.of(context)
                  .pop(ParcelCarrierChoice(o.deliveryCompanyCode)),
            ),
          if (options.isEmpty)
            const Text('택배사 관리에 이 마켓 코드가 등록된 택배사가 없습니다.'),
        ],
      );
}

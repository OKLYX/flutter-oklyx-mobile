import 'package:flutter/material.dart';

/// Multi-line 「나머지 상자 송장」 input — one invoice number per line.
///
/// **Purpose**: extra parcel invoices kept only in our system; the market
/// gets the representative invoice alone. Used by the shipment form, the
/// 11st partial form, the stored-invoice dialog and the add form
/// (FEATURE_2611_35 D3 · D11 · D13 · D14).
/// **File**: lib/features/order/presentation/widgets/extra_invoice_field.dart
///
/// **Examples**:
/// ExtraInvoiceField(controller: _extraController, enabled: !locked)
/// parseInvoiceLines(_extraController.text) // value to send
///
/// ⚠️ The caller owns and disposes [controller].
/// ❌ Do not add a count or format check here (D18).
class ExtraInvoiceField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const ExtraInvoiceField({
    required this.controller,
    required this.enabled,
    super.key,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: TextInputType.multiline,
        minLines: 2,
        maxLines: 5,
        decoration: const InputDecoration(
          labelText: '나머지 상자 송장',
          hintText: '송장번호를 한 줄에 하나씩 입력하세요',
        ),
      );
}

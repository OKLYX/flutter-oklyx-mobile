import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';

import '../../domain/entities/seller_debt.dart';
import '../bloc/seller_debt_cubit.dart';

/// [단가 입력] · [단가 수정] sheet of one 「출고 차용」 line
/// (FEATURE_2612_10 D11) — the web `UnitPriceModal`: one purchase unit
/// price, 0 or more, never empty.
///
/// ⚠️ Opened with `showAppSheet` whose builder hands over the page's
/// `SellerDebtCubit` with `BlocProvider.value`.
class UnitPriceSheet extends StatefulWidget {
  final SellerDebtEntry entry;

  // ignore: always_put_required_named_parameters_first
  const UnitPriceSheet({super.key, required this.entry});

  @override
  State<UnitPriceSheet> createState() => _UnitPriceSheetState();
}

class _UnitPriceSheetState extends State<UnitPriceSheet> {
  final TextEditingController _price = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final unitPrice = widget.entry.unitPrice;
    _price.text = unitPrice == null ? '' : '$unitPrice';
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_submitting) {
      return;
    }
    final text = _price.text.trim();
    final price = num.tryParse(text);
    if (text.isEmpty || price == null || price < 0) {
      showErrorToast(context, '단가는 0 이상의 숫자여야 합니다.');
      return;
    }
    final id = widget.entry.id;
    if (id == null) {
      return;
    }
    _submitting = true;
    final error =
        await context.read<SellerDebtCubit>().fillUnitPrice(id, price);
    _submitting = false;
    if (!mounted) {
      return;
    }
    if (error == null) {
      showSuccessToast(context, '매입 단가를 저장했습니다.');
      Navigator.of(context).pop();
    } else {
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.entry.canFillPrice ? '단가 입력' : '단가 수정',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '${widget.entry.productName} · '
            '주문 ${widget.entry.orderNumber ?? '-'} · '
            '${widget.entry.quantity}개',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _price,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration:
                const InputDecoration(labelText: '매입 단가', suffixText: '원'),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('취소'),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _save, child: const Text('저장')),
            ],
          ),
        ],
      );
}

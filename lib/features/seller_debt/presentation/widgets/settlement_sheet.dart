import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:flutter_oklyn_mobile/shared/widgets/result_toast.dart';

import '../../domain/entities/seller_debt.dart';
import '../bloc/seller_debt_cubit.dart';

/// [돈으로 정리] sheet of one seller pair (FEATURE_2612_10 D11) — the web
/// `SettlementModal`: the paying seller (one of the pair; the other one
/// received it) · day · amount (1 won or more) · memo.
///
/// ⚠️ Opened with `showAppSheet` whose builder hands over the page's
/// `SellerDebtCubit` with `BlocProvider.value`.
class SettlementSheet extends StatefulWidget {
  final SellerDebtPair pair;

  // ignore: always_put_required_named_parameters_first
  const SettlementSheet({super.key, required this.pair});

  @override
  State<SettlementSheet> createState() => _SettlementSheetState();
}

class _SettlementSheetState extends State<SettlementSheet> {
  final TextEditingController _date = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _memo = TextEditingController();
  int? _payerId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _payerId = widget.pair.debtorId;
  }

  @override
  void dispose() {
    _date.dispose();
    _amount.dispose();
    _memo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_submitting) {
      return;
    }
    final payer = _payerId;
    if (payer == null) {
      showErrorToast(context, '돈을 낸 판매자를 고르세요.');
      return;
    }
    final amount = num.tryParse(_amount.text.trim());
    if (amount == null || amount < 1) {
      showErrorToast(context, '금액은 1원 이상이어야 합니다.');
      return;
    }
    final pair = widget.pair;
    final receiver =
        payer == pair.sellerAId ? pair.sellerBId : pair.sellerAId;
    final memo = _memo.text.trim();
    _submitting = true;
    final error = await context.read<SellerDebtCubit>().settle(
          payerSellerId: payer,
          receiverSellerId: receiver,
          settledOn: _date.text.trim(),
          amount: amount,
          memo: memo.isEmpty ? null : memo,
        );
    _submitting = false;
    if (!mounted) {
      return;
    }
    if (error == null) {
      showSuccessToast(context, '돈 정리를 기록했습니다.');
      Navigator.of(context).pop();
    } else {
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pair = widget.pair;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '돈으로 정리',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int?>(
          initialValue: pair.debtorId,
          decoration: const InputDecoration(labelText: '돈을 낸 판매자'),
          items: [
            const DropdownMenuItem<int?>(child: Text('선택')),
            DropdownMenuItem<int?>(
                value: pair.sellerAId, child: Text(pair.sellerAName)),
            DropdownMenuItem<int?>(
                value: pair.sellerBId, child: Text(pair.sellerBName)),
          ],
          onChanged: (value) => _payerId = value,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _date,
          decoration: const InputDecoration(labelText: '날짜'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _amount,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: '금액'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _memo,
          maxLength: 500,
          decoration: const InputDecoration(labelText: '메모'),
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
}

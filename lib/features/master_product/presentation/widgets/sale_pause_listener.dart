import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_oklyn_mobile/config/router/app_router.dart';
import 'package:flutter_oklyn_mobile/core/di/service_locator.dart';
import 'package:flutter_oklyn_mobile/core/network/sale_pause_notifier.dart';
import '../../domain/usecases/master_product_usecase.dart';
import '../logic/master_stock_format.dart';
import '../utils/failure_text.dart';

/// App-wide 「다시 팔기」 dialog (FEATURE_2612_13 / D66 · R7) — web twin
/// `SalePauseResumeDialog`.
///
/// **Purpose**: after a human save that raised a product stock, the server
/// lists the channel options still paused; this asks whether to sell them
/// again (E14) from whatever screen made the save.
/// **File**: lib/features/master_product/presentation/widgets/
///   sale_pause_listener.dart
///
/// **Usage** (once, in `main.dart` `builder`):
/// ```dart
/// builder: (context, child) =>
///     SalePauseListener(child: child ?? const SizedBox.shrink()),
/// ```
///
/// ⚠️ Any close of the dialog (buttons, back, tap outside) empties
///    [SalePauseNotifier] — it opens again only on the next raising save.
/// ❌ Do not open this dialog from a screen or read `pausedOptions` there.
class SalePauseListener extends StatefulWidget {
  final Widget child;

  const SalePauseListener({required this.child, super.key});

  @override
  State<SalePauseListener> createState() => _SalePauseListenerState();
}

class _SalePauseListenerState extends State<SalePauseListener> {
  final SalePauseNotifier _notifier = SalePauseNotifier.instance;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _notifier.addListener(_onChanged);
  }

  @override
  void dispose() {
    _notifier.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (_notifier.value.isEmpty || _open) {
      return;
    }
    unawaited(_show(_notifier.value));
  }

  Future<void> _show(List<Object?> raw) async {
    final useCase = getIt<MasterProductUseCase>();
    final parsed = await useCase.pausedOptionsFromRaw(raw);
    final options = parsed.toNullable();
    final dialogContext = AppRouter.rootNavigatorKey.currentContext;
    if (options == null || options.isEmpty || dialogContext == null) {
      _notifier.clear();
      return;
    }
    if (_open || !dialogContext.mounted) {
      return;
    }
    _open = true;
    var busy = false;
    var error = '';
    await showDialog<void>(
      context: dialogContext,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final scheme = Theme.of(context).colorScheme;
          Future<void> resume() async {
            setDialogState(() {
              busy = true;
              error = '';
            });
            final res = await useCase.clearSalePauses(
              [for (final o in options) o.listingOptionId],
            );
            if (!context.mounted) {
              return;
            }
            res.fold(
              (f) => setDialogState(() {
                error = failureText(f, '저장에 실패했습니다.');
                busy = false;
              }),
              (_) => Navigator.of(context).pop(),
            );
          }

          return AlertDialog(
            title: const Text('다시 팔기'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pausedOptionsQuestion(options)),
                  if (error.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(error, style: TextStyle(color: scheme.error)),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.of(context).pop(),
                child: const Text('그대로 두기'),
              ),
              TextButton(
                onPressed: busy ? null : resume,
                child: const Text('다시 팔기'),
              ),
            ],
          );
        },
      ),
    );
    _open = false;
    _notifier.clear();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

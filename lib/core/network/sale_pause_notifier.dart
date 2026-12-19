import 'package:flutter/foundation.dart';

/// Holds the raw `pausedOptions` list of the last human save that raised a
/// product stock (FEATURE_2612_13 / D66 · R7).
///
/// **Purpose**: the bridge between `SalePauseInterceptor` (network) and the
/// app-wide 「다시 팔기」 dialog (`SalePauseListener`, master_product).
/// **File**: lib/core/network/sale_pause_notifier.dart
///
/// **Usage**:
/// ```dart
/// SalePauseNotifier.instance.show(body['pausedOptions'] as List<Object?>);
/// SalePauseNotifier.instance.addListener(_onChanged);
/// SalePauseNotifier.instance.clear();
/// ```
///
/// ⚠️ Raw JSON only — core never imports a feature; the listener turns the
/// list into typed lines through the master use case.
/// ❌ Do not show a dialog from here or read this list on a screen.
class SalePauseNotifier extends ValueNotifier<List<Object?>> {
  SalePauseNotifier._() : super(const []);

  /// The one instance (interceptor and listener share it).
  static final SalePauseNotifier instance = SalePauseNotifier._();

  /// Appends [raw] to the current list; an empty list is ignored.
  void show(List<Object?> raw) {
    if (raw.isEmpty) {
      return;
    }
    value = [...value, ...raw];
  }

  /// Empties the list (dialog closed).
  void clear() {
    value = const [];
  }
}

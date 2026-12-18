import 'package:dio/dio.dart';
import 'package:flutter_oklyn_mobile/core/network/sale_pause_notifier.dart';

/// FEATURE_2612_13 / D66 · R7: a response whose body carries a non-empty
/// top-level `pausedOptions` list (a human save that raised a product stock)
/// hands that list to [SalePauseNotifier]. The body passes on unchanged.
class SalePauseInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final data = response.data;
    if (data is Map) {
      final paused = data['pausedOptions'];
      if (paused is List && paused.isNotEmpty) {
        SalePauseNotifier.instance.show(List<Object?>.of(paused));
      }
    }
    handler.next(response);
  }
}

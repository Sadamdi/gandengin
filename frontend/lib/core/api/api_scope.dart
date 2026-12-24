import 'package:flutter/widgets.dart';

import 'api_client.dart';

/// Membagikan satu [ApiClient] ke semua layar.
class ApiScope extends InheritedWidget {
  const ApiScope({required this.client, required super.child, super.key});

  final ApiClient client;

  static ApiClient of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ApiScope>();
    assert(scope != null, 'ApiScope tidak ditemukan');
    return scope!.client;
  }

  @override
  bool updateShouldNotify(ApiScope oldWidget) => client != oldWidget.client;
}

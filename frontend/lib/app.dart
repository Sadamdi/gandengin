import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/api/api_client.dart';
import 'core/api/api_scope.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';

class GandenginApp extends StatefulWidget {
  const GandenginApp({this.apiClient, super.key});

  /// Diisi saat tes. Kosongkan untuk memakai server dari AppConfig.
  final ApiClient? apiClient;

  @override
  State<GandenginApp> createState() => _GandenginAppState();
}

class _GandenginAppState extends State<GandenginApp> {
  late final GoRouter _router = createRouter();
  late final ApiClient _api = widget.apiClient ?? ApiClient();

  @override
  void dispose() {
    _router.dispose();
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ApiScope(
      client: _api,
      child: MaterialApp.router(
        title: 'Gandengin',
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        routerConfig: _router,
      ),
    );
  }
}

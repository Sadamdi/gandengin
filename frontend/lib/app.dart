import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/api/api_client.dart';
import 'core/app_scope.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/art.dart';
import 'core/widgets/status_bar.dart';

class GandenginApp extends StatefulWidget {
  const GandenginApp({this.services, this.animateSplash = true, super.key});

  /// Diisi saat tes. Kosongkan untuk memakai server dari AppConfig.
  final AppServices? services;
  final bool animateSplash;

  @override
  State<GandenginApp> createState() => _GandenginAppState();
}

class _GandenginAppState extends State<GandenginApp> {
  late final AppServices _services =
      widget.services ?? AppServices(api: ApiClient());
  late final GoRouter _router = createRouter(
    _services.session,
    _services.intro,
    animateSplash: widget.animateSplash,
  );

  @override
  void initState() {
    super.initState();
    _services.session.restore();
    _services.theme.load();
    _services.intro.load();
    _services.sharedText.listen();
    _services.reminders.listen();
  }

  /// Gambar Beranda disiapkan selama layar pembuka, supaya tidak muncul telat.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final art in const [
      Art.kios,
      Art.komisi,
      Art.dapur,
      Art.kulit,
      Art.makanan,
      Art.fesyen,
    ]) {
      precacheImage(AssetImage(art.path), context);
    }
  }

  @override
  void dispose() {
    _router.dispose();
    _services.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
    services: _services,
    child: ValueListenableBuilder(
      valueListenable: _services.theme,
      builder: (_, mode, _) => MaterialApp.router(
        title: 'Gandengin',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: mode,
        locale: const Locale('id'),
        supportedLocales: const [Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: _router,
        builder: (_, child) => StatusBarStyle(child: child!),
      ),
    ),
  );
}

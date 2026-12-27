import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../app_scope.dart';
import 'motion.dart';
import 'pieces.dart';
import 'state_view.dart';

/// Memuat data, lalu memuat ulang tanpa berkedip setiap kali data berubah.
/// Isi lama tetap tampil selama yang baru diambil.
class LiveQuery<T> extends StatefulWidget {
  const LiveQuery({
    required this.load,
    required this.builder,
    this.queryKey,
    this.initial,
    this.placeholder = const LoadingView(),
    super.key,
  });

  final Future<T> Function(AppServices services) load;
  final Widget Function(BuildContext context, T data, LiveQueryState<T> query)
  builder;

  /// Berganti nilai berarti pertanyaannya berbeda, jadi isi lama dibuang.
  final Object? queryKey;

  /// Isi yang sudah diketahui layar sebelumnya, ditampilkan sambil memuat.
  final T? initial;

  /// Kerangka yang tampil sebelum data pertama datang.
  final Widget placeholder;

  @override
  State<LiveQuery<T>> createState() => LiveQueryState<T>();
}

class LiveQueryState<T> extends State<LiveQuery<T>> {
  late final AppServices _services;
  T? _data;
  Object? _error;
  bool _hasData = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _data = widget.initial;
    _hasData = _data != null;
    _services = AppScope.of(context)..changes.addListener(refresh);
    refresh();
  }

  @override
  void didUpdateWidget(LiveQuery<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.queryKey != widget.queryKey) {
      _hasData = false;
      _error = null;
      refresh();
    }
  }

  @override
  void dispose() {
    _services.changes.removeListener(refresh);
    super.dispose();
  }

  Future<void> refresh() async {
    final request = ++_request;
    try {
      final data = await widget.load(_services);
      if (!mounted || request != _request) return;
      setState(() {
        _data = data;
        _hasData = true;
        _error = null;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      final cause = _cause(error);
      setState(() => _error = cause);
      if (_hasData) showMessage(context, ApiException.describe(cause));
    }
  }

  /// Beberapa permintaan sekaligus membungkus galatnya. Yang ditampilkan adalah
  /// sebab pertamanya.
  static Object _cause(Object error) => switch (error) {
    ParallelWaitError(errors: (final AsyncError? a, final AsyncError? b)) =>
      (a ?? b)?.error ?? error,
    ParallelWaitError(
      errors: (final AsyncError? a, final AsyncError? b, final AsyncError? c),
    ) =>
      (a ?? b ?? c)?.error ?? error,
    _ => error,
  };

  void _retry() {
    setState(() => _error = null);
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final (key, child) = _hasData
        ? ('isi', widget.builder(context, _data as T, this))
        : _error != null
        ? ('galat', StateView.error(_error!, _retry))
        : ('memuat', widget.placeholder);
    return Swap(
      covers: true,
      child: ColoredBox(
        key: ValueKey((key, widget.queryKey)),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: child,
      ),
    );
  }
}

/// Pesan singkat di bawah layar. Naik di atas [BottomActions] kalau ada, supaya
/// tombolnya tetap bisa ditekan. Isi [leaving] kalau halamannya akan ditutup.
void showMessage(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  bool leaving = false,
}) {
  if (SheetMessages.maybeOf(context) case final sheet? when !leaving) {
    return sheet.show(message);
  }
  final lift = leaving ? 0.0 : _actionsHeight(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        margin: EdgeInsets.fromLTRB(16, 0, 16, 10 + lift),
      ),
    );
}

double _actionsHeight(BuildContext context) {
  var height = 0.0;
  void visit(Element element) {
    if (height > 0) return;
    if (element.widget is BottomActions) {
      height = (element.renderObject! as RenderBox).size.height;
    } else {
      element.visitChildElements(visit);
    }
  }

  ModalRoute.of(context)?.subtreeContext?.visitChildElements(visit);
  // Tepi aman sudah dihitung Scaffold.
  return height == 0 ? 0 : height - MediaQuery.viewPaddingOf(context).bottom;
}

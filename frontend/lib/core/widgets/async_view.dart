import 'package:flutter/material.dart';

import '../api/api_client.dart';

/// Menampilkan keadaan memuat, gagal, kosong, dan berhasil dengan cara yang
/// sama di semua layar.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    required this.future,
    required this.builder,
    required this.onRetry,
    this.isEmpty,
    this.emptyMessage = 'Belum ada data.',
    super.key,
  });

  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback onRetry;
  final bool Function(T data)? isEmpty;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
          );
        }
        if (snapshot.error case final error?) {
          return _Message(
            text: error is ApiException
                ? error.message
                : 'Data tidak bisa ditampilkan.',
            action: FilledButton(
              onPressed: onRetry,
              child: const Text('Coba lagi'),
            ),
          );
        }
        final data = snapshot.data as T;
        if (isEmpty?.call(data) ?? false) return _Message(text: emptyMessage);
        return builder(context, data);
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(text, textAlign: TextAlign.center),
            ?action,
          ],
        ),
      ),
    );
  }
}

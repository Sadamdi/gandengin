import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Teks yang dikirim aplikasi lain lewat Bagikan, atau lewat "Cek klaim" di
/// menu pilihan teks Android. Null berarti tidak ada yang menunggu dibuka.
class SharedText extends ValueNotifier<String?> {
  SharedText() : super(null);

  static const channel = MethodChannel('gandengin/teks');

  Future<void> listen() async {
    channel.setMethodCallHandler((call) async => _receive(call.arguments));
    try {
      _receive(await channel.invokeMethod<String>('ambil'));
    } on MissingPluginException {
      // Hanya ada di Android.
    }
  }

  void _receive(Object? text) {
    if (text is String && text.trim().isNotEmpty) value = text.trim();
  }

  /// Mengambil teksnya sekali saja.
  String? take() {
    final text = value;
    value = null;
    return text;
  }
}

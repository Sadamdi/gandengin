import 'package:flutter/services.dart';

class DeepLinkBridge {
  static const _channel = MethodChannel('gandengin/deep_link');

  Future<void> listen(void Function(Uri uri) onUri) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'url' && call.arguments is String) {
        onUri(Uri.parse(call.arguments as String));
      }
    });
    try {
      final value = await _channel.invokeMethod<String>('initial');
      if (value != null && value.isNotEmpty) onUri(Uri.parse(value));
    } on MissingPluginException {
      // Web and widget tests do not provide the Android channel.
    } on PlatformException {
      // A platform without deep-link support still uses the refresh action.
    }
  }
}

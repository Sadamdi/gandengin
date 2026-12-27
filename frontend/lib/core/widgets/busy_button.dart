import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../theme/app_colors.dart';
import 'live_query.dart';
import 'pieces.dart';

enum ButtonLook { filled, soft, outlined }

/// Tombol yang menunggu [onPressed] selesai. Tidak bisa ditekan dua kali, dan
/// menampilkan pesan kalau server menolak.
class BusyButton extends StatefulWidget {
  const BusyButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.look = ButtonLook.filled,
    this.onError,
    super.key,
  });

  final String label;
  final Future<void> Function()? onPressed;
  final IconData? icon;
  final ButtonLook look;
  final void Function(Object error)? onError;

  @override
  State<BusyButton> createState() => BusyButtonState();
}

class BusyButtonState extends State<BusyButton> {
  bool _busy = false;

  /// Menekan tombol dari tempat lain, misalnya tombol selesai di papan ketik.
  void press() {
    if (!_busy && widget.onPressed != null) _run();
  }

  Future<void> _run() async {
    setState(() => _busy = true);
    SheetMessages.maybeOf(context)?.clear();
    try {
      await widget.onPressed!();
    } catch (error) {
      if (!mounted) return;
      if (widget.onError case final onError?) {
        onError(error);
      } else {
        showMessage(context, ApiException.describe(error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = _busy || widget.onPressed == null ? null : _run;
    final c = context.colors;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_busy) ...[
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 3, color: c.muted),
          ),
          const SizedBox(width: 10),
        ] else if (widget.icon case final icon?) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(widget.label, textAlign: TextAlign.center)),
      ],
    );
    return switch (widget.look) {
      ButtonLook.filled => FilledButton(onPressed: onPressed, child: child),
      ButtonLook.soft => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: c.primarySoft,
          foregroundColor: c.primary,
        ),
        child: child,
      ),
      ButtonLook.outlined => OutlinedButton(onPressed: onPressed, child: child),
    };
  }
}

/// Tindakan menghapus. Ketukan pertama meminta kepastian, yang kedua menjalankan.
class DangerTextButton extends StatefulWidget {
  const DangerTextButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final Future<void> Function() onPressed;

  @override
  State<DangerTextButton> createState() => _DangerTextButtonState();
}

class _DangerTextButtonState extends State<DangerTextButton> {
  bool _sure = false, _busy = false;

  Future<void> _press() async {
    if (!_sure) return setState(() => _sure = true);
    setState(() => _busy = true);
    try {
      await widget.onPressed();
    } catch (error) {
      if (mounted) showMessage(context, ApiException.describe(error));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _sure = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: _busy ? null : _press,
    style: TextButton.styleFrom(foregroundColor: context.colors.danger),
    child: Text(_sure ? 'Ketuk sekali lagi untuk menghapus' : widget.label),
  );
}

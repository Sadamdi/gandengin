import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum TagTone { neutral, good, wait, bad, solid }

/// Label status. Selalu berisi teks, warnanya hanya penguat.
class Tag extends StatelessWidget {
  const Tag(this.label, {this.icon, this.tone = TagTone.neutral, super.key});

  final String label;
  final IconData? icon;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground) = switch (tone) {
      TagTone.neutral => (Colors.transparent, c.muted),
      TagTone.good => (c.primarySoft, c.primary),
      TagTone.wait => (c.actionSoft, c.onActionSoft),
      TagTone.bad => (c.dangerSoft, c.danger),
      TagTone.solid => (c.primary, c.onPrimary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
        // Selalu bergaris tepi supaya tinggi semua label sama.
        border: Border.all(
          color: tone == TagTone.neutral ? c.line : background,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: context.text.labelMedium!.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Isian dengan label di atasnya.
class LabeledField extends StatelessWidget {
  const LabeledField({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: context.text.titleSmall),
      const SizedBox(height: 6),
      Semantics(label: label, child: child),
    ],
  );
}

/// Catatan dengan ikon di kiri.
class Note extends StatelessWidget {
  const Note(this.message, {this.tone = TagTone.neutral, this.icon, super.key});

  final String message;
  final TagTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground) = switch (tone) {
      TagTone.neutral => (Colors.transparent, c.muted),
      TagTone.good || TagTone.solid => (c.primarySoft, c.ink),
      TagTone.wait => (c.actionSoft, c.onActionSoft),
      TagTone.bad => (c.dangerSoft, c.ink),
    };
    return Container(
      padding: tone == TagTone.neutral
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? Icons.info_rounded, size: 20, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: context.text.bodyMedium!.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol yang menempel di bawah layar, di atas papan ketik dan tepi aman.
class BottomActions extends StatelessWidget {
  const BottomActions({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.background,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: children,
        ),
      ),
    ),
  );
}

/// Jarak isi halaman tanpa tab. Ujungnya tidak tertutup tombol navigasi HP.
EdgeInsets pagePadding(BuildContext context) =>
    EdgeInsets.fromLTRB(20, 4, 20, 32 + MediaQuery.paddingOf(context).bottom);

/// Lembar bawah yang naik mengikuti papan ketik.
Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: SheetMessages(child: Builder(builder: builder)),
        ),
      ),
    );

/// Tempat pesan di lembar bawah. Pesan singkat milik halaman muncul di balik
/// lembarnya, jadi tidak akan terbaca.
class SheetMessages extends StatefulWidget {
  const SheetMessages({required this.child, super.key});

  final Widget child;

  static SheetMessagesState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<SheetMessagesState>();

  @override
  State<SheetMessages> createState() => SheetMessagesState();
}

class SheetMessagesState extends State<SheetMessages> {
  final _note = GlobalKey();
  String? _message;

  void show(String message) {
    setState(() => _message = message);
    // Di layar kecil pesannya bisa berada di bawah papan ketik.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_note.currentContext case final note?) {
        Scrollable.ensureVisible(
          note,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  void clear() {
    if (_message != null) setState(() => _message = null);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      widget.child,
      if (_message case final message?)
        Padding(
          key: _note,
          padding: const EdgeInsets.only(top: 12),
          child: Semantics(
            liveRegion: true,
            child: Note(message, tone: TagTone.bad, icon: Icons.error_rounded),
          ),
        ),
    ],
  );
}

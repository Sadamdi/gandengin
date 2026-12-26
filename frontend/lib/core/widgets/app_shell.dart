import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_scope.dart';
import '../theme/app_colors.dart';
import 'motion.dart';

/// Lima tujuan utama. Angka di Persetujuan adalah satu-satunya jingga di sini,
/// karena hanya itu yang menunggu pengguna.
class AppShell extends StatefulWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final AppServices _services;
  int _waiting = 0;

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context)..changes.addListener(_countWaiting);
    _countWaiting();
    _services.sharedText.addListener(_openShared);
    _services.reminders.addListener(_openReminder);
    // Aplikasi bisa dibuka langsung oleh teks yang dibagikan atau pengingat.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openShared();
      _openReminder();
    });
  }

  @override
  void dispose() {
    _services.changes.removeListener(_countWaiting);
    _services.sharedText.removeListener(_openShared);
    _services.reminders.removeListener(_openReminder);
    super.dispose();
  }

  void _openShared() {
    if (!mounted) return;
    if (_services.sharedText.take() case final text?) {
      context.push('/cek-caption', extra: text);
    }
  }

  void _openReminder() {
    if (!mounted) return;
    if (_services.reminders.take() case final id?) context.push('/naskah/$id');
  }

  Future<void> _countWaiting() async {
    try {
      final pending = await _services.approvals.pending();
      if (mounted) setState(() => _waiting = pending.length);
    } on Exception {
      // Angka lama tetap dipakai. Layarnya sendiri yang menjelaskan galat.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Ikonnya melompat kalau ada keputusan baru yang ditunggu.
    final approvals = Pop(
      key: ValueKey(_waiting),
      child: Badge(
        isLabelVisible: _waiting > 0,
        label: Text('$_waiting'),
        backgroundColor: c.action,
        textColor: c.onAction,
        child: const Icon(Icons.how_to_reg_rounded),
      ),
    );
    final shell = widget.shell;
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_rounded),
              selectedIcon: Pop(child: Icon(Icons.home_rounded)),
              label: 'Beranda',
            ),
            const NavigationDestination(
              icon: Icon(Icons.travel_explore_rounded),
              selectedIcon: Pop(child: Icon(Icons.travel_explore_rounded)),
              label: 'Cari',
            ),
            const NavigationDestination(
              icon: Icon(Icons.movie_rounded),
              selectedIcon: Pop(child: Icon(Icons.movie_rounded)),
              label: 'Studio',
            ),
            NavigationDestination(icon: approvals, label: 'Izin'),
            const NavigationDestination(
              icon: Icon(Icons.savings_rounded),
              selectedIcon: Pop(child: Icon(Icons.savings_rounded)),
              label: 'Komisi',
            ),
          ],
        ),
      ),
    );
  }
}

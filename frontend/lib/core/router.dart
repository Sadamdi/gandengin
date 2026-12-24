import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/approvals/approvals_page.dart';
import '../features/discover/discover_page.dart';
import '../features/home/home_page.dart';
import '../features/studio/studio_page.dart';
import 'widgets/app_shell.dart';

GoRouter createRouter() {
  StatefulShellBranch branch(String path, Widget page) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => page)],
  );

  // Urutan cabang harus sama dengan urutan tujuan di AppShell.
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          branch('/', const HomePage()),
          branch('/produk', const DiscoverPage()),
          branch('/studio', const StudioPage()),
          branch('/persetujuan', const ApprovalsPage()),
        ],
      ),
    ],
  );
}

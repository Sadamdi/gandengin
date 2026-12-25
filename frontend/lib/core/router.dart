import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/account/account_page.dart';
import '../features/approvals/approval_page.dart';
import '../features/approvals/approvals_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/auth/splash_page.dart';
import '../features/discover/discover_page.dart';
import '../features/discover/program_page.dart';
import '../features/home/home_page.dart';
import '../features/proposals/proposal_page.dart';
import '../features/runs/history_page.dart';
import '../features/runs/run_page.dart';
import '../features/studio/prompter_page.dart';
import '../features/studio/script_page.dart';
import '../features/studio/studio_page.dart';
import 'session/session.dart';
import 'widgets/app_shell.dart';

const _splash = '/pembuka';
const _signedOutPaths = {'/masuk', '/daftar'};

GoRouter createRouter(Session session, {bool animateSplash = true}) {
  final splashDone = ValueNotifier(!animateSplash);

  StatefulShellBranch branch(String path, Widget page) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => page)],
  );
  GoRoute page(String path, Widget Function(GoRouterState state) build) =>
      GoRoute(path: path, builder: (_, state) => build(state));
  String id(GoRouterState state) => state.pathParameters['id']!;

  return GoRouter(
    initialLocation: _splash,
    refreshListenable: Listenable.merge([session, splashDone]),
    redirect: (_, state) {
      final path = state.matchedLocation;
      if (session.status == SessionStatus.restoring || !splashDone.value) {
        return path == _splash ? null : _splash;
      }
      final outside = _signedOutPaths.contains(path);
      if (session.status == SessionStatus.signedOut) {
        return outside ? null : '/masuk';
      }
      return outside || path == _splash ? '/' : null;
    },
    routes: [
      page(_splash, (_) => SplashPage(onDone: () => splashDone.value = true)),
      page('/masuk', (_) => const LoginPage()),
      page('/daftar', (_) => const RegisterPage()),
      // Urutan cabang harus sama dengan urutan tujuan di AppShell.
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          branch('/', const HomePage()),
          branch('/cari', const DiscoverPage()),
          branch('/studio', const StudioPage()),
          branch('/persetujuan', const ApprovalsPage()),
        ],
      ),
      page('/tugas/:id', (state) => RunPage(id: id(state))),
      page('/program/:id', (state) => ProgramPage(id: id(state))),
      page('/proposal/:id', (state) => ProposalPage(id: id(state))),
      page('/persetujuan/:id', (state) => ApprovalPage(id: id(state))),
      page('/naskah/:id', (state) => ScriptPage(id: id(state))),
      page('/naskah/:id/baca', (state) => PrompterPage(id: id(state))),
      page('/riwayat', (_) => const HistoryPage()),
      page('/akun', (_) => const AccountPage()),
    ],
  );
}

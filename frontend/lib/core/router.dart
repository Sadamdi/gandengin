import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/account/account_page.dart';
import '../features/approvals/approval_page.dart';
import '../features/approvals/approvals_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/auth/splash_page.dart';
import '../features/claims/caption_page.dart';
import '../features/commissions/appeal_page.dart';
import '../features/commissions/commissions_page.dart';
import '../features/discover/discover_page.dart';
import '../features/discover/data/program.dart';
import '../features/discover/program_page.dart';
import '../features/home/home_page.dart';
import '../features/intro/intro_page.dart';
import '../features/proposals/proposal_page.dart';
import '../features/runs/history_page.dart';
import '../features/runs/run_page.dart';
import '../features/studio/prompter_page.dart';
import '../features/studio/script_page.dart';
import '../features/studio/studio_page.dart';
import 'session/intro_setting.dart';
import 'session/session.dart';
import 'widgets/app_shell.dart';
import 'widgets/motion.dart';

const _splash = '/pembuka';
const _introPath = '/perkenalan';
const _signedOutPaths = {'/masuk', '/daftar'};

GoRouter createRouter(
  Session session,
  IntroSetting intro, {
  bool animateSplash = true,
}) {
  final splashDone = ValueNotifier(!animateSplash);

  StatefulShellBranch branch(String path, Widget page) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => page)],
  );
  GoRoute page(String path, Widget Function(GoRouterState state) build) =>
      GoRoute(path: path, builder: (_, state) => build(state));
  String id(GoRouterState state) => state.pathParameters['id']!;

  return GoRouter(
    initialLocation: _splash,
    refreshListenable: Listenable.merge([session, intro, splashDone]),
    redirect: (_, state) {
      final path = state.matchedLocation;
      if (session.status == SessionStatus.restoring ||
          intro.value == null ||
          !splashDone.value) {
        return path == _splash ? null : _splash;
      }
      final outside = _signedOutPaths.contains(path);
      if (session.status == SessionStatus.signedOut) {
        // Hanya sekali, sebelum pertama kali masuk.
        if (!intro.value!) return path == _introPath ? null : _introPath;
        return outside ? null : '/masuk';
      }
      return outside || path == _splash ? '/' : null;
    },
    routes: [
      page(_splash, (_) => SplashPage(onDone: () => splashDone.value = true)),
      GoRoute(
        path: _introPath,
        builder: (context, _) => IntroPage(
          // Dari halaman Akun cukup kembali. Saat pertama kali, pengalihan di
          // atas yang membuka halaman masuk.
          onDone: () => context.canPop() ? context.pop() : intro.finish(),
        ),
      ),
      page('/masuk', (_) => const LoginPage()),
      page('/daftar', (_) => const RegisterPage()),
      // Urutan cabang harus sama dengan urutan tujuan di AppShell.
      StatefulShellRoute(
        navigatorContainerBuilder: (_, shell, children) =>
            TabPanes(index: shell.currentIndex, children: children),
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          branch('/', const HomePage()),
          branch('/cari', const DiscoverPage()),
          branch('/studio', const StudioPage()),
          branch('/persetujuan', const ApprovalsPage()),
          branch('/komisi', const CommissionsPage()),
        ],
      ),
      page('/tugas/:id', (state) => RunPage(id: id(state))),
      page(
        '/program/:id',
        (state) => ProgramPage(id: id(state), known: state.extra as Program?),
      ),
      page('/proposal/:id', (state) => ProposalPage(id: id(state))),
      page('/persetujuan/:id', (state) => ApprovalPage(id: id(state))),
      page('/naskah/:id', (state) => ScriptPage(id: id(state))),
      page('/naskah/:id/baca', (state) => PrompterPage(id: id(state))),
      page('/komisi/:id/banding', (state) => AppealPage(id: id(state))),
      page(
        '/cek-caption',
        (state) => CaptionPage(initialText: state.extra as String?),
      ),
      page('/riwayat', (_) => const HistoryPage()),
      page('/akun', (_) => const AccountPage()),
    ],
  );
}

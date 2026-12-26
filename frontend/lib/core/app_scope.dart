import 'package:flutter/widgets.dart';

import '../features/approvals/data/approval_repository.dart';
import '../features/connections/data/connection_repository.dart';
import '../features/discover/data/program_repository.dart';
import '../features/health/data/health_repository.dart';
import '../features/proposals/data/proposal_repository.dart';
import '../features/runs/data/run_repository.dart';
import '../features/studio/data/script_repository.dart';
import '../features/studio/data/video_repository.dart';
import 'api/api_client.dart';
import 'session/intro_setting.dart';
import 'session/session.dart';
import 'session/theme_setting.dart';

/// Memberi tahu layar yang sedang terbuka bahwa data di server berubah.
class DataChanges extends ChangeNotifier {
  void announce() => notifyListeners();
}

/// Semua yang dipakai bersama oleh layar. Dibuat sekali saat aplikasi menyala.
class AppServices {
  AppServices({required this.api, TokenStore? tokens})
    : session = tokens == null ? Session(api) : Session(api, tokens),
      programs = ProgramRepository(api) {
    runs = RunRepository(api, changes);
    proposals = ProposalRepository(api, changes);
    approvals = ApprovalRepository(api, changes);
    scripts = ScriptRepository(api, changes);
    connections = ConnectionRepository(api, changes);
    health = HealthRepository(api);
    videos = VideoRepository(api, changes);
  }

  final ApiClient api;
  final Session session;
  final ThemeSetting theme = ThemeSetting();
  final IntroSetting intro = IntroSetting();
  final DataChanges changes = DataChanges();

  final ProgramRepository programs;
  late final RunRepository runs;
  late final ProposalRepository proposals;
  late final ApprovalRepository approvals;
  late final ScriptRepository scripts;
  late final ConnectionRepository connections;
  late final HealthRepository health;
  late final VideoRepository videos;

  void dispose() {
    session.dispose();
    theme.dispose();
    intro.dispose();
    changes.dispose();
    api.close();
  }
}

class AppScope extends InheritedWidget {
  const AppScope({required this.services, required super.child, super.key});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope old) => services != old.services;
}

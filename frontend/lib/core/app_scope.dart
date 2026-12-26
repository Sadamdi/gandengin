import 'package:flutter/widgets.dart';

import '../features/approvals/data/approval_repository.dart';
import '../features/claims/claim_repository.dart';
import '../features/commissions/data/commission_repository.dart';
import '../features/discover/data/program_repository.dart';
import '../features/proposals/data/proposal_repository.dart';
import '../features/runs/data/run_repository.dart';
import '../features/studio/data/script_repository.dart';
import 'api/api_client.dart';
import 'reminders.dart';
import 'session/intro_setting.dart';
import 'session/session.dart';
import 'session/theme_setting.dart';
import 'shared_text.dart';

/// Memberi tahu layar yang sedang terbuka bahwa data di server berubah.
class DataChanges extends ChangeNotifier {
  void announce() => notifyListeners();
}

/// Semua yang dipakai bersama oleh layar. Dibuat sekali saat aplikasi menyala.
class AppServices {
  AppServices({required this.api, TokenStore? tokens, Reminders? reminders})
    : session = tokens == null ? Session(api) : Session(api, tokens),
      reminders = reminders ?? DeviceReminders(),
      claims = ClaimRepository(api) {
    programs = ProgramRepository(api, changes);
    commissions = CommissionRepository(api, changes);
    runs = RunRepository(api, changes);
    proposals = ProposalRepository(api, changes);
    approvals = ApprovalRepository(api, changes);
    scripts = ScriptRepository(api, changes, this.reminders);
    session.addListener(_forgetReminders);
  }

  /// Pengingat milik akun ini tidak boleh muncul setelah keluar.
  void _forgetReminders() {
    if (session.status == SessionStatus.signedOut) reminders.replaceAll([]);
  }

  final ApiClient api;
  final Session session;
  final ThemeSetting theme = ThemeSetting();
  final IntroSetting intro = IntroSetting();
  final DataChanges changes = DataChanges();

  final SharedText sharedText = SharedText();
  final Reminders reminders;

  final ClaimRepository claims;
  late final ProgramRepository programs;
  late final CommissionRepository commissions;
  late final RunRepository runs;
  late final ProposalRepository proposals;
  late final ApprovalRepository approvals;
  late final ScriptRepository scripts;

  void dispose() {
    session.dispose();
    theme.dispose();
    intro.dispose();
    changes.dispose();
    sharedText.dispose();
    reminders.dispose();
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

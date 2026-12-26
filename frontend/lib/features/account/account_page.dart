import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/api/api_client.dart';
import '../../core/config/app_config.dart';
import '../../core/format.dart';
import '../../core/session/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/pieces.dart';
import 'avatar.dart';
import '../connections/data/connection.dart';
import '../health/data/health_repository.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Future<bool> _confirmLogout(BuildContext context, User? user) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          titleTextStyle: context.text.titleLarge,
          title: const Text('Keluar dari akun?'),
          content: Text(
            user?.isGuest ?? false
                ? 'Akun coba tidak punya kata sandi. Setelah keluar, isinya tidak bisa dibuka lagi.'
                : 'Pekerjaanmu tetap tersimpan dan bisa dibuka lagi setelah masuk.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Keluar'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final text = context.text;
    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: LiveQuery<User?>(
        placeholder: const Skeleton.detail(),
        load: (services) async {
          await services.session.ensureUser();
          return services.session.user;
        },
        builder: (context, user, _) => ListView(
          padding: pagePadding(context),
          children: [
            if (user != null) _Profile(user),
            const SizedBox(height: 24),
            Text('Email pengirim', style: text.titleLarge),
            const SizedBox(height: 10),
            const _EmailMode(),
            const SizedBox(height: 12),
            const _HealthStatus(),
            const SizedBox(height: 24),
            Text('Tampilan', style: text.titleLarge),
            const SizedBox(height: 10),
            const _ThemePicker(),
            const SizedBox(height: 12),
            _Row(
              icon: Icons.history_rounded,
              label: 'Riwayat agent',
              onTap: () => context.push('/riwayat'),
            ),
            _Row(
              icon: Icons.mail_outline_rounded,
              label: 'Proposal',
              onTap: () => context.push('/proposal'),
            ),
            _Row(
              icon: Icons.school_rounded,
              label: 'Lihat perkenalan lagi',
              onTap: () => context.push('/perkenalan'),
            ),
            _Row(
              icon: Icons.description_rounded,
              label: 'Lisensi huruf dan pustaka',
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Gandengin',
                applicationVersion: AppConfig.version,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              label: const Text('Keluar'),
              icon: const Icon(Icons.logout_rounded, size: 20),
              onPressed: () async {
                if (await _confirmLogout(context, user)) {
                  await services.session.logout();
                }
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Gandengin ${AppConfig.version}',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile(this.user);

  final User user;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: ExcludeSemantics(
            child: Text(
              initialOf(user.name),
              style: context.text.titleLarge!.copyWith(
                color: c.onPrimary,
                fontSize: 26,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name, style: context.text.titleLarge),
              Text(
                user.isGuest
                    ? 'Akun coba, dihapus ${formatDay(user.expiresAt!)}'
                    : user.email,
                style: context.text.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Server baru punya mode simulasi. Kartu ini menjelaskan artinya dengan jujur.
class _EmailMode extends StatelessWidget {
  const _EmailMode();

  @override
  Widget build(BuildContext context) => LiveQuery<Connection?>(
    placeholder: const SizedBox(
      height: 96,
      child: Center(child: CircularProgressIndicator()),
    ),
    load: (services) => services.connections.getEmail(),
    builder: (context, connection, query) {
      if (connection == null || connection.isDemo || !connection.isConnected) {
        return _EmailCard(
          title: 'Mode simulasi',
          tag: 'Belum terhubung',
          message: 'Email dicatat dan tidak dikirim ke brand.',
          onConnect: () => _connect(context, query.refresh),
        );
      }
      return _EmailCard(
        title: 'Gmail terhubung',
        tag: connection.accountEmail ?? 'Terhubung',
        message: 'Proposal dapat dikirim setelah kamu memberi persetujuan.',
        onDisconnect: () => _disconnect(context, query.refresh),
      );
    },
  );

  Future<void> _connect(
    BuildContext context,
    Future<void> Function() refresh,
  ) async {
    try {
      await AppScope.of(context).connections.authorizeEmail();
      if (context.mounted) {
        showMessage(
          context,
          'Selesaikan izin Gmail di browser, lalu segarkan statusnya.',
          action: SnackBarAction(label: 'Segarkan', onPressed: () => refresh()),
        );
      }
    } on Exception catch (error) {
      if (context.mounted) showMessage(context, ApiException.describe(error));
    }
    await refresh();
  }

  Future<void> _disconnect(
    BuildContext context,
    Future<void> Function() refresh,
  ) async {
    try {
      await AppScope.of(context).connections.disconnectEmail();
      await refresh();
    } on Exception catch (error) {
      if (context.mounted) showMessage(context, ApiException.describe(error));
    }
  }
}

class _EmailCard extends StatelessWidget {
  const _EmailCard({
    required this.title,
    required this.tag,
    required this.message,
    this.onConnect,
    this.onDisconnect,
  });

  final String title;
  final String tag;
  final String message;
  final VoidCallback? onConnect;
  final VoidCallback? onDisconnect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget line(IconData icon, String label, {bool allowed = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: allowed ? c.primary : c.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: context.text.bodyMedium!.copyWith(color: c.ink),
            ),
          ),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(title, style: context.text.titleMedium),
                Tag(
                  tag,
                  icon: onDisconnect == null
                      ? Icons.link_off_rounded
                      : Icons.link_rounded,
                ),
              ],
            ),
            const SizedBox(height: 8),
            line(Icons.info_outline_rounded, message, allowed: true),
            if (onConnect case final onConnect?)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onConnect,
                  icon: const Icon(Icons.link_rounded, size: 18),
                  label: const Text('Hubungkan Gmail'),
                ),
              ),
            if (onDisconnect case final onDisconnect?)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onDisconnect,
                  icon: const Icon(Icons.link_off_rounded, size: 18),
                  label: const Text('Putuskan Gmail'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HealthStatus extends StatelessWidget {
  const _HealthStatus();

  @override
  Widget build(BuildContext context) => LiveQuery<Health>(
    placeholder: const SizedBox(
      height: 72,
      child: Center(child: CircularProgressIndicator()),
    ),
    load: (services) => services.health.get(),
    builder: (context, health, query) => Card(
      child: ListTile(
        leading: Icon(
          health.isHealthy ? Icons.check_circle_rounded : Icons.error_rounded,
          color: health.isHealthy
              ? context.colors.primary
              : context.colors.danger,
        ),
        title: Text(health.isHealthy ? 'Server siap' : 'Server bermasalah'),
        subtitle: Text(health.service),
        trailing: IconButton(
          tooltip: 'Periksa lagi',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: query.refresh,
        ),
      ),
    ),
  );
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  static const _options = [
    (ThemeMode.system, 'Ikut HP', Icons.smartphone_rounded),
    (ThemeMode.light, 'Terang', Icons.light_mode_rounded),
    (ThemeMode.dark, 'Gelap', Icons.dark_mode_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final setting = AppScope.of(context).theme;
    final c = context.colors;
    return ValueListenableBuilder(
      valueListenable: setting,
      builder: (context, current, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              for (final (mode, label, icon) in _options)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: mode == current,
                    inMutuallyExclusiveGroup: true,
                    child: InkWell(
                      onTap: () => setting.choose(mode),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: Motion.standard,
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: mode == current ? c.primarySoft : null,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              icon,
                              size: 18,
                              color: mode == current ? c.primary : c.muted,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                label,
                                style: context.text.titleSmall!.copyWith(
                                  color: mode == current ? c.primary : c.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: SizedBox(
      height: 56,
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: context.text.titleMedium)),
          Icon(Icons.chevron_right_rounded, color: context.colors.muted),
        ],
      ),
    ),
  );
}

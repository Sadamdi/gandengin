import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Satu konten yang akan tayang.
class Reminder {
  const Reminder({
    required this.scriptId,
    required this.programName,
    required this.at,
  });

  final String scriptId;
  final String programName;
  final DateTime at;
}

/// Pengingat jadwal tayang. Nilainya id naskah yang baru dibuka dari
/// pemberitahuan. Pengingatnya hanya ada di HP ini.
abstract class Reminders extends ValueNotifier<String?> {
  Reminders() : super(null);

  Future<void> listen();

  /// Meminta izin pemberitahuan. Salah kalau pengguna menolak.
  Future<bool> allow();

  /// Mengganti semua pengingat lama dengan [upcoming].
  Future<void> replaceAll(List<Reminder> upcoming);

  /// Mengambil id-nya sekali saja.
  String? take() {
    final id = value;
    value = null;
    return id;
  }
}

class DeviceReminders extends Reminders {
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'jadwal-tayang',
      'Jadwal tayang',
      channelDescription: 'Pengingat saat kontenmu waktunya tayang',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF0B5D3F),
    ),
  );

  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<bool> _ready = _start();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<bool> _start() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_launcher_satu_warna'),
        ),
        onDidReceiveNotificationResponse: (response) =>
            value = response.payload,
      );
      return true;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> listen() async {
    if (!await _ready) return;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      value = launch!.notificationResponse?.payload;
    }
  }

  @override
  Future<bool> allow() async =>
      await _ready &&
      (await _android?.requestNotificationsPermission() ?? false);

  @override
  Future<void> replaceAll(List<Reminder> upcoming) async {
    if (!await _ready) return;
    await _plugin.cancelAllPendingNotifications();
    for (final (index, reminder) in upcoming.indexed) {
      await _plugin.zonedSchedule(
        id: index,
        title: 'Waktunya tayang',
        body: 'Konten ${reminder.programName} dijadwalkan sekarang.',
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
        notificationDetails: _details,
        // Bisa bergeser beberapa menit, tetapi tidak butuh izin alarm.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: reminder.scriptId,
      );
    }
  }
}

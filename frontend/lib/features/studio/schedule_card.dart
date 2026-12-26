import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_scope.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/live_query.dart';
import 'data/script.dart';

/// Rencana tayang satu naskah. Aplikasi hanya mengingatkan, tidak mengunggah.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard(this.script, {super.key});

  final Script script;

  Future<void> _pick(BuildContext context) async {
    final scripts = AppScope.of(context).scripts;
    final reminders = AppScope.of(context).reminders;
    final now = DateTime.now();
    final planned = script.publishAt;
    final initial = planned != null && planned.isAfter(now) ? planned : now;
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateUtils.dateOnly(now),
      lastDate: now.add(const Duration(days: 366)),
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: planned == null
          ? const TimeOfDay(hour: 19, minute: 0)
          : TimeOfDay.fromDateTime(planned),
    );
    if (time == null || !context.mounted) return;
    final at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (!at.isAfter(DateTime.now())) {
      return showMessage(context, 'Pilih waktu yang belum lewat.');
    }
    final allowed = await reminders.allow();
    try {
      await scripts.schedule(script.id, at);
    } catch (error) {
      if (context.mounted) showMessage(context, ApiException.describe(error));
      return;
    }
    if (!context.mounted) return;
    showMessage(
      context,
      allowed ? 'Jadwal disimpan. Kamu akan diingatkan di HP ini.' : 'Jadwal disimpan tanpa pengingat. Nyalakan pemberitahuan di setelan HP.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final scripts = AppScope.of(context).scripts;
    final at = script.publishAt, aired = script.publishedAt;
    final (title, detail) = switch ((at, aired)) {
      (_, final aired?) => ('Sudah tayang', formatDay(aired)),
      (final at?, _) => (
        formatSchedule(at),
        script.isLate ? 'Jadwalnya sudah lewat' : 'Rencana tayang',
      ),
      _ => ('Belum dijadwalkan', 'Pilih waktunya, nanti HP-mu mengingatkan.'),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: context.text.titleLarge),
            Text(
              detail,
              style: context.text.bodyMedium!.copyWith(
                color: script.isLate ? context.colors.danger : null,
              ),
            ),
            const SizedBox(height: 12),
            if (aired != null)
              BusyButton(
                label: 'Batalkan tanda tayang',
                look: ButtonLook.outlined,
                onPressed: () => scripts.schedule(script.id, at),
              )
            else if (at == null)
              FilledButton.icon(
                onPressed: () => _pick(context),
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.primarySoft,
                  foregroundColor: context.colors.primary,
                ),
                icon: const Icon(Icons.event_rounded, size: 20),
                label: const Text('Atur jadwal'),
              )
            else ...[
              BusyButton(
                label: 'Tandai sudah tayang',
                icon: Icons.check_rounded,
                look: ButtonLook.soft,
                onPressed: () =>
                    scripts.schedule(script.id, at, published: true),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => _pick(context),
                child: const Text('Ganti waktu'),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () async {
                  try {
                    await scripts.schedule(script.id, null);
                  } catch (error) {
                    if (context.mounted) {
                      showMessage(context, ApiException.describe(error));
                    }
                  }
                },
                child: const Text('Hapus jadwal'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

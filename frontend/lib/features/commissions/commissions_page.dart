import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/launch.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_view.dart';
import 'commission_sheet.dart';
import 'data/commission.dart';

/// Apa yang sudah cair, apa yang tertahan, dan berapa yang terpotong.
class CommissionsPage extends StatelessWidget {
  const CommissionsPage({super.key});

  static void _open(BuildContext context, [Commission? entry]) =>
      showSheet<void>(context, (_) => CommissionSheet(entry: entry));

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text('Komisi', style: context.text.headlineMedium),
        ),
        Expanded(
          child: LiveQuery<CommissionSummary>(
            placeholder: Skeleton.cards(height: 88),
            load: (services) => services.commissions.summary(),
            builder: (context, summary, query) => summary.entries.isEmpty
                ? StateView(
                    art: Art.komisi,
                    title: 'Belum ada catatan',
                    message: 'Salin dari laporan komisimu. Nanti kelihatan mana yang cair, mana yang ditahan, dan berapa yang terpotong.',
                    action: FilledButton(
                      onPressed: () => _open(context),
                      child: const Text('Catat komisi pertama'),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: query.refresh,
                          child: _Ledger(summary),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _open(context),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Catat komisi'),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    ),
  );
}

class _Ledger extends StatelessWidget {
  const _Ledger(this.summary);

  final CommissionSummary summary;

  @override
  Widget build(BuildContext context) {
    final months = summary.months();
    final filled = months.where((entry) => entry.net > 0).length;
    var index = 0;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      children: [
        _Totals(summary),
        if (filled > 1) ...[
          const SizedBox(height: 24),
          Text('Komisi bersih per bulan', style: context.text.titleLarge),
          const SizedBox(height: 12),
          _MonthBars(months),
        ],
        for (final MapEntry(key: month, value: entries)
            in summary.byMonth.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 26, bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    formatMonth(month),
                    style: context.text.titleLarge,
                  ),
                ),
                Text(
                  formatRupiah(entries.fold(0, (sum, item) => sum + item.net)),
                  style: context.text.titleSmall,
                ),
              ],
            ),
          ),
          for (final entry in entries)
            Appear(
              key: ValueKey(entry.id),
              index: index++,
              child: _EntryRow(entry),
            ),
        ],
        const SizedBox(height: 28),
        const _TaxNote(),
      ],
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.summary);

  final CommissionSummary summary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, text = context.text;
    Widget small(String label, int value, {Color? color}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(value),
              style: text.titleMedium!.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
    final held = summary.total(CommissionStatus.held);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sudah cair', style: text.titleSmall),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatRupiah(summary.total(CommissionStatus.paid)),
                        style: text.displaySmall!.copyWith(color: c.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            const ArtImage(Art.komisi, width: 148),
          ],
        ),
        const Divider(),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            small('Menunggu', summary.total(CommissionStatus.waiting)),
            small('Ditahan', held, color: held > 0 ? c.danger : null),
            small('Terpotong', summary.deducted),
          ],
        ),
      ],
    );
  }
}

/// Batang per bulan. Bulan terbaru dan yang tertinggi diberi angkanya.
class _MonthBars extends StatelessWidget {
  const _MonthBars(this.months);

  static const _height = 108.0;

  final List<({DateTime month, int net})> months;

  static String _short(int value) => switch (value) {
    >= 1000000 => '${(value / 1e6).toStringAsFixed(1).replaceAll('.', ',')} jt',
    >= 1000 => '${(value / 1000).round()} rb',
    _ => '$value',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final top = months.map((entry) => entry.net).reduce(max);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        for (final (index, (:month, :net)) in months.indexed)
          Expanded(
            child: Semantics(
              label: '${formatMonth(month)}, ${formatRupiah(net)}',
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    if (net > 0 && (net == top || index == months.length - 1))
                      FittedBox(
                        child: Text(
                          _short(net),
                          style: context.text.labelMedium,
                        ),
                      ),
                    const SizedBox(height: 4),
                    TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: context.stillMotion ? net / top : 0,
                        end: net / top,
                      ),
                      duration: context.stillMotion
                          ? Duration.zero
                          : Motion.slow + Motion.quick * index,
                      curve: Motion.curve,
                      builder: (context, share, _) => Container(
                        height: max(4, _height * share),
                        decoration: BoxDecoration(
                          color: net == 0
                              ? c.line
                              : index == months.length - 1
                              ? c.primary
                              : AppColors.mint.withValues(alpha: 0.7),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                            bottom: Radius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      shortMonth(month.month),
                      maxLines: 1,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow(this.entry);

  final Commission entry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, text = context.text;
    final row = InkWell(
      onTap: () => CommissionsPage._open(context, entry),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            ProductStage(
              Art.forProduct(entry.programName),
              size: 52,
              radius: 14,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.programName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                  Text(
                    entry.status.label,
                    style: text.bodyMedium!.copyWith(
                      color: entry.status == CommissionStatus.held
                          ? c.danger
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatRupiah(entry.net), style: text.titleMedium),
                Text(formatDay(entry.earnedOn), style: text.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
    if (entry.status != CommissionStatus.held) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        FilledButton.icon(
          onPressed: () => context.push('/komisi/${entry.id}/banding'),
          style: FilledButton.styleFrom(
            backgroundColor: c.primarySoft,
            foregroundColor: c.primary,
          ),
          icon: const Icon(Icons.edit_note_rounded, size: 20),
          label: Text(
            entry.appeal == null ? 'Susun surat banding' : 'Buka surat banding',
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

/// Aturannya masih diperdebatkan, jadi yang ditulis hanya siapa mengatakan apa.
class _TaxNote extends StatelessWidget {
  const _TaxNote();

  static final _sources = {
    'Pengumuman TikTok': Uri.parse(
      'https://www.cnbcindonesia.com/news/20261221101327-4-795897/tiktok-pungut-pajak-komisi-afiliator-05-mulai-2027',
    ),
    'Penjelasan DJP': Uri.parse(
      'https://news.ddtc.co.id/berita/nasional/1825105/djp-komisi-afiliasi-marketplace-bukan-objek-pph-pasal-22',
    ),
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Note(
        'TikTok mengumumkan potongan pajak 0,5% untuk komisi mulai 1 Januari 2027. DJP menyatakan komisi afiliator bukan objek pungutan itu. Catat potongan yang memang muncul di laporanmu.',
      ),
      Padding(
        padding: const EdgeInsets.only(left: 18),
        child: Wrap(
          children: [
            for (final MapEntry(key: label, value: url) in _sources.entries)
              TextButton(
                onPressed: () =>
                    openLink(context, url, 'Halamannya tidak bisa dibuka.'),
                child: Text(label),
              ),
          ],
        ),
      ),
    ],
  );
}

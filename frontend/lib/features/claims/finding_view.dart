import 'package:flutter/material.dart';

import '../../core/launch.dart';
import '../../core/theme/app_colors.dart';
import '../studio/data/script.dart';

/// Menandai kutipan yang ditemukan di dalam [text].
TextSpan markFindings(
  BuildContext context,
  String text,
  List<Finding> findings,
) {
  final c = context.colors;
  final ranges = [
    for (final finding in findings)
      if (text.indexOf(finding.quote) case final start when start >= 0)
        (start, start + finding.quote.length),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final spans = <TextSpan>[];
  var cursor = 0;
  for (final (start, end) in ranges) {
    if (start < cursor) continue;
    spans
      ..add(TextSpan(text: text.substring(cursor, start)))
      ..add(
        TextSpan(
          text: text.substring(start, end),
          style: TextStyle(
            backgroundColor: c.dangerSoft,
            color: c.danger,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    cursor = end;
  }
  spans.add(TextSpan(text: text.substring(cursor)));
  return TextSpan(children: spans);
}

/// Satu temuan: aturannya, sebabnya, dan saran penggantinya.
class FindingBox extends StatelessWidget {
  const FindingBox(this.finding, {this.onEdit, super.key});

  final Finding finding;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = context.text.bodyMedium!.copyWith(color: c.ink);
    final actions = [
      if (onEdit case final onEdit?)
        TextButton(onPressed: onEdit, child: const Text('Ubah kalimat')),
      if (finding.ruleUrl case final url?)
        TextButton(
          onPressed: () =>
              openLink(context, Uri.parse(url), 'Aturannya tidak bisa dibuka.'),
          child: const Text('Baca aturannya'),
        ),
    ];
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: EdgeInsets.fromLTRB(12, 12, 12, actions.isEmpty ? 12 : 4),
      decoration: BoxDecoration(
        color: c.dangerSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.gavel_rounded, size: 18, color: c.danger),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${finding.riskLabel}: ${finding.ruleTitle}',
                  style: context.text.titleSmall!.copyWith(color: c.danger),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(finding.reason, style: style),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Saran: ', style: context.text.titleSmall),
                TextSpan(text: finding.suggestion),
              ],
            ),
            style: style,
          ),
          if (actions.isNotEmpty) Wrap(children: actions),
        ],
      ),
    );
  }
}

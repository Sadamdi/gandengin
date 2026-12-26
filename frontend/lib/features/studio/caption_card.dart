import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/live_query.dart';
import '../claims/finding_view.dart';
import 'data/script.dart';

/// Caption dan tagar yang ditulis agent dari naskah, beserta temuannya.
class CaptionCard extends StatefulWidget {
  const CaptionCard(this.script, {super.key});

  final Script script;

  @override
  State<CaptionCard> createState() => _CaptionCardState();
}

class _CaptionCardState extends State<CaptionCard> {
  bool _writing = false;

  Future<void> _write() async {
    setState(() => _writing = true);
    try {
      await AppScope.of(context).scripts.writeCaption(widget.script.id);
    } finally {
      if (mounted) setState(() => _writing = false);
    }
  }

  Future<void> _copy(Caption caption) async {
    await Clipboard.setData(ClipboardData(text: caption.plainText));
    if (mounted) showMessage(context, 'Caption disalin.');
  }

  @override
  Widget build(BuildContext context) {
    final caption = widget.script.caption;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Caption', style: context.text.titleLarge),
            const SizedBox(height: 4),
            if (caption == null)
              Text(
                'Agent menulis caption dan tagar dari naskah ini, lalu memeriksa klaimnya.',
                style: context.text.bodyMedium,
              )
            else ...[
              Text.rich(
                markFindings(context, caption.text, caption.findings),
                style: context.text.bodyLarge,
              ),
              const SizedBox(height: 8),
              Text(
                caption.hashtags.join(' '),
                style: context.text.bodyLarge!.copyWith(
                  color: context.colors.primary,
                ),
              ),
              for (final finding in caption.findings) FindingBox(finding),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _copy(caption),
                icon: const Icon(Icons.content_copy_rounded, size: 20),
                label: const Text('Salin caption'),
              ),
            ],
            const SizedBox(height: 10),
            BusyButton(
              label: _writing
                  ? 'Sedang ditulis'
                  : caption == null
                  ? 'Buat caption'
                  : 'Tulis ulang caption',
              icon: Icons.edit_note_rounded,
              look: ButtonLook.soft,
              onPressed: _write,
            ),
          ],
        ),
      ),
    );
  }
}

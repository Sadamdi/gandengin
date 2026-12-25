import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/pieces.dart';
import 'data/program.dart';

/// Komisi ditulis besar karena itu yang pertama dibandingkan.
class ProgramCard extends StatelessWidget {
  const ProgramCard(this.program, {this.reason, super.key});

  final Program program;

  /// Alasan agent memilih program ini.
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasNumber = program.commissionLabel.contains(RegExp(r'\d'));
    return Card(
      child: InkWell(
        onTap: () =>
            context.push('/program/${Uri.encodeComponent(program.id)}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(program.name, style: context.text.titleLarge),
                        Text(program.category, style: context.text.bodyMedium),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          program.commissionLabel,
                          textAlign: TextAlign.end,
                          style: hasNumber
                              ? context.text.titleLarge!.copyWith(
                                  color: c.primary,
                                  fontSize: program.commissionLabel.length > 6
                                      ? 18
                                      : 26,
                                )
                              : context.text.titleSmall,
                        ),
                        Text('komisi', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Tag(program.cookieLabel),
                  Tag(program.restrictionLabel),
                  if (program.isSample) const Tag('Contoh'),
                ],
              ),
              if (reason case final reason?) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Alasan agent: ',
                          style: context.text.titleSmall,
                        ),
                        TextSpan(text: reason),
                      ],
                    ),
                    style: context.text.bodyMedium!.copyWith(color: c.ink),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

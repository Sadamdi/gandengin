import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_scope.dart';
import '../../core/launch.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/burst.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/hook_slider.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/pieces.dart';
import 'approvals_page.dart';
import 'data/approval.dart';
import 'postage.dart';

/// Isi email persis seperti yang akan dikirim, dan tempat memutuskannya.
class ApprovalPage extends StatefulWidget {
  const ApprovalPage({required this.id, super.key});

  final String id;

  @override
  State<ApprovalPage> createState() => _ApprovalPageState();
}

class _ApprovalPageState extends State<ApprovalPage> {
  /// Diisi setelah pengguna menyetujui di halaman ini.
  Approval? _justApproved;
  Timer? _celebration;

  @override
  void dispose() {
    _celebration?.cancel();
    super.dispose();
  }

  Future<bool> _approve(Approval approval) async {
    try {
      final result = await AppScope.of(context).approvals.approve(approval);
      if (!mounted) return true;
      // Beri waktu untuk melihat kait dan cincinnya menyatu.
      _celebration = Timer(
        context.stillMotion ? Duration.zero : const Duration(milliseconds: 650),
        () => setState(() => _justApproved = result),
      );
      return true;
    } catch (error) {
      if (mounted) showMessage(context, ApiException.describe(error));
      return false;
    }
  }

  Future<void> _confirmByDialog(Approval approval) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kirim email ini?'),
        content: Text('Kepada ${approval.to}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Setujui dan kirim'),
          ),
        ],
      ),
    );
    if (sure ?? false) await _approve(approval);
  }

  Future<void> _reject(Approval approval) async {
    final rejected = await showSheet<bool>(
      context,
      (_) => _RejectSheet(approval),
    );
    if (!mounted || rejected != true) return;
    showMessage(
      context,
      'Email ditolak. Proposalnya tetap tersimpan.',
      leaving: true,
    );
    context.canPop() ? context.pop() : context.go('/persetujuan');
  }

  @override
  Widget build(BuildContext context) => Swap(
    duration: Motion.slow,
    covers: true,
    child: switch (_justApproved) {
      final approval? => _ApprovedView(approval, key: const ValueKey('izin')),
      null => KeyedSubtree(
        key: const ValueKey('periksa'),
        child: _review(context),
      ),
    },
  );

  Widget _review(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Periksa sebelum dikirim')),
      body: LiveQuery<Approval>(
        placeholder: const Skeleton.detail(),
        load: (services) => services.approvals.get(widget.id),
        builder: (context, approval, _) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: [
                  if (approval.isPending)
                    Note(
                      approval.isDemo
                          ? 'Mode simulasi. Izinmu dicatat, tapi emailnya tidak sampai ke brand.'
                          : approval.impact,
                      tone: TagTone.wait,
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ApprovalTag(approval),
                    ),
                  const SizedBox(height: 12),
                  _Letter(approval),
                  const SizedBox(height: 12),
                  if (approval.isPending)
                    Text(
                      'Kalau isinya berubah, izin ini batal.',
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall,
                    ),
                ],
              ),
            ),
            _actions(approval),
          ],
        ),
      ),
    );
  }

  Widget _actions(Approval approval) {
    final proposal = '/proposal/${approval.proposalId}';
    if (!approval.isPending) {
      return BottomActions(
        children: [
          if (approval.status == ApprovalStatus.approved)
            _MailButton(approval)
          else
            OutlinedButton(
              onPressed: () => context.pushReplacement(proposal),
              child: const Text('Buka proposalnya'),
            ),
        ],
      );
    }
    return BottomActions(
      children: [
        HookSlider(
          label: 'Geser kait untuk mengirim',
          onLatched: () => _approve(approval),
          onTapInstead: () => _confirmByDialog(approval),
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _reject(approval),
                child: const Text('Tolak'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.pushReplacement(proposal),
                child: const Text('Ubah isi'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter(this.approval);

  final Approval approval;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 68,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(label, style: context.text.bodyMedium),
            ),
          ),
          Expanded(child: Text(value, style: context.text.titleMedium)),
        ],
      ),
    );
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          row('Dari', approval.from),
                          row('Kepada', approval.to),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Postage(
                      cancelledOn: approval.status == ApprovalStatus.approved
                          ? approval.decidedAt
                          : null,
                    ),
                  ],
                ),
                row('Subjek', approval.subject),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(approval.body, style: context.text.bodyLarge),
          ),
        ],
      ),
    );
  }
}

class _MailButton extends StatelessWidget {
  const _MailButton(this.approval);

  final Approval approval;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: () => openLink(
      context,
      mailUri(to: approval.to, subject: approval.subject, body: approval.body),
      'Tidak ada aplikasi email di HP ini.',
    ),
    icon: const Icon(Icons.mail_rounded, size: 20),
    label: const Text('Buka di aplikasi email'),
  );
}

class _ApprovedView extends StatelessWidget {
  const _ApprovedView(this.approval, {super.key});

  final Approval approval;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const Burst(
                      child: Mascot(mood: Mood.done, size: 210, playful: true),
                    ),
                    const SizedBox(height: 16),
                    Appear(
                      index: 3,
                      child: Text(
                        approval.isDemo ? 'Izinmu tercatat' : 'Email terkirim',
                        style: context.text.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Appear(
                      index: 5,
                      child: Text(
                        approval.isDemo
                            ? 'Ini simulasi, jadi brand belum menerima apa pun. Mau mengirimnya sungguhan? Buka aplikasi emailmu, isinya sudah terisi.'
                            : 'Email sudah dikirim ke ${approval.to}.',
                        textAlign: TextAlign.center,
                        style: context.text.bodyLarge!.copyWith(
                          color: context.colors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          BottomActions(
            children: [
              if (approval.isDemo) _MailButton(approval),
              OutlinedButton(
                onPressed: () => context.go('/'),
                child: const Text('Kembali ke Beranda'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _RejectSheet extends StatefulWidget {
  const _RejectSheet(this.approval);

  final Approval approval;

  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _reject() async {
    final navigator = Navigator.of(context);
    await AppScope.of(context).approvals
        .reject(widget.approval, _reason.text.trim());
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Tolak email ini?', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'Proposalnya tetap tersimpan. Kamu bisa mengubah dan mengajukannya lagi.',
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Alasan, boleh dikosongkan',
        child: TextField(
          controller: _reason,
          minLines: 2,
          maxLines: 4,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(counterText: ''),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ),
          Expanded(
            child: FilledButtonTheme(
              data: FilledButtonThemeData(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 52),
                  backgroundColor: context.colors.danger,
                  foregroundColor: context.colors.background,
                  textStyle: context.text.labelLarge,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              child: BusyButton(label: 'Tolak email', onPressed: _reject),
            ),
          ),
        ],
      ),
    ],
  );
}

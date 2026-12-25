import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_scope.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/state_view.dart';
import '../auth/auth_layout.dart' show validateEmail;
import 'data/proposal.dart';

/// Menyunting draf, lalu mengajukannya untuk disetujui.
class ProposalPage extends StatefulWidget {
  const ProposalPage({required this.id, super.key});

  final String id;

  @override
  State<ProposalPage> createState() => _ProposalPageState();
}

class _ProposalPageState extends State<ProposalPage> {
  final _form = GlobalKey<FormState>();
  final _recipient = TextEditingController();
  final _subject = TextEditingController();
  final _body = TextEditingController();
  late final AppServices _services;
  Proposal? _proposal;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _load();
  }

  @override
  void dispose() {
    _recipient.dispose();
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final proposal = await _services.proposals.get(widget.id);
      if (mounted) _show(proposal);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _show(Proposal proposal) => setState(() {
    _proposal = proposal;
    _recipient.text = proposal.recipientEmail ?? '';
    _subject.text = proposal.subject;
    _body.text = proposal.body;
  });

  bool get _changed {
    final proposal = _proposal;
    return proposal != null &&
        (_recipient.text.trim() != (proposal.recipientEmail ?? '') ||
            _subject.text.trim() != proposal.subject ||
            _body.text.trim() != proposal.body);
  }

  Future<Proposal> _save() async {
    if (!_changed) return _proposal!;
    final saved = await _services.proposals.save(
      _proposal!,
      recipientEmail: _recipient.text.trim(),
      subject: _subject.text.trim(),
      body: _body.text.trim(),
    );
    if (mounted) _show(saved);
    return saved;
  }

  Future<void> _saveDraft() async {
    if (_subject.text.trim().isEmpty || _body.text.trim().isEmpty) {
      showMessage(context, 'Subjek dan isi tidak boleh kosong.');
      return;
    }
    if (_recipient.text.trim().isNotEmpty &&
        validateEmail(_recipient.text) != null) {
      _form.currentState!.validate();
      return;
    }
    await _save();
    if (mounted) showMessage(context, 'Draf tersimpan.');
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await _save();
    final approval = await _services.proposals.submit(widget.id);
    if (mounted) context.pushReplacement('/persetujuan/${approval.id}');
  }

  Future<void> _openApproval() async {
    final pending = await _services.approvals.pending();
    if (!mounted) return;
    for (final approval in pending) {
      if (approval.proposalId == widget.id) {
        context.push('/persetujuan/${approval.id}');
        return;
      }
    }
    await _load();
  }

  void _explain(Object error) {
    if (error is ApiException && error.code == 'CONFLICT') {
      showMessage(
        context,
        error.message,
        action: SnackBarAction(label: 'Muat ulang', onPressed: _load),
      );
    } else {
      showMessage(context, ApiException.describe(error));
    }
  }

  Future<bool> _confirmLeave() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Buang perubahan?'),
          content: const Text('Tulisanmu belum disimpan.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Buang'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Lanjut menulis'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final proposal = _proposal;
    return ListenableBuilder(
      listenable: Listenable.merge([_recipient, _subject, _body]),
      builder: (context, _) => PopScope(
        canPop: !_changed,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || !await _confirmLeave()) return;
          if (context.mounted) Navigator.of(context).pop();
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Proposal'),
            actions: [
              if (proposal != null)
                Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Tag(
                    _changed ? 'Belum disimpan' : proposal.status.label,
                    tone: switch (proposal.status) {
                      _ when _changed => TagTone.neutral,
                      ProposalStatus.awaitingApproval => TagTone.wait,
                      ProposalStatus.sent => TagTone.good,
                      ProposalStatus.rejected ||
                      ProposalStatus.failed => TagTone.bad,
                      ProposalStatus.draft => TagTone.neutral,
                    },
                  ),
                ),
            ],
          ),
          body: switch ((proposal, _error)) {
            (final proposal?, _) => _editor(proposal),
            (_, final error?) => StateView.error(error, _load),
            _ => const LoadingView(),
          },
          bottomNavigationBar: proposal == null ? null : _actions(proposal),
        ),
      ),
    );
  }

  Widget _editor(Proposal proposal) {
    final locked = proposal.status == ProposalStatus.sent;
    return Form(
      key: _form,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (proposal.status == ProposalStatus.awaitingApproval)
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: Note(
                'Sudah diajukan. Kalau kamu mengubah isinya, permintaan izin yang lama batal.',
                tone: TagTone.wait,
              ),
            ),
          LabeledField(
            label: 'Penerima',
            child: TextFormField(
              controller: _recipient,
              readOnly: locked,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              validator: validateEmail,
              decoration: InputDecoration(
                hintText: 'Email kerja sama ${proposal.programName}',
                prefixIcon: const Icon(Icons.mail_rounded, size: 20),
              ),
            ),
          ),
          const SizedBox(height: 14),
          LabeledField(
            label: 'Subjek',
            child: TextFormField(
              controller: _subject,
              readOnly: locked,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Subjek tidak boleh kosong.'
                  : null,
              decoration: const InputDecoration(
                counterText: '',
                prefixIcon: Icon(Icons.edit_rounded, size: 20),
              ),
            ),
          ),
          const SizedBox(height: 14),
          LabeledField(
            label: 'Isi email',
            child: TextFormField(
              controller: _body,
              readOnly: locked,
              minLines: 12,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Isi email tidak boleh kosong.'
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget? _actions(Proposal proposal) {
    if (proposal.status == ProposalStatus.sent) return null;
    final waiting =
        proposal.status == ProposalStatus.awaitingApproval && !_changed;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: BottomActions(
        children: [
          Row(
            spacing: 10,
            children: [
              if (!waiting)
                BusyButton(
                  label: 'Simpan',
                  look: ButtonLook.outlined,
                  onPressed: _changed ? _saveDraft : null,
                  onError: _explain,
                ),
              Expanded(
                child: waiting
                    ? BusyButton(
                        label: 'Lihat permintaan izin',
                        onPressed: _openApproval,
                      )
                    : BusyButton(
                        label: 'Minta dikirim',
                        onPressed: _submit,
                        onError: _explain,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

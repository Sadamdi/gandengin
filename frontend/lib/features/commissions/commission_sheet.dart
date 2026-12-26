import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/rupiah_field.dart';
import 'data/commission.dart';

/// Mencatat atau mengubah satu komisi.
class CommissionSheet extends StatefulWidget {
  const CommissionSheet({this.entry, super.key});

  final Commission? entry;

  @override
  State<CommissionSheet> createState() => _CommissionSheetState();
}

class _CommissionSheetState extends State<CommissionSheet> {
  late final _name = TextEditingController(text: widget.entry?.programName);
  late final _amount = RupiahController(widget.entry?.amount);
  late final _deducted = RupiahController(widget.entry?.deducted);
  late final _note = TextEditingController(text: widget.entry?.note);
  late var _status = widget.entry?.status ?? CommissionStatus.waiting;
  late var _date = widget.entry?.earnedOn ?? DateUtils.dateOnly(DateTime.now());
  Map<String, String> _problems = const {};

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _deducted.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = _amount.amount;
    final deducted = _deducted.amount;
    final problems = {
      if (_name.text.trim().length < 2) 'nama': 'Tulis nama produknya.',
      if (amount == 0) 'komisi': 'Tulis jumlah komisinya.',
      if (deducted > amount) 'potongan': 'Lebih besar dari komisinya.',
    };
    setState(() => _problems = problems);
    if (problems.isNotEmpty) return;
    final navigator = Navigator.of(context);
    await AppScope.of(context).commissions.save(
      Commission(
        id: widget.entry?.id ?? '',
        programName: _name.text.trim(),
        amount: amount,
        deducted: deducted,
        status: _status,
        earnedOn: _date,
        note: _note.text.trim(),
      ),
    );
    navigator.pop();
  }

  Future<void> _remove() async {
    final navigator = Navigator.of(context);
    await AppScope.of(context).commissions.remove(widget.entry!);
    navigator.pop();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.entry == null ? 'Catat komisi' : 'Ubah catatan',
        style: context.text.titleLarge,
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Produk atau program',
        child: TextField(
          controller: _name,
          maxLength: 120,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: 'Contoh: wajan Dapur Nusa',
            counterText: '',
            errorText: _problems['nama'],
          ),
        ),
      ),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Expanded(
            child: LabeledField(
              label: 'Komisi',
              child: RupiahField(_amount, problem: _problems['komisi']),
            ),
          ),
          Expanded(
            child: LabeledField(
              label: 'Potongan',
              child: RupiahField(
                _deducted,
                hint: '0',
                problem: _problems['potongan'],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Text('Keadaannya', style: context.text.titleSmall),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final status in CommissionStatus.values)
            ChoiceChip(
              label: Text(status.label),
              selected: _status == status,
              onSelected: (_) => setState(() => _status = status),
            ),
        ],
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Tanggal',
        child: OutlinedButton(
          onPressed: _pickDate,
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            backgroundColor: context.colors.surface,
            textStyle: context.text.bodyLarge,
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 20,
                color: context.colors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('${_date.day} ${formatMonth(_date)}')),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Catatan, boleh dikosongkan',
        child: TextField(
          controller: _note,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Contoh: ditahan karena retur',
            counterText: '',
          ),
        ),
      ),
      const SizedBox(height: 18),
      BusyButton(label: 'Simpan', onPressed: _save),
      if (widget.entry != null) ...[
        const SizedBox(height: 4),
        DangerTextButton(label: 'Hapus catatan', onPressed: _remove),
      ],
    ],
  );
}

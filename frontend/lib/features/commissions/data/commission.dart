import '../../../core/json.dart';

enum CommissionStatus {
  waiting('Menunggu cair'),
  paid('Sudah cair'),
  held('Ditahan');

  const CommissionStatus(this.label);
  final String label;
}

/// Surat yang disusun agent untuk disalin pengguna.
class Appeal {
  const Appeal({
    required this.body,
    required this.evidence,
    required this.weakness,
  });

  factory Appeal.fromJson(Json json) => Appeal(
    body: json['body']! as String,
    evidence: (json['evidence']! as List<Object?>).cast<String>(),
    weakness: json['weakness'] as String?,
  );

  final String body;
  final List<String> evidence;

  /// Hal yang bisa membuat banding ditolak, kalau ada.
  final String? weakness;
}

/// Bentuknya mengikuti `commissionSchema` di backend/src/contract/schemas.ts.
class Commission {
  const Commission({
    required this.id,
    required this.programName,
    required this.amount,
    required this.deducted,
    required this.status,
    required this.earnedOn,
    required this.note,
    this.appeal,
  });

  factory Commission.fromJson(Json json) => Commission(
    id: json['id']! as String,
    programName: json['programName']! as String,
    amount: json['amount']! as int,
    deducted: json['deducted']! as int,
    status: CommissionStatus.values.byName(json['status']! as String),
    earnedOn: DateTime.parse(json['earnedOn']! as String),
    note: json['note']! as String,
    appeal: switch (json['appeal']) {
      final Json appeal => Appeal.fromJson(appeal),
      _ => null,
    },
  );

  /// Kosong untuk catatan yang belum disimpan.
  final String id;
  final String programName;
  final int amount;

  /// Potongan yang benar-benar terjadi, ditulis pengguna.
  final int deducted;
  final CommissionStatus status;
  final DateTime earnedOn;
  final String note;
  final Appeal? appeal;

  int get net => amount - deducted;

  Json toJson() => {
    'programName': programName,
    'amount': amount,
    'deducted': deducted,
    'status': status.name,
    'earnedOn': earnedOn.toIso8601String().substring(0, 10),
    'note': note,
  };
}

/// Ringkasan yang dihitung dari semua catatan.
class CommissionSummary {
  CommissionSummary(this.entries);

  final List<Commission> entries;

  int total(CommissionStatus status) => entries
      .where((entry) => entry.status == status)
      .fold(0, (sum, entry) => sum + entry.net);

  int get deducted => entries.fold(0, (sum, entry) => sum + entry.deducted);

  /// Komisi bersih per bulan, dari yang paling lama. Berisi [count] bulan
  /// terakhir sampai bulan catatan terbaru, termasuk yang kosong.
  List<({DateTime month, int net})> months([int count = 6]) {
    if (entries.isEmpty) return const [];
    final last = entries
        .map((entry) => entry.earnedOn)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    return [
      for (var back = count - 1; back >= 0; back--)
        if (DateTime(last.year, last.month - back) case final month)
          (
            month: month,
            net: entries
                .where(
                  (entry) =>
                      entry.earnedOn.year == month.year &&
                      entry.earnedOn.month == month.month,
                )
                .fold(0, (sum, entry) => sum + entry.net),
          ),
    ];
  }

  /// Catatan dikelompokkan per bulan, terbaru dulu.
  Map<DateTime, List<Commission>> get byMonth {
    final groups = <DateTime, List<Commission>>{};
    for (final entry in entries) {
      final month = DateTime(entry.earnedOn.year, entry.earnedOn.month);
      (groups[month] ??= []).add(entry);
    }
    return groups;
  }
}

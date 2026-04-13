enum EntryType { payment, deduction, purchase }

class LedgerEntry {
  final String id;
  final EntryType type;
  final double amount;
  final DateTime date;
  final String description;
  final List<String> affectedPlayerIds;
  final String? affectedInventoryId;

  LedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.description,
    required this.affectedPlayerIds,
    this.affectedInventoryId,
  });

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      id: json['id'] ?? '',
      type: EntryType.values.firstWhere(
        (e) => e.toString() == 'EntryType.${json['type']}',
        orElse: () => EntryType.payment,
      ),
      amount: (json['amount'] ?? 0.0).toDouble(),
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      description: json['description'] ?? '',
      affectedPlayerIds: List<String>.from(json['affectedPlayerIds'] ?? []),
      affectedInventoryId: json['affectedInventoryId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
      'affectedPlayerIds': affectedPlayerIds,
      'affectedInventoryId': affectedInventoryId,
    };
  }
}

enum EntryType { payment, deduction }

class LedgerEntry {
  final String id;
  final EntryType type;
  final double amount;
  final DateTime date;
  final String description;

  LedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.description,
  });

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      id: json['id'] ?? '',
      type: json['type'] == 'payment' ? EntryType.payment : EntryType.deduction,
      amount: (json['amount'] ?? 0.0).toDouble(),
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type == EntryType.payment ? 'payment' : 'deduction',
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
    };
  }
}

class ShuttleInventory {
  final String id;
  final String name;
  final int count;
  final double costPerItem;

  ShuttleInventory({
    required this.id,
    required this.name,
    this.count = 0,
    required this.costPerItem,
  });

  factory ShuttleInventory.fromJson(Map<String, dynamic> json) {
    return ShuttleInventory(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      count: json['count'] ?? 0,
      costPerItem: (json['costPerItem'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'count': count,
      'costPerItem': costPerItem,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShuttleInventory && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

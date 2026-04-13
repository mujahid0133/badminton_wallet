class SystemStats {
  final double cashInHand;

  SystemStats({
    this.cashInHand = 0.0,
  });

  factory SystemStats.fromJson(Map<String, dynamic> json) {
    return SystemStats(
      cashInHand: (json['cashInHand'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cashInHand': cashInHand,
    };
  }
}

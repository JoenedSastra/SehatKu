class HealthEntry {
  final int? id;
  final String type;
  final String title;
  final double amount;
  final String unit;
  final DateTime createdAt;
  final String uid;

  const HealthEntry({this.id, required this.type, required this.title, required this.amount, required this.unit, required this.createdAt, this.uid = ''});

  Map<String, Object?> toMap() => {
        'id': id, 'type': type, 'title': title, 'amount': amount,
        'unit': unit, 'created_at': createdAt.toIso8601String(),
      };

  factory HealthEntry.fromMap(Map<String, Object?> map) => HealthEntry(
        id: map['id'] as int?, type: map['type'] as String,
        title: map['title'] as String, amount: (map['amount'] as num).toDouble(),
        unit: map['unit'] as String, createdAt: DateTime.parse(map['created_at'] as String),
        uid: (map['uid'] as String?) ?? '',
      );
}

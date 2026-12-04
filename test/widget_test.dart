import 'package:flutter_test/flutter_test.dart';
import 'package:sehatku/models/health_entry.dart';

void main() {
  test('HealthEntry serializes to SQLite map and back', () {
    final original = HealthEntry(
      id: 7,
      type: 'water',
      title: 'Air minum',
      amount: 250,
      unit: 'ml',
      createdAt: DateTime(2026, 12, 4, 8),
    );
    final restored = HealthEntry.fromMap(original.toMap());
    expect(restored.id, 7);
    expect(restored.type, 'water');
    expect(restored.amount, 250);
    expect(restored.unit, 'ml');
  });
}

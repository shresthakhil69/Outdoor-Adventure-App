import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/model/personal_record_model.dart';

void main() {
  test('PersonalRecordModel toMap and fromMap round trip', () {
    final record = PersonalRecordModel(
      label: 'Longest distance',
      value: 21.4,
      unit: 'km',
      activityId: 'abc123',
      achievedAt: DateTime(2025, 3, 12),
    );

    final copy = PersonalRecordModel.fromMap(record.toMap());

    expect(copy.label, 'Longest distance');
    expect(copy.value, 21.4);
    expect(copy.unit, 'km');
    expect(copy.activityId, 'abc123');
    expect(copy.achievedAt, DateTime(2025, 3, 12));
  });
}
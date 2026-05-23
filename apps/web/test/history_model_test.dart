import 'package:flutter_test/flutter_test.dart';
import 'package:uplift_manyger_web/features/history/history_model.dart';

void main() {
  group('HistoryEntry.fromJson', () {
    test('parses required fields', () {
      final json = {
        'id': 1,
        'application_id': 2,
        'status': 'Interviewing',
        'notes': 'Phone screen',
        'follow_up_date': '2024-02-01',
        'created_at': '2024-01-15T10:00:00',
      };
      final entry = HistoryEntry.fromJson(json);
      expect(entry.status, 'Interviewing');
      expect(entry.notes, 'Phone screen');
      expect(entry.followUpDate, '2024-02-01');
    });

    test('handles null optional fields', () {
      final json = {
        'id': 1,
        'application_id': 2,
        'status': 'Rejected',
        'notes': null,
        'follow_up_date': null,
        'created_at': '2024-01-15T10:00:00',
      };
      final entry = HistoryEntry.fromJson(json);
      expect(entry.notes, isNull);
      expect(entry.followUpDate, isNull);
    });
  });
}

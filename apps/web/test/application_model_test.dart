import 'package:flutter_test/flutter_test.dart';
import 'package:uplift_manyger_web/features/applications/application_model.dart';

void main() {
  group('Application.fromJson', () {
    test('parses required fields', () {
      final json = {
        'id': 1,
        'user_id': 2,
        'company': 'Acme',
        'role': 'Engineer',
        'status': 'Applied',
        'type': 'job',
        'created_at': '2024-01-01T00:00:00',
        'updated_at': '2024-01-01T00:00:00',
      };
      final app = Application.fromJson(json);
      expect(app.company, 'Acme');
      expect(app.type, 'job');
      expect(app.contacts, isEmpty);
    });

    test('parses optional fields as null', () {
      final json = {
        'id': 1,
        'user_id': 2,
        'company': 'X',
        'role': 'Y',
        'status': 'Applied',
        'type': 'gig',
        'resume_version': null,
        'notes': null,
        'latest_status': null,
        'created_at': '2024-01-01T00:00:00',
        'updated_at': '2024-01-01T00:00:00',
      };
      final app = Application.fromJson(json);
      expect(app.resumeVersion, isNull);
      expect(app.latestStatus, isNull);
    });
  });

  group('Contact.fromJson', () {
    test('parses fields', () {
      final json = {
        'id': 1,
        'application_id': 1,
        'name': 'Jane',
        'email': 'jane@co.com',
        'role': 'Recruiter',
      };
      final c = Contact.fromJson(json);
      expect(c.name, 'Jane');
      expect(c.email, 'jane@co.com');
    });
  });
}

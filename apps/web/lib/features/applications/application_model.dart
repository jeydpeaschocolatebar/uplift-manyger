class Application {
  final int id;
  final int userId;
  final String company;
  final String role;
  final String status;
  final String type;
  final String? resumeVersion;
  final String? notes;
  final String? latestStatus;
  final String createdAt;
  final String updatedAt;
  final List<Contact> contacts;

  const Application({
    required this.id,
    required this.userId,
    required this.company,
    required this.role,
    required this.status,
    required this.type,
    this.resumeVersion,
    this.notes,
    this.latestStatus,
    required this.createdAt,
    required this.updatedAt,
    this.contacts = const [],
  });

  factory Application.fromJson(Map<String, dynamic> json) => Application(
        id: json['id'] as int,
        userId: json['user_id'] as int,
        company: json['company'] as String,
        role: json['role'] as String,
        status: json['status'] as String,
        type: json['type'] as String,
        resumeVersion: json['resume_version'] as String?,
        notes: json['notes'] as String?,
        latestStatus: json['latest_status'] as String?,
        createdAt: json['created_at'] as String,
        updatedAt: json['updated_at'] as String,
        contacts: (json['contacts'] as List<dynamic>?)
                ?.map((c) => Contact.fromJson(c as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class Contact {
  final int id;
  final int applicationId;
  final String name;
  final String? email;
  final String? role;

  const Contact({
    required this.id,
    required this.applicationId,
    required this.name,
    this.email,
    this.role,
  });

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        id: json['id'] as int,
        applicationId: json['application_id'] as int,
        name: json['name'] as String,
        email: json['email'] as String?,
        role: json['role'] as String?,
      );
}

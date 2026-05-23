class HistoryEntry {
  final int id;
  final int applicationId;
  final String status;
  final String? notes;
  final String? followUpDate;
  final String createdAt;

  const HistoryEntry({
    required this.id,
    required this.applicationId,
    required this.status,
    this.notes,
    this.followUpDate,
    required this.createdAt,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        id: json['id'] as int,
        applicationId: json['application_id'] as int,
        status: json['status'] as String,
        notes: json['notes'] as String?,
        followUpDate: json['follow_up_date'] as String?,
        createdAt: json['created_at'] as String,
      );
}

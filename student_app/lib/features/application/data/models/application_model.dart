
class ApplicationModel {
  final String? applicationReference;
  final DateTime? submittedAt;
  final DateTime? editDeadline;
  final DateTime? registrationClosesAt;
  final List<SubmittedPreference> preferences;

  const ApplicationModel({
    this.applicationReference,
    this.submittedAt,
    this.editDeadline,
    this.registrationClosesAt,
    this.preferences = const [],
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      applicationReference: json['applicationReference']?.toString(),
      submittedAt: DateTime.tryParse(
        json['submittedAt']?.toString() ?? '',
      ),
      editDeadline: DateTime.tryParse(
        json['editDeadline']?.toString() ?? '',
      ),
      registrationClosesAt: DateTime.tryParse(
        json['registrationClosesAt']?.toString() ?? '',
      ),
      preferences: (json['preferences'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map(
            (item) => SubmittedPreference.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }
}

class SubmittedPreference {
  final int? departmentId;
  final String departmentName;
  final int? priority;

  const SubmittedPreference({
    this.departmentId,
    required this.departmentName,
    this.priority,
  });

  factory SubmittedPreference.fromJson(Map<String, dynamic> json) {
    return SubmittedPreference(
      departmentId: json['departmentId'] as int?,
      departmentName: json['departmentName']?.toString() ?? '',
      priority: json['priority'] as int?,
    );
  }
}

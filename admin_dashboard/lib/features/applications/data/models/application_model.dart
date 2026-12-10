class ApplicationModel {
  final int id;
  final String fullName;
  final String universityId;
  final double cumulativeGpa;
  final String status;
  final String preferences;

  const ApplicationModel({
    required this.id,
    required this.fullName,
    required this.universityId,
    required this.cumulativeGpa,
    required this.status,
    required this.preferences,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'] as int,
      fullName: json['fullName'] as String,
      universityId: json['universityId'].toString(),
      cumulativeGpa: (json['cumulativeGpa'] as num).toDouble(),
      status: json['status'] as String,
      preferences: json['preferences'] as String,
    );
  }
}
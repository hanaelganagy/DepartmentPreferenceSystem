class StudentModel {
  final int id;
  final String fullName;
  final String universityId;
  final int academicYear;
  final double cumulativeGpa;
  final String collegeName;

  StudentModel({
    required this.id,
    required this.fullName,
    required this.universityId,
    required this.academicYear,
    required this.cumulativeGpa,
    required this.collegeName,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'],
      fullName: json['fullName'],
      universityId: json['universityId'],
      academicYear: json['academicYear'],
      cumulativeGpa: (json['cumulativeGpa'] as num).toDouble(),
      collegeName: json['collegeName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'universityId': universityId,
      'academicYear': academicYear,
      'cumulativeGpa': cumulativeGpa,
      'collegeName': collegeName,
    };
  }
}

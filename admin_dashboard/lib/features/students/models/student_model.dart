class StudentModel {
  final int id;
  final String fullName;
  final String universityId;
  final double cumulativeGpa;
  final String status;
  final String program;

  StudentModel({
    required this.id,
    required this.fullName,
    required this.universityId,
    required this.cumulativeGpa,
    required this.status,
    required this.program,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] as int,
      fullName: json['fullName'] as String,
      universityId: json['universityId'] as String,
      cumulativeGpa: (json['cumulativeGpa'] as num).toDouble(),
      status: json['status'] as String,
      program: json['program'] as String,
    );
  }
}

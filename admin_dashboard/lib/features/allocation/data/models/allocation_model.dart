class AllocationActionResponse {
  final String message;

  const AllocationActionResponse({required this.message});

  factory AllocationActionResponse.fromJson(Map<String, dynamic> json) {
    return AllocationActionResponse(message: json['message'] as String);
  }
}

class AllocationResultsResponse {
  final int roundNumber;
  final int totalStudents;
  final int totalAllocated;
  final int totalUnallocated;
  final List<AllocationResultModel> results;

  const AllocationResultsResponse({
    required this.roundNumber,
    required this.totalStudents,
    required this.totalAllocated,
    required this.totalUnallocated,
    required this.results,
  });

  factory AllocationResultsResponse.fromJson(Map<String, dynamic> json) {
    return AllocationResultsResponse(
      roundNumber: (json['roundNumber'] as num).toInt(),
      totalStudents: (json['totalStudents'] as num).toInt(),
      totalAllocated: (json['totalAllocated'] as num).toInt(),
      totalUnallocated: (json['totalUnallocated'] as num).toInt(),
      results: (json['results'] as List)
          .map(
            (item) =>
                AllocationResultModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class AllocationResultModel {
  final String studentName;
  final String universityId;
  final double gpa;
  final String departmentCode;
  final bool isUnallocated;
  final int? preferenceRank;

  const AllocationResultModel({
    required this.studentName,
    required this.universityId,
    required this.gpa,
    required this.departmentCode,
    required this.isUnallocated,
    required this.preferenceRank,
  });

  factory AllocationResultModel.fromJson(Map<String, dynamic> json) {
    return AllocationResultModel(
      studentName: json['studentName'] as String,
      universityId: json['universityId'].toString(),
      gpa: (json['gpa'] as num).toDouble(),
      departmentCode: json['departmentCode'] as String,
      isUnallocated: json['isUnallocated'] as bool,
      preferenceRank: (json['preferenceRank'] as num?)?.toInt(),
    );
  }
}

class AllocationPreviewResponse {
  final AllocationSummaryModel summary;
  final List<AllocationDepartmentModel> departments;
  final int status;

  const AllocationPreviewResponse({
    required this.summary,
    required this.departments,
    required this.status,
  });

  factory AllocationPreviewResponse.fromJson(Map<String, dynamic> json) {
    final summaryJson = json['summary'] as Map<String, dynamic>;

    return AllocationPreviewResponse(
      summary: AllocationSummaryModel.fromJson(summaryJson),
      status: (json['status'] as num?)?.toInt() ?? 0,
      departments: (json['departments'] as List)
          .map(
            (item) => AllocationDepartmentModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

class AllocationSummaryModel {
  final int roundId;
  final int totalStudents;
  final int totalAccepted;
  final int totalUnallocated;
  final int csSeatsFilled;
  final int itSeatsFilled;
  final int isSeatsFilled;

  const AllocationSummaryModel({
    required this.roundId,
    required this.totalStudents,
    required this.totalAccepted,
    required this.totalUnallocated,
    required this.csSeatsFilled,
    required this.itSeatsFilled,
    required this.isSeatsFilled,
  });

  factory AllocationSummaryModel.fromJson(Map<String, dynamic> json) {
    return AllocationSummaryModel(
      roundId: (json['roundId'] as num).toInt(),
      totalStudents: (json['totalStudents'] as num).toInt(),
      totalAccepted: (json['totalAccepted'] as num).toInt(),
      totalUnallocated: (json['totalUnallocated'] as num).toInt(),
      csSeatsFilled: (json['csSeatsFilled'] as num).toInt(),
      itSeatsFilled: (json['itSeatsFilled'] as num).toInt(),
      isSeatsFilled: (json['isSeatsFilled'] as num).toInt(),
    );
  }
}

class AllocationDepartmentModel {
  final int departmentId;
  final String departmentName;
  final String code;
  final int capacity;
  final List<AllocationPreviewStudentModel> students;

  const AllocationDepartmentModel({
    required this.departmentId,
    required this.departmentName,
    required this.code,
    required this.capacity,
    required this.students,
  });

  factory AllocationDepartmentModel.fromJson(Map<String, dynamic> json) {
    return AllocationDepartmentModel(
      departmentId: (json['departmentId'] as num).toInt(),
      departmentName: json['departmentName'] as String,
      code: json['code'] as String,
      capacity: (json['capacity'] as num).toInt(),
      students: (json['students'] as List)
          .map(
            (item) => AllocationPreviewStudentModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

class AllocationPreviewStudentModel {
  final String studentName;
  final String universityId;
  final double gpa;
  final int? preferenceRank;
  final String decision;
  final bool isAcceptedHere;
  final bool isUnallocated;

  const AllocationPreviewStudentModel({
    required this.studentName,
    required this.universityId,
    required this.gpa,
    required this.preferenceRank,
    required this.decision,
    required this.isAcceptedHere,
    required this.isUnallocated,
  });

  factory AllocationPreviewStudentModel.fromJson(Map<String, dynamic> json) {
    return AllocationPreviewStudentModel(
      studentName: json['studentName'] as String,
      universityId: json['universityId'].toString(),
      gpa: (json['gpa'] as num).toDouble(),
      preferenceRank: (json['preferenceRank'] as num?)?.toInt(),
      decision: json['decision'] as String,
      isAcceptedHere: json['isAcceptedHere'] as bool,
      isUnallocated: json['isUnallocated'] as bool,
    );
  }
}

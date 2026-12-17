class AllocationResultModel {
  final String studentName;
  final String universityId;
  final double cumulativeGpa;
  final String assignedDepartment;
  final String assignedDepartmentCode;
  final int preferenceRank;
  final bool isUnallocated;
  final DateTime publishedAt;

  const AllocationResultModel({
    required this.studentName,
    required this.universityId,
    required this.cumulativeGpa,
    required this.assignedDepartment,
    required this.assignedDepartmentCode,
    required this.preferenceRank,
    required this.isUnallocated,
    required this.publishedAt,
  });

  factory AllocationResultModel.fromJson(Map<String, dynamic> json) {
    return AllocationResultModel(
      studentName: json['studentName'] as String? ?? '',
      universityId: json['universityId'] as String? ?? '',
      cumulativeGpa: (json['cumulativeGpa'] as num?)?.toDouble() ?? 0,
      assignedDepartment: json['assignedDepartment'] as String? ?? '',
      assignedDepartmentCode: json['assignedDepartmentCode'] as String? ?? '',
      preferenceRank: (json['preferenceRank'] as num?)?.toInt() ?? 0,
      isUnallocated: json['isUnallocated'] as bool? ?? false,
      publishedAt: json['publishedAt'] != null
          ? DateTime.parse(json['publishedAt'] as String)
          : DateTime.now(),
    );
  }

  /// أول كلمة من اسم الطالب عشان الـ greeting
  String get firstName {
    final trimmed = studentName.trim();
    if (trimmed.isEmpty) return 'Student';
    final first = trimmed.split(RegExp(r'\s+')).first;
    return first[0].toUpperCase() + first.substring(1);
  }

  /// "1st" / "2nd" / "3rd" / "4th"
  String get preferenceRankLabel {
    if (preferenceRank <= 0) return '';
    final suffixes = ['th', 'st', 'nd', 'rd'];
    final mod100 = preferenceRank % 100;
    final suffix = (mod100 >= 11 && mod100 <= 13)
        ? 'th'
        : suffixes[preferenceRank % 10 < 4 ? preferenceRank % 10 : 0];
    return '$preferenceRank$suffix';
  }

  /// Reference ثابت مشتق من universityId
  String get reference {
    final id = universityId.replaceAll(RegExp(r'[^0-9]'), '');
    final last5 = id.length >= 5 ? id.substring(id.length - 5) : id;
    return '#DP-$last5';
  }
}

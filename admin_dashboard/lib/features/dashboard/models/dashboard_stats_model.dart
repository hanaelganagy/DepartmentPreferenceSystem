class DashboardStatsModel {
  final int totalStudents;
  final int confirmed;
  final int drafts;
  final int notStarted;

  const DashboardStatsModel({
    required this.totalStudents,
    required this.confirmed,
    required this.drafts,
    required this.notStarted,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    int _toInt(dynamic value) {
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return DashboardStatsModel(
      totalStudents: _toInt(json['totalStudents']),
      confirmed: _toInt(json['confirmed']),
      drafts: _toInt(json['drafts']),
      notStarted: _toInt(json['notStarted']),
    );
  }
}

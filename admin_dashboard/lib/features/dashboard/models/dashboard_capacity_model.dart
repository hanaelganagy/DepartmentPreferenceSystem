class DashboardCapacityModel {
  final int totalSeats;
  final int csCapacity;
  final int itCapacity;
  final int isCapacity;

  const DashboardCapacityModel({
    required this.totalSeats,
    required this.csCapacity,
    required this.itCapacity,
    required this.isCapacity,
  });

  factory DashboardCapacityModel.fromJson(Map<String, dynamic> json) {
    int _toInt(dynamic value) {
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return DashboardCapacityModel(
      totalSeats: _toInt(json['totalSeats']),
      csCapacity: _toInt(json['csCapacity']),
      itCapacity: _toInt(json['itCapacity']),
      isCapacity: _toInt(json['isCapacity']),
    );
  }
}

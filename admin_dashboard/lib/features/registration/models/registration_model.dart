class RegistrationModel {
  final bool isActive;
  final bool isClosed;
  final String batchName;
  final DateTime opensAt;
  final DateTime closesAt;

  const RegistrationModel({
    required this.isActive,
    required this.isClosed,
    required this.batchName,
    required this.opensAt,
    required this.closesAt,
  });

  bool get isOpen => isActive && !isClosed;

  factory RegistrationModel.fromJson(Map<String, dynamic> json) {
    return RegistrationModel(
      isActive: json['isActive'] as bool,
      isClosed: json['isClosed'] as bool,
      batchName: json['batchName'] as String,
      opensAt: DateTime.parse(json['opensAt'] as String),
      closesAt: DateTime.parse(json['closesAt'] as String),
    );
  }
}

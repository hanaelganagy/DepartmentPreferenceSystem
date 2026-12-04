class RegistrationStatusModel {
  final bool isOpen;
  final String message;
  final DateTime? closesAt;
  final String? periodName;

  const RegistrationStatusModel({
    required this.isOpen,
    required this.message,
    required this.closesAt,
    required this.periodName,
  });

  factory RegistrationStatusModel.fromJson(Map<String, dynamic> json) {
    return RegistrationStatusModel(
      isOpen: json['isOpen'] as bool,
      message: json['message'] as String,
      closesAt: json['closesAt'] == null
          ? null
          : DateTime.parse(json['closesAt'] as String),
      periodName: json['periodName'] as String?,
    );
  }
}

class MemberModel {
  final int id;
  final String phoneNumber;
  final String fullName;
  final int currentPoints;
  final String? refreshToken;
  MemberModel({
    required this.id,
    required this.phoneNumber,
    required this.fullName,
    required this.currentPoints,
    this.refreshToken,
  });
  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      id: json['id'] ?? 0,
      phoneNumber: json['phone_number'] ?? '',
      fullName: json['full_name'] ?? '',
      currentPoints: json['current_points'] ?? 0,
      refreshToken: json['refresh_token'],
    );
  }
}

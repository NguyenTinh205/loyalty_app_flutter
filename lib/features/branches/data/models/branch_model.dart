class BranchModel {
  final int id;
  final String name;
  final String address;
  final String phone;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;

  BranchModel({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      isActive: json['is_active'] == true || json['is_active'] == 1,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

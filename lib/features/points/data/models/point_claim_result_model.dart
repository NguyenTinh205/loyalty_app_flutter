class PointClaimResultModel {
  final int invoiceId;
  final int pointsEarned;
  final int currentPoints;
  final bool isUpgraded;
  final String? newTierName;

  const PointClaimResultModel({
    required this.invoiceId,
    required this.pointsEarned,
    required this.currentPoints,
    required this.isUpgraded,
    this.newTierName,
  });

  factory PointClaimResultModel.fromJson(Map<String, dynamic> json) {
    // Hỗ trợ trích xuất nếu data bị lồng trong key 'data' của backend response
    final targetJson = (json['data'] is Map<String, dynamic>) 
        ? json['data'] as Map<String, dynamic> 
        : json;

    return PointClaimResultModel(
      invoiceId: int.tryParse(targetJson['invoice_id']?.toString() ?? targetJson['invoice']?['id']?.toString() ?? '') ?? 0,
      pointsEarned: int.tryParse(targetJson['points_earned']?.toString() ?? 
                                 targetJson['pointsEarned']?.toString() ?? 
                                 targetJson['points']?.toString() ?? 
                                 targetJson['expected_points']?.toString() ?? 
                                 targetJson['expectedPoints']?.toString() ?? 
                                 targetJson['invoice']?['points_earned']?.toString() ?? 
                                 targetJson['invoice']?['pointsEarned']?.toString() ?? 
                                 targetJson['invoice']?['points']?.toString() ?? 
                                 targetJson['transaction']?['points']?.toString() ?? 
                                 targetJson['transaction']?['points_earned']?.toString() ?? 
                                 targetJson['transaction']?['pointsEarned']?.toString() ?? 
                                 '') ?? 0,
      currentPoints: int.tryParse(targetJson['current_points']?.toString() ?? 
                                  targetJson['currentPoints']?.toString() ?? 
                                  targetJson['points']?.toString() ?? 
                                  targetJson['member']?['current_points']?.toString() ?? 
                                  targetJson['member']?['currentPoints']?.toString() ?? 
                                  targetJson['member']?['points']?.toString() ?? 
                                  targetJson['transaction']?['member']?['current_points']?.toString() ?? 
                                  targetJson['transaction']?['member']?['points']?.toString() ?? 
                                  targetJson['invoice']?['member']?['current_points']?.toString() ?? 
                                  targetJson['invoice']?['member']?['points']?.toString() ?? 
                                  '') ?? 0,
      isUpgraded: targetJson['is_upgraded'] is bool ? targetJson['is_upgraded'] : (targetJson['is_upgraded']?.toString() == 'true'),
      newTierName: targetJson['new_tier_name']?.toString() ?? targetJson['newTierName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'invoice_id': invoiceId,
      'points_earned': pointsEarned,
      'current_points': currentPoints,
      'is_upgraded': isUpgraded,
      'new_tier_name': newTierName,
    };
  }
}

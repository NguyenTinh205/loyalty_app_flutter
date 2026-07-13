import '../../domain/entities/point_transaction.dart';

class PointTransactionModel extends PointTransaction {
  const PointTransactionModel({
    required super.id,
    required super.memberId,
    required super.transactionType,
    required super.points,
    super.multiplierApplied = 1.0,
    super.description,
    required super.createdAt,
  });

  factory PointTransactionModel.fromJson(Map<String, dynamic> json) {
    PointTransactionType type = PointTransactionType.earn;
    final typeStr = json['transaction_type']?.toString().toUpperCase();
    if (typeStr == 'EARN') {
      type = PointTransactionType.earn;
    } else if (typeStr == 'REDEEM') {
      type = PointTransactionType.redeem;
    } else if (typeStr == 'REFUND') {
      type = PointTransactionType.refund;
    } else if (typeStr == 'ADJUST') {
      type = PointTransactionType.adjust;
    } else if (typeStr == 'EXPIRE') {
      type = PointTransactionType.expire;
    }

    final rawPoints = int.tryParse(json['points']?.toString() ?? '') ?? 0;
    final points = rawPoints.abs();

    return PointTransactionModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      memberId: int.tryParse(json['member_id']?.toString() ?? '') ?? 0,
      transactionType: type,
      points: points,
      multiplierApplied: double.tryParse(json['multiplier_applied']?.toString() ?? '') ?? 1.0,
      description: json['description']?.toString(),
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'].toString()) : DateTime.now(),
    );
  }
}

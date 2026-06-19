import 'package:equatable/equatable.dart';

enum PointTransactionType { earn, redeem, refund, adjust, expire }

class PointTransaction extends Equatable {
  final int id;
  final int memberId;
  final PointTransactionType transactionType;
  final int points;
  final double multiplierApplied;
  final String? description;
  final DateTime createdAt;

  const PointTransaction({
    required this.id,
    required this.memberId,
    required this.transactionType,
    required this.points,
    this.multiplierApplied = 1.0,
    this.description,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        memberId,
        transactionType,
        points,
        multiplierApplied,
        description,
        createdAt,
      ];
}

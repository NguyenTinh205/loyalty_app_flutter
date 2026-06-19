import 'package:equatable/equatable.dart';

class MembershipTier extends Equatable {
  final int id;
  final String tierName;
  final int minPoints;
  final double pointMultiplier;
  final String? benefits;
  final String? colorCode;

  const MembershipTier({
    required this.id,
    required this.tierName,
    required this.minPoints,
    required this.pointMultiplier,
    this.benefits,
    this.colorCode,
  });

  @override
  List<Object?> get props => [id, tierName, minPoints, pointMultiplier, benefits, colorCode];
}

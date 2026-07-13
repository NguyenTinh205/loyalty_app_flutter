import 'package:equatable/equatable.dart';
import '../../data/models/point_preview_model.dart';
import '../../data/models/point_claim_result_model.dart';

abstract class PointsState extends Equatable {
  const PointsState();

  @override
  List<Object?> get props => [];
}

class PointsInitial extends PointsState {}

class PointsPreviewLoading extends PointsState {}

class PointsPreviewSuccess extends PointsState {
  final PointPreviewModel preview;
  final String token;

  const PointsPreviewSuccess({required this.preview, required this.token});

  @override
  List<Object?> get props => [preview, token];
}

class PointsClaimLoading extends PointsState {}

class PointsClaimSuccess extends PointsState {
  final PointClaimResultModel result;

  const PointsClaimSuccess({required this.result});

  @override
  List<Object?> get props => [result];
}

class PointsFailure extends PointsState {
  final String errorMessage;

  const PointsFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}

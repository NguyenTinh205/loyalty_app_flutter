import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/api_error_handler.dart';
import '../../domain/repositories/points_repository.dart';
import 'points_state.dart';

class PointsCubit extends Cubit<PointsState> {
  final PointsRepository pointsRepository;

  PointsCubit({required this.pointsRepository}) : super(PointsInitial());

  Future<void> loadPreview(String token) async {
    emit(PointsPreviewLoading());
    try {
      final preview = await pointsRepository.previewClaimPoints(token);
      emit(PointsPreviewSuccess(preview: preview, token: token));
    } catch (e) {
      emit(PointsFailure(errorMessage: ApiErrorHandler.getErrorMessage(e)));
    }
  }

  Future<void> confirmClaim(String token) async {
    emit(PointsClaimLoading());
    try {
      final result = await pointsRepository.claimPoints(token);
      emit(PointsClaimSuccess(result: result));
    } catch (e) {
      emit(PointsFailure(errorMessage: ApiErrorHandler.getErrorMessage(e)));
    }
  }

  void reset() {
    emit(PointsInitial());
  }
}

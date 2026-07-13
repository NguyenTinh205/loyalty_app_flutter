import '../../domain/repositories/points_repository.dart';
import '../datasources/points_remote_data_source.dart';
import '../models/point_preview_model.dart';
import '../models/point_claim_result_model.dart';

class PointsRepositoryImpl implements PointsRepository {
  final PointsRemoteDataSource remoteDataSource;

  PointsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PointPreviewModel> previewClaimPoints(String token) {
    return remoteDataSource.previewClaimPoints(token);
  }

  @override
  Future<PointClaimResultModel> claimPoints(String token) {
    return remoteDataSource.claimPoints(token);
  }
}

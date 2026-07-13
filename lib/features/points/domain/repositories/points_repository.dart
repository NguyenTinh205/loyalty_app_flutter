import '../../data/models/point_preview_model.dart';
import '../../data/models/point_claim_result_model.dart';

abstract class PointsRepository {
  Future<PointPreviewModel> previewClaimPoints(String token);
  Future<PointClaimResultModel> claimPoints(String token);
}

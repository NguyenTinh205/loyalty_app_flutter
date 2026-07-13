import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/point_preview_model.dart';
import '../models/point_claim_result_model.dart';

abstract class PointsRemoteDataSource {
  Future<PointPreviewModel> previewClaimPoints(String token);
  Future<PointClaimResultModel> claimPoints(String token);
}

class PointsRemoteDataSourceImpl implements PointsRemoteDataSource {
  final Dio dio;
  final TokenStorage tokenStorage;

  PointsRemoteDataSourceImpl(this.dio, this.tokenStorage);

  @override
  Future<PointPreviewModel> previewClaimPoints(String token) async {
    final accessToken = await tokenStorage.getAccessToken();
    final response = await dio.get(
      '/api/member/self-payment/preview',
      queryParameters: {'token': token},
      options: Options(
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      ),
    );

    if (response.data['success'] == true) {
      return PointPreviewModel.fromJson(response.data['data']);
    } else {
      throw Exception(response.data['message'] ?? 'Xem trước thông tin tích điểm thất bại');
    }
  }

  @override
  Future<PointClaimResultModel> claimPoints(String token) async {
    final accessToken = await tokenStorage.getAccessToken();
    final response = await dio.post(
      '/api/member/self-payment/checkout',
      data: {'token': token},
      options: Options(
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      ),
    );

    debugPrint("DEBUG: Tích điểm thành công. API response: ${response.data}");

    if (response.data['success'] == true) {
      final responseData = response.data['data'];
      final actualData = (responseData != null && responseData['data'] is Map<String, dynamic>)
          ? responseData['data']
          : responseData;
      return PointClaimResultModel.fromJson(actualData ?? {});
    } else {
      throw Exception(response.data['message'] ?? 'Tích lũy điểm thất bại');
    }
  }
}

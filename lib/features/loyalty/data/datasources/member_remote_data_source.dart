import 'package:dio/dio.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/member_model.dart';

abstract class MemberRemoteDataSource {
  Future<MemberModel> getMemberCard();
  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String dob,
    required String gender,
  });
}

class MemberRemoteDataSourceImpl implements MemberRemoteDataSource {
  final Dio dio;
  final TokenStorage tokenStorage;

  MemberRemoteDataSourceImpl(this.dio, this.tokenStorage);

  @override
  Future<MemberModel> getMemberCard() async {
    final response = await dio.get('/api/member/profile');
    if (response.data['success'] == true) {
      return MemberModel.fromJson(response.data['data']);
    } else {
      throw Exception(response.data['message'] ?? 'Lấy thông tin thành viên thất bại');
    }
  }

  @override
  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String dob,
    required String gender,
  }) async {
    final token = await tokenStorage.getAccessToken();
    final requestData = {
      'full_name': fullName,
      'email': email,
      'gender': gender,
    };
    print('====================== [UPDATE PROFILE REQUEST] ======================');
    print('Payload gửi BE: $requestData');
    print('Token: Bearer $token');
    print('======================================================================');

    final response = await dio.put(
      '/api/member/profile',
      data: requestData,
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );
    if (response.data['success'] != true) {
      throw Exception(response.data['message'] ?? 'Cập nhật thông tin thất bại');
    }
  }
}


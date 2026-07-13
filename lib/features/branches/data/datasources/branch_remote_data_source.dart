import 'package:dio/dio.dart';
import '../models/branch_model.dart';

abstract class BranchRemoteDataSource {
  Future<List<BranchModel>> getBranches();
}

class BranchRemoteDataSourceImpl implements BranchRemoteDataSource {
  final Dio dio;

  BranchRemoteDataSourceImpl(this.dio);

  @override
  Future<List<BranchModel>> getBranches() async {
    final response = await dio.get('/api/branches');
    if (response.data['success'] == true) {
      final dataMap = response.data['data'];
      final List storesList = (dataMap != null && dataMap['stores'] != null)
          ? dataMap['stores'] as List
          : [];
      return storesList.map((e) => BranchModel.fromJson(e)).toList();
    } else {
      throw Exception(response.data['message'] ?? 'Lấy danh sách cửa hàng thất bại');
    }
  }
}

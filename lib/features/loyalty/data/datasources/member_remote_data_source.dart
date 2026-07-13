import 'package:dio/dio.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/member_model.dart';
import '../models/voucher_model.dart';
import '../models/redeem_result_model.dart';
import '../models/member_voucher_model.dart';
import '../models/invoice_model.dart';
import '../models/point_transaction_model.dart';

abstract class MemberRemoteDataSource {
  Future<MemberModel> getMemberCard();
  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String dob,
    required String gender,
  });
  Future<List<VoucherModel>> getRedeemableVouchers();
  Future<RedeemResultModel> redeemVoucher(int voucherId);
  Future<List<MemberVoucherModel>> getMyVouchers({String? status});
  Future<List<InvoiceModel>> getInvoiceHistory();
  Future<List<PointTransactionModel>> getPointHistory();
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
      throw Exception(
        response.data['message'] ?? 'Lấy thông tin thành viên thất bại',
      );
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
    print(
      '====================== [UPDATE PROFILE REQUEST] ======================',
    );
    print('Payload gửi BE: $requestData');
    print('Token: Bearer $token');
    print(
      '======================================================================',
    );

    final response = await dio.put(
      '/api/member/profile',
      data: requestData,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    if (response.data['success'] != true) {
      throw Exception(
        response.data['message'] ?? 'Cập nhật thông tin thất bại',
      );
    }
  }

  @override
  Future<List<VoucherModel>> getRedeemableVouchers() async {
    final response = await dio.get('/api/member/vouchers/redeemable');
    if (response.data['success'] == true) {
      final list = response.data['data'] as List;
      return list.map((e) => VoucherModel.fromJson(e)).toList();
    } else {
      throw Exception(
        response.data['message'] ?? 'Lấy danh sách đổi voucher thất bại',
      );
    }
  }

  @override
  Future<RedeemResultModel> redeemVoucher(int voucherId) async {
    final response = await dio.post(
      '/api/member/vouchers/redeem',
      data: {'voucher_id': voucherId},
    );
    if (response.data['success'] == true) {
      return RedeemResultModel.fromJson(response.data['data']);
    } else {
      throw Exception(response.data['message'] ?? 'Đổi voucher thất bại');
    }
  }

  @override
  Future<List<MemberVoucherModel>> getMyVouchers({String? status}) async {
    final Map<String, dynamic> queryParams = {};
    if (status != null) {
      queryParams['status'] = status;
    }
    final response = await dio.get(
      '/api/member/vouchers',
      queryParameters: queryParams,
    );
    if (response.data['success'] == true) {
      final list = response.data['data'] as List;
      return list.map((e) => MemberVoucherModel.fromJson(e)).toList();
    } else {
      throw Exception(
        response.data['message'] ?? 'Lấy danh sách voucher thất bại',
      );
    }
  }

  @override
  Future<List<InvoiceModel>> getInvoiceHistory() async {
    final response = await dio.get('/api/member/invoices');
    if (response.data['success'] == true) {
      final list = response.data['data'] as List;
      return list.map((e) => InvoiceModel.fromJson(e)).toList();
    } else {
      throw Exception(
        response.data['message'] ?? 'Lấy lịch sử hóa đơn thất bại',
      );
    }
  }

  @override
  Future<List<PointTransactionModel>> getPointHistory() async {
    final response = await dio.get('/api/member/point-history');
    if (response.data['success'] == true) {
      final list = response.data['data'] as List;
      return list.map((e) => PointTransactionModel.fromJson(e)).toList();
    } else {
      throw Exception(
        response.data['message'] ?? 'Lấy lịch sử điểm thất bại',
      );
    }
  }
}

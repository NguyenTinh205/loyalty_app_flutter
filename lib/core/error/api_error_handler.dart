// lib/core/error/api_error_handler.dart
import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Kết nối mạng quá hạn. Vui lòng kiểm tra lại đường truyền internet.';
          
        case DioExceptionType.connectionError:
          // Bắt trường hợp lỗi mạng tầng trình duyệt (CORS hoặc mất kết nối mạng)
          return 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra internet hoặc cấu hình CORS.';
          
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final responseData = error.response?.data;

          // 1. Kiểm tra xem có thông điệp lỗi chi tiết từ Backend gửi về hay không
          if (responseData is Map<String, dynamic> && responseData.containsKey('message')) {
            final serverMessage = responseData['message'].toString();

            // TÍCH HỢP BẮT LỖI SỐ ĐIỆN THOẠI CHƯA XÁC THỰC CỦA TWILIO TỪ BACKEND
            if (serverMessage.contains('unverified') || serverMessage.contains('Trial accounts')) {
              return 'Lỗi Twilio: Số điện thoại này chưa được đăng ký xác thực trong danh sách thử nghiệm (Verified Caller IDs).';
            }
            return serverMessage;
          }

          // 2. Phân tích dựa trên các mã HTTP Status Code chuẩn
          switch (statusCode) {
            case 400:
              return 'Yêu cầu không hợp lệ (Mã lỗi 400).';
            case 401:
              return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
            case 403:
              return 'Bạn không có quyền thực hiện hành động này.';
            case 404:
              return 'Không tìm thấy đường dẫn dịch vụ yêu cầu (Mã lỗi 404).';
            case 502:
              return 'Cổng kết nối máy chủ gặp sự cố (Mã lỗi 502).';
            case 503:
              // Xử lý lỗi hệ thống mạng ngrok sập hoặc Backend chưa khởi động
              return 'Máy chủ dịch vụ hiện không khả dụng (Lỗi Ngrok 503 hoặc Backend chưa bật).';
            case 504:
              return 'Máy chủ phản hồi quá lâu (Mã lỗi 504).';
            default:
              return 'Hệ thống gặp sự cố (Mã lỗi $statusCode). Vui lòng thử lại sau.';
          }
          
        default:
          return 'Đã xảy ra lỗi mạng không xác định. Vui lòng thử lại.';
      }
    }
    
    // Xử lý các lỗi ngoại lệ thông thường khác (như lỗi ép kiểu dữ liệu, null...)
    return error.toString().replaceAll('Exception: ', '');
  }
}
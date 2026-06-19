//1
#  1.1. Cấu hình Network Client (dio_client.dart)
    Tạo một file cấu hình Dio hệ thống để dùng chung, cấu hình sẵn baseUrl trỏ đến link ngrok của bạn.
# 1.2. Tạo lớp quản lý Token bảo mật (token_storage.dart)
    Dùng flutter_secure_storage để lưu lại access_token và refresh_token sau khi đăng nhập thành công.
# 1.3. Định nghĩa các Data Models (Tầng Data)
    A. Model cho Thành viên (member_model.dart)
    B. Model phản hồi Xác thực tổng quát (auth_response_model.dart)
# 1.4. Thiết lập Kết quả trung gian cho tầng Domain (verify_otp_result.dart)
    Đúng như mục 2.2 trong kế hoạch của bạn, lớp này giúp tầng Repository đóng gói kết quả từ Data chuyển lên tầng Bloc xử lý logic điều hướng.

//2 Tầng này chịu trách nhiệm hiện thực hóa các interface từ tầng Domain và trực tiếp làm việc với nguồn dữ liệu (Network/API).
# 2.1. Tạo AuthRemoteDataSource (Tầng Data)
    Đây là nơi chứa các hàm gọi trực tiếp tới API bằng Dio.
# 2.2 2.2. Triển khai cấu trúc và logic nghiệp vụ: auth_repository_impl.dart

//3 Tầng Core Layer (Cấu hình Dependency Injection)

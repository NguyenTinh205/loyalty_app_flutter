# Tổng hợp Chức năng Ứng dụng & Các Biện pháp Tối ưu hóa

Tài liệu này tóm tắt toàn bộ các tính năng cốt lõi của ứng dụng **Loyalty Buffet** và các biện pháp tối ưu hóa hiệu năng đã được áp dụng trong quá trình phát triển.

---

## 1. Tóm tắt các Chức năng Cốt lõi của Ứng dụng

Ứng dụng Khách hàng Thân thiết (**Loyalty App**) được thiết kế với kiến trúc **Feature-first Clean Architecture** trên nền tảng Flutter, bao gồm các tính năng chính sau:

*   **Xác thực & Bảo mật (Auth)**:
    *   Đăng ký và Đăng nhập thông qua số điện thoại và xác thực mã OTP.
    *   Tích hợp đăng nhập nhanh bằng sinh trắc học (Biometric: Vân tay/FaceID).
    *   Quản lý cơ chế tự động đính kèm và làm mới Token (Access Token & Refresh Token) bảo mật thông qua `FlutterSecureStorage`.
*   **Trang chủ & Tích điểm (Home & Loyalty)**:
    *   Hiển thị Thẻ thành viên số hóa dưới dạng mã vạch (Barcode) hoặc mã QR để quét tích điểm trực tiếp tại quầy.
    *   Theo dõi hạng thành viên hiện tại (Thành viên Mới, Vàng, Kim Cương...) và tiến trình tích điểm.
*   **Ví Ưu đãi & Đổi thưởng (Rewards)**:
    *   Hiển thị danh sách các chương trình khuyến mãi và voucher ưu đãi hiện có.
    *   Cho phép khách hàng quy đổi điểm tích lũy thành Voucher giảm giá và lưu vào ví Voucher cá nhân.
*   **Đặt bàn trước (Booking/Reservation)**:
    *   Quy trình đặt bàn nhanh chóng: Chọn chi nhánh, chọn ngày giờ, số lượng khách và vị trí ngồi mong muốn.
    *   Quản lý trạng thái và nhận thông báo xác nhận lịch hẹn từ hệ thống.
*   **Lịch sử Giao dịch (History)**:
    *   Xem lịch sử hóa đơn thanh toán chi tiết tại các chi nhánh.
    *   Theo dõi lịch sử biến động điểm thưởng (cộng điểm khi thanh toán, trừ điểm khi đổi ưu đãi).
*   **Thông báo (Notifications)**:
    *   Nhận thông tin đẩy thời gian thực (Push Notifications) qua Firebase Cloud Messaging (FCM) về: biến động điểm, voucher mới, xác nhận đặt bàn hoặc nâng hạng thẻ.
*   **Quản lý Tài khoản (Profile)**:
    *   Cập nhật thông tin cá nhân (họ tên, ngày sinh, email...) và theo dõi lịch sử thăng/hạ hạng thẻ thành viên.

---

## 2. Tóm tắt các Biện pháp Tối ưu hóa Hiệu năng (Performance Optimization)
*(Tóm tắt từ tài liệu chi tiết: [toiuuhoa.md](file:///d:/DATN/LoyaltyApp_Flutter/loyalty_app/docs/toiuuhoa.md))*

Để ứng dụng vận hành mượt mà đạt tốc độ phản hồi từ **60 - 120 FPS**, dự án đã triển khai 3 giải pháp tối ưu hóa Rendering Pipeline của Flutter:

1.  **Tách hàm UI thành Standalone Const Class (Tránh Rebuild)**:
    *   *Vấn đề*: Sử dụng các hàm phụ dạng `_buildWidget()` khiến Flutter phải dựng lại (rebuild) Widget liên tục mỗi khi màn hình gọi `setState`.
    *   *Giải pháp*: Chuyển đổi toàn bộ Helper Methods thành các lớp Widget độc lập kế thừa `StatelessWidget` và khai báo constructor `const`.
    *   *Kết quả*: Flutter lưu chúng vào bộ nhớ đệm (Cache) và bỏ qua việc dựng lại nếu dữ liệu không đổi, giúp giao diện không bị giật lag.
2.  **Áp dụng Vách ngăn đồ họa (RepaintBoundary)**:
    *   *Vấn đề*: Thẻ thành viên (chứa Gradient, Barcode, đổ bóng) và các hiệu ứng đặt bàn (Booking Overlay) tiêu tốn nhiều tài nguyên GPU để vẽ lại liên tục khi cuộn màn hình.
    *   *Giải pháp*: Bọc các khu vực đồ họa phức tạp này trong widget `RepaintBoundary` để cô lập chúng.
    *   *Kết quả*: Khi có hiệu ứng chuyển động, thiết bị chỉ vẽ lại đúng khu vực chuyển động đó, giữ nguyên phần đồ họa tĩnh phức tạp xung quanh, giảm tải tối đa cho GPU.
3.  **Tối ưu bộ nhớ bằng từ khóa `const`**:
    *   *Giải pháp*: Sử dụng từ khóa `const` trước các Widget tĩnh (không thay đổi nội dung).
    *   *Kết quả*: Bộ biên dịch Dart chỉ cấp phát bộ nhớ một lần duy nhất tại thời điểm khởi chạy ứng dụng, giúp tiết kiệm RAM đáng kể.

# Kiểm thử thiết bị với fixture LMS

Fixture chỉ lắng nghe trên `127.0.0.1:18787`, không kết nối cơ sở dữ liệu
hay API production. Tất cả tài khoản và dữ liệu đều là dữ liệu mô phỏng.

1. Từ thư mục app, chạy `node integration_test/fixtures/platform_audit.cjs` và giữ terminal mở.
2. Android Emulator: chạy `adb -s <device-id> reverse tcp:18787 tcp:18787`.
   iOS Simulator dùng trực tiếp loopback của máy Mac.
3. Chạy:
   ```sh
   flutter test --no-pub integration_test/platform_audit_test.dart -d <device-id> \
     --dart-define=API_BASE_URL=http://127.0.0.1:18787 --reporter expanded
   ```
4. Nếu Android mới cài hỏi quyền thông báo, chọn Cho phép hoặc Không cho phép
   để test tiếp tục. Sau khi xong, dừng fixture bằng Ctrl+C.

Bộ test kiểm tra onboarding, đăng nhập qua form, khôi phục phiên cho ba vai trò,
các tab, dashboard, danh sách người dùng/danh mục, quản lý khoá học, thông báo
rỗng và giá khuyến mãi. Fixture không mô phỏng thanh toán, phát video thật
hoặc nhận thông báo đẩy qua hệ điều hành. Không chạy các suite tích hợp được
ghi chú có thao tác ghi production khi dùng bộ fixture này.

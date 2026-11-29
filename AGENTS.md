# Hướng dẫn dự án

- Giao tiếp, tài liệu và commit bằng tiếng Việt; giữ thuật ngữ kỹ thuật và tên định danh tiếng Anh.
- Với UI Flutter, import `package:lms/apps/ui/app_ui.dart` và dùng component `App*` cho các mẫu đã có: `AppButton` cho nút hành động, `AppIconButton` cho nút icon, `AppFloatingButton` cho FAB, và component dialog, sheet, form, layout tương ứng. Dùng `AppSize` và `AppTokens` cho kích thước; dùng `AppTheme`, `AppColors`, `AppSpacing` và `AppRadius` làm nguồn màu, chữ và token nền tảng.
- Trạng thái tải nội dung dùng `AppLoadingState` hoặc `AppSkeleton` phù hợp bố cục. Giữ thông tin trạng thái cho accessibility và hỗ trợ giảm chuyển động.
- Không tự định nghĩa lại style chung trong từng màn hình. Ngoại lệ đặc thù được phép cấu hình tại nơi sử dụng khi cần; không thay đổi nghiệp vụ chỉ để đồng nhất giao diện.
- Khi thêm mẫu dùng chung, mở rộng component hoặc token hiện có trước khi tạo API song song; đảm bảo light/dark, responsive và các trạng thái tương tác.
- Không thêm dependency, sửa test hiện có, file generated hoặc lockfile nếu chưa được yêu cầu. Kiểm tra thay đổi sẵn có trước khi sửa và chỉ commit phần được yêu cầu.

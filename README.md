![Banner MindBridge LMS với giao diện trên iPhone và Android](docs/showcase/banner.png)

# MindBridge LMS

Ứng dụng học tập trực tuyến trên di động dành cho học viên, giảng viên và quản trị viên. Học viên có thể tìm khóa học, xem video bài giảng, làm bài kiểm tra và theo dõi tiến độ ngay trong ứng dụng.

## Tính năng

| Vai trò | Chức năng |
| --- | --- |
| **Học viên** | Tìm kiếm, lưu và đăng ký khóa học, xem video bài giảng, theo dõi tiến độ, gửi đánh giá, làm quiz và xem kết quả. |
| **Giảng viên** | Tạo và quản lý khóa học, bài học, quiz và câu hỏi. Hệ thống hỗ trợ sinh câu hỏi bằng AI qua API. |
| **Quản trị viên** | Xem thống kê, quản lý tài khoản và danh mục, duyệt khóa học và yêu cầu trở thành giảng viên. |

Ứng dụng hỗ trợ giao diện sáng và tối, chỉnh sửa hồ sơ và nhận thông báo.

## Hình ảnh ứng dụng

Ảnh chụp từ bản Android với dữ liệu minh họa. Banner sử dụng khung thiết bị iPhone và Android.

| Trang chủ | Chi tiết khóa học | Bài học | Khóa học của tôi |
| :---: | :---: | :---: | :---: |
| <img src="docs/showcase/home-light.png" alt="Trang chủ và danh sách khóa học" width="200"> | <img src="docs/showcase/course-detail.png" alt="Chi tiết khóa học" width="200"> | <img src="docs/showcase/lesson.png" alt="Màn hình xem bài học" width="200"> | <img src="docs/showcase/my-courses.png" alt="Danh sách khóa học đã đăng ký" width="200"> |

| Chào mừng | Danh sách quiz | Kết quả quiz | Giao diện tối |
| :---: | :---: | :---: | :---: |
| <img src="docs/showcase/welcome.png" alt="Màn hình chào mừng" width="200"> | <img src="docs/showcase/quiz.png" alt="Danh sách bài kiểm tra" width="200"> | <img src="docs/showcase/quiz-results.png" alt="Kết quả bài kiểm tra" width="200"> | <img src="docs/showcase/home-dark.png" alt="Trang chủ ở chế độ tối" width="200"> |

## Công nghệ

| Thành phần | Công nghệ |
| --- | --- |
| Ứng dụng | Flutter, Dart, BLoC/Cubit |
| API và lưu cục bộ | Dio, `shared_preferences` |
| Backend | REST API trên Cloudflare Workers, Cloudflare D1 cho dữ liệu LMS. Backend có cấu hình phát triển với Node.js. |
| Thông báo | Firebase Cloud Messaging và `flutter_local_notifications` |
| Video và giao diện | YouTube Player, bộ component `App*` dùng chung |

## Chạy dự án

### Yêu cầu

- Flutter SDK đi kèm Dart tương thích với ràng buộc `^3.7.2` trong [pubspec.yaml](pubspec.yaml).
- Android SDK, JDK 17 và thiết bị Android hoặc emulator. Ứng dụng hỗ trợ Android từ API 23.
- Kết nối tới LMS API. Ứng dụng mặc định trỏ tới API trên Cloudflare Workers.

```bash
git clone https://github.com/Tranlong291003/lms_app_flutter.git
cd lms_app_flutter
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Nếu có nhiều thiết bị, dùng `flutter run -d <device_id>`.

### Cấu hình API và Firebase

Đổi môi trường API bằng `API_BASE_URL`. URL mặc định nằm trong [ApiConfig](lib/apps/config/api_config.dart). Giá trị truyền vào là URL gốc của backend, trước phần đường dẫn `/api/...`.

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```

Với backend chạy trên máy phát triển, Android Emulator có thể truy cập máy chủ qua `10.0.2.2`. Nếu dùng thiết bị thật, dùng địa chỉ mà thiết bị có thể truy cập.

Android dùng cấu hình Firebase tại `android/app/google-services.json`. Khi đổi dự án Firebase, dùng tệp cấu hình khớp với `applicationId`. Cần hoàn tất cấu hình Firebase và APNs trước khi kiểm thử thông báo đẩy trên iOS.

## Build Android

```bash
flutter build apk --release
flutter build appbundle --release
```

| Định dạng | Đường dẫn đầu ra |
| --- | --- |
| APK | `build/app/outputs/flutter-apk/app-release.apk` |
| AAB | `build/app/outputs/bundle/release/app-release.aab` |

Để build với API khác, thêm `--dart-define=API_BASE_URL=...` vào lệnh tương ứng. Trước khi phát hành trên Google Play, cập nhật `applicationId` và cấu hình ký release trong [Gradle](android/app/build.gradle.kts). Cấu hình hiện tại dùng ID `com.example.lms` và khóa ký debug.

## Cấu trúc mã nguồn

Luồng dữ liệu chính đi từ màn hình qua BLoC/Cubit, repository và service trước khi gọi REST API.

| Đường dẫn | Nội dung |
| --- | --- |
| [`lib/apps/config/`](lib/apps/config/) | Cấu hình API, điều hướng và theme |
| [`lib/apps/ui/`](lib/apps/ui/) | Component và token giao diện dùng chung |
| [`lib/screens/`](lib/screens/) | Các màn hình theo tính năng |
| [`lib/blocs/`](lib/blocs/), [`lib/cubits/`](lib/cubits/) | Quản lý trạng thái |
| [`lib/models/`](lib/models/), [`lib/repositories/`](lib/repositories/), [`lib/services/`](lib/services/) | Mô hình dữ liệu, truy cập dữ liệu và tích hợp API |
| [`test/`](test/), [`integration_test/`](integration_test/) | Kiểm thử logic, widget và luồng trên thiết bị |

## Kiểm thử

```bash
flutter analyze
flutter test test/api_cache_test.dart test/quiz_scoring_test.dart
flutter test test/design_consistency_test.dart test/screen_layout_audit_test.dart
flutter test integration_test/ui_e2e_test.dart -d <device_id>
```

Khi chạy test tích hợp có gọi API thật, dùng môi trường QA riêng. Các luồng kiểm thử có thể tạo hoặc cập nhật dữ liệu trên backend.

- [Quy ước phát triển và giao diện](AGENTS.md)
- [Báo cáo kiểm thử API qua ứng dụng](docs/api-retest.md)

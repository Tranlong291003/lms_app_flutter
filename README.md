# MindBridge — LMS App

Ứng dụng học trực tuyến xây dựng bằng Flutter, kết nối với backend qua REST API. Ứng dụng có các chức năng dành cho học viên, mentor và admin.

## Chức năng chính

- **Học viên:** đăng ký, đăng nhập, tìm và đăng ký khóa học, xem bài giảng, theo dõi tiến độ, làm quiz, xem kết quả, lưu khóa học và quản lý hồ sơ.
- **Mentor:** quản lý khóa học, bài giảng, quiz và câu hỏi; hỗ trợ tạo câu hỏi bằng AI thông qua backend.
- **Admin:** xem thống kê, quản lý người dùng, khóa học, danh mục và yêu cầu trở thành mentor.
- **Khác:** thông báo, giao diện sáng/tối và cài đặt ứng dụng.

Một số chức năng phụ thuộc vào cấu hình và dữ liệu của backend hoặc Firebase.

## Công nghệ và cấu trúc

- Flutter, Dart; state management với `flutter_bloc` và `provider`.
- Kết nối REST API bằng `dio`; lưu dữ liệu cục bộ bằng `shared_preferences`.
- Firebase Cloud Messaging và `flutter_local_notifications` cho thông báo.
- Cấu trúc phân lớp: màn hình → BLoC/Cubit → repository → service → API.

```text
lib/
  apps/config/     Cấu hình API, điều hướng và giao diện
  apps/ui/         Component và token giao diện dùng chung
  blocs/           BLoC quản lý trạng thái
  cubits/          Cubit theo chức năng
  models/          Model dữ liệu
  repositories/    Repository
  screens/         Màn hình theo chức năng
  services/        Service và kết nối API
test/              Unit test, widget test và test tích hợp
integration_test/  Test chạy trên thiết bị hoặc emulator
```

## Chuẩn bị môi trường

- Flutter SDK tương thích với Dart `^3.7.2` trong `pubspec.yaml`. Dự án trước đây sử dụng Flutter 3.29.3 / Dart 3.7.2.
- Android SDK, Android Studio hoặc công cụ dòng lệnh Android, cùng thiết bị Android hoặc emulator. `minSdk` hiện là 23.
- JDK tương thích với Android Gradle Plugin của dự án; kiểm tra cấu hình bằng `flutter doctor -v`.
- Kết nối tới backend LMS. Android là nền tảng chính; cấu hình Firebase cho iOS chưa hoàn thiện.

Kiểm tra môi trường:

```bash
flutter --version
flutter doctor -v
flutter devices
```

## Cài đặt và chạy

Tại thư mục gốc dự án:

```bash
flutter pub get
flutter run
```

Nếu có nhiều thiết bị, chọn thiết bị bằng `flutter run -d <device_id>`; xem ID bằng `flutter devices`.

### Cấu hình backend

Mặc định ứng dụng dùng `https://lms.tranlong291003.workers.dev`, được cấu hình trong `lib/apps/config/api_config.dart`. Để dùng backend khác, truyền `API_BASE_URL` khi chạy hoặc build:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
flutter build apk --release --dart-define=API_BASE_URL=https://your-api.example.com
```

Với backend chạy trên máy tính, thiết bị thật cần dùng địa chỉ mạng mà thiết bị truy cập được; Android emulator thường dùng `10.0.2.2` để truy cập máy host. Địa chỉ `localhost` trên thiết bị trỏ về chính thiết bị đó. Nếu backend dùng HTTP, cần kiểm tra chính sách cleartext của Android; ưu tiên HTTPS khi phát hành.

### Firebase

Android dùng `android/app/google-services.json` hiện có trong repository. Nếu sử dụng Firebase project khác, thay bằng file cấu hình phù hợp với Android application ID. Firebase được khởi tạo tại `lib/main.dart`; cấu hình iOS hiện có giá trị dự phòng nên chưa đảm bảo các chức năng Firebase hoạt động trên iOS.

## Build Android

Build APK release để cài thử:

```bash
flutter build apk --release
```

File đầu ra: `build/app/outputs/flutter-apk/app-release.apk`.

Build Android App Bundle:

```bash
flutter build appbundle --release
```

File đầu ra: `build/app/outputs/bundle/release/app-release.aab`.

**Lưu ý:** cấu hình hiện tại trong `android/app/build.gradle.kts` ký bản release bằng **debug key**, và `applicationId` đang là `com.example.lms`. Trước khi phát hành lên Google Play, cần cấu hình application ID và release signing bằng keystore phù hợp. Không đưa keystore hoặc mật khẩu vào repository.

## Kiểm tra

```bash
flutter analyze
flutter test test/api_cache_test.dart
flutter test test/design_consistency_test.dart
flutter test test/screen_layout_audit_test.dart
```

Test tích hợp trên thiết bị hoặc emulator:

```bash
flutter test integration_test/ui_e2e_test.dart -d <device_id>
```

`test/live_api_integration_test.dart` gọi API thật và có thể tạo hoặc thay đổi dữ liệu. Mặc định test dùng backend production; chỉ chạy khi đã chủ động chọn môi trường test phù hợp bằng `--dart-define=API_BASE_URL=...`.

## Quy ước giao diện

Import `package:lms/apps/ui/app_ui.dart` và ưu tiên các component `App*` dùng chung. Sử dụng `AppSize`, `AppTokens`, `AppTheme`, `AppColors`, `AppSpacing` và `AppRadius` theo hướng dẫn trong `AGENTS.md`. Trạng thái tải nội dung dùng `AppLoadingState` hoặc `AppSkeleton` phù hợp bố cục.

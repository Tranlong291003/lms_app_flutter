# Kế hoạch chuẩn hóa UI/UX

## Mục tiêu và phạm vi

Xây dựng bộ component UI/UX dùng chung cho toàn ứng dụng theo cách tổ chức của Fialda RN: mỗi component như `AppText`, `AppButton` có API thống nhất, còn màn hình sử dụng lại các component đó. Sau đó refactor lần lượt toàn bộ màn hình, giữ chức năng, luồng nghiệp vụ và nhận diện hiện tại. Áp dụng theo cách phù hợp Flutter, không sao chép máy móc API React Native.

Thư mục dự kiến `lib/apps/ui/` chứa từng widget riêng; `lib/apps/ui/app_ui.dart` là file export chung. Theme và token tiếp tục có một nguồn dữ liệu tại `lib/apps/config/app_theme.dart` và `app_dimens.dart`. Tận dụng, chuyển đổi hoặc bọc các widget hiện có, tránh duy trì hai bộ component song song.

Tài liệu này là kế hoạch; các ô dưới đây chưa được thực hiện. Không thêm dependency, không sửa test hiện có hoặc file generated. Giữ nguyên các thay đổi chưa commit và kiểm tra lại trước khi sửa từng file.

## Hiện trạng khảo sát sơ bộ

- `lib/apps/config/app_theme.dart` đã có `AppPalette`, `AppTheme`, `AppColors`, theme sáng/tối và cấu hình nhiều thành phần Material.
- `lib/apps/config/app_dimens.dart` đã cung cấp các giá trị kích thước, khoảng cách và bán kính dùng chung.
- `lib/apps/utils/` đã có các widget và tiện ích như `custom_dialog.dart`, `custom_snackbar.dart`, `empty_state_widget.dart`, `loading_animation_widget.dart`, `status_chip.dart`, `customTextField.dart` và `botton.dart`.
- Một số màn hình như `login/loginWithPassword_screen.dart`, `signup/signup_screen.dart`, `forgotpassword/forgotpassword_screen.dart` vẫn tự chọn màu hoặc tạo giao diện riêng. Cần kiểm kê đầy đủ trước khi kết luận mức độ trùng lặp.
- Đã có các test liên quan trong `test/design_consistency_test.dart`, `test/layout_responsive_test.dart`, `test/screen_layout_audit_test.dart`, `test/screen_smoke_test.dart` và `integration_test/ui_e2e_test.dart`. Chưa chạy test trong lượt lập kế hoạch.
- Fialda RN tổ chức các component tại `components/ui/`, có `AppText.tsx`, `AppButton.tsx`, `AppTextInput.tsx`, `AppDialog.tsx`, các state và file export `index.ts`; theme nằm riêng trong `theme/`. Đây là tham chiếu về cấu trúc, không phải xác nhận hai dự án có cùng API hoặc giao diện.
- Kiểm kê sơ bộ lời gọi trong `lib/screens` và `lib/apps/utils`: 55 `Scaffold`, 32 `AlertDialog`, 3 `showModalBottomSheet`, 45 `TextButton`, 31 `ElevatedButton`, 33 `IconButton`, cùng các biến thể có icon, input, card, tab, navigation và selection. Số lượng là số lời gọi theo tìm kiếm, không phải số màn hình hay kết luận cuối cùng.

## Cấu trúc component dự kiến

```text
lib/apps/ui/
  app_ui.dart                 # Export các component công khai
  app_text.dart               # AppText: variant chữ theo TextTheme
  app_button.dart             # AppButton: variant và trạng thái nút
  app_text_field.dart         # AppTextField: input và validation
  app_icon_button.dart        # AppIconButton
  app_card.dart               # AppCard
  app_dialog.dart             # AppDialog
  app_snackbar.dart           # AppSnackbar
  app_loading_state.dart      # AppLoadingState
  app_empty_state.dart        # AppEmptyState
  app_error_state.dart        # AppErrorState và thử lại
  app_status_chip.dart        # AppStatusChip
```

Danh sách là điểm bắt đầu, không phải giới hạn: bổ sung component chung khác theo kết quả kiểm kê. Mỗi component cung cấp variant và tham số cần thiết để màn hình không phải tự dựng lại style hoặc hành vi thông dụng. Các widget đặc thù nghiệp vụ vẫn được phép xây dựng từ component chung; ngoại lệ Material trực tiếp cần có lý do và được ghi lại.

## Nguyên tắc thực hiện

- Giữ theme sáng/tối, nội dung, điều hướng, validation và hành vi nghiệp vụ hiện tại; chỉ thay đổi hành vi khi phát hiện vấn đề có bằng chứng và ghi rõ.
- Dùng `Theme.of(context)`, `ColorScheme`, `AppColors` và token hiện có cho vai trò phù hợp; không ép các màu hoặc layout đặc thù thành một mẫu khi ngữ nghĩa khác nhau.
- Các màn hình ưu tiên dùng component `App*` cho chữ, nút, input và các mẫu đã chuẩn hóa; component dùng theme/token bên trong. Giữ API tương thích trong lúc chuyển đổi, chỉ xóa phần cũ sau khi kiểm tra toàn bộ nơi sử dụng.
- Kiểm tra responsive, text scale, tương phản, nhãn hỗ trợ truy cập, vùng chạm, loading, empty, error và thao tác thử lại khi phù hợp. Không thay thông báo lỗi cụ thể bằng thông báo chung làm mất thông tin.
- Mỗi giai đoạn có phạm vi và kết quả kiểm chứng riêng; ghi trạng thái, lỗi tồn tại và ngoại lệ có lý do ngay trong tài liệu này.

## Các giai đoạn

### 1. Kiểm kê và chốt quy ước

- [ ] Liệt kê các màn hình theo nhóm: xác thực, học viên, khóa học/bài học/quiz, hồ sơ/cài đặt, mentor và admin; đánh dấu các file đang có thay đổi chưa commit.
- [ ] Kiểm kê màu, chữ, spacing, radius, button, input, card, app bar, dialog, snackbar và trạng thái loading/empty/error đang dùng; phân biệt phần dùng chung với ngoại lệ thực sự cần thiết.
- [ ] Chụp hoặc ghi nhận giao diện và hành vi tiêu biểu ở light/dark, màn hình hẹp và text scale lớn để làm mốc so sánh.
- [ ] Chạy `flutter analyze` và các test liên quan để ghi nhận baseline; ghi rõ lỗi đã tồn tại, không sửa hoặc bỏ qua test thất bại.
- Hoàn thành khi có danh sách vị trí cần chuyển đổi, ngoại lệ, baseline và thứ tự ưu tiên dựa trên mức độ lặp lại và rủi ro.

### 2. Xây dựng bộ component UI/UX chung

- [ ] Hoàn thiện core trước khi tiếp tục refactor màn hình: rà soát mọi biến thể button, dialog, bottom sheet, screen/app bar, input, selection, danh sách, tab/navigation, trạng thái và bố cục đang được dùng; bổ sung API còn thiếu, token size và hướng dẫn sử dụng.
- [ ] Đối chiếu API core với các tình huống thực tế và ghi lại ngoại lệ nếu không thể dùng chung. Kiểm tra thực tế light/dark, responsive, bàn phím, disabled/loading và accessibility để người dùng thực hiện sau refactor theo yêu cầu mới.
- [x] Tạo `lib/apps/ui/` và `app_ui.dart` để export các component; các component dùng theme/token hiện có.
- [x] Tạo API ban đầu cho `AppText`, `AppButton`, `AppTextField`, `AppIconButton`, `AppCard` và các component dialog, snackbar, loading, empty/error, status. Phần rà soát và mở rộng API theo nhu cầu thực tế vẫn thực hiện khi chuyển từng màn hình.
- [x] Rà soát khả năng thay thế widget cũ và bổ sung component hoặc tham số cần thiết theo kiểm kê và các màn hình thực tế.
- [x] Đảm bảo trạng thái disabled, loading, validation, focus, lỗi, khả năng truy cập và hai chế độ sáng/tối được hỗ trợ khi áp dụng.
- Không thêm hoặc chạy test trong giai đoạn triển khai theo yêu cầu mới; không sửa test hiện có.
- Hoàn thành khi một màn hình thử nghiệm dùng được API chung và các kiểm tra liên quan đạt hoặc lỗi baseline được ghi rõ.

### 3. Refactor theo từng nhóm màn hình

- [x] Xác thực: login, signup, quên mật khẩu (đã chuyển sang `App*`, chưa chạy test/kiểm tra thiết bị).
- [x] Học viên: home, danh sách khóa học, bookmark và khóa học của tôi (đã chuyển sang `App*`, chưa chạy test/kiểm tra thiết bị).
- [x] Chi tiết khóa học, bài học và quiz (đã chuyển sang `App*`, chưa chạy test/kiểm tra thiết bị).
- [x] Hồ sơ, cài đặt, thông báo và các màn hình phụ (đã chuyển sang `App*`, chưa chạy test/kiểm tra thiết bị).
- [x] Dashboard mentor và admin (đã chuyển sang `App*`, chưa chạy test/kiểm tra thiết bị).
- [ ] Sau từng nhóm, kiểm tra diff, chạy analyze/test phù hợp và đối chiếu giao diện với mốc; ghi các ngoại lệ, kết quả và việc còn lại. Không thay đồng loạt chỉ bằng tìm và thay thế.
- [x] Rà soát từng nhóm để chuyển các cách dùng `Text`, button và input trực tiếp sang component tương ứng; còn một số `.styleFrom(...)` truyền vào `style` của `AppButton` và `BottomNavigationBarExample` giữ `Scaffold` chính để điều hướng tab.

### 4. Kiểm chứng và hoàn tất

- [ ] Tìm lại các giá trị/style và cách xử lý lặp; giữ các ngoại lệ có lý do, loại bỏ API cũ chỉ khi không còn nơi sử dụng.
- [ ] Chạy `flutter analyze`, `flutter test` và build phù hợp với môi trường; báo chính xác kết quả, kể cả lỗi có sẵn.
- [ ] Kiểm tra trên thiết bị hoặc emulator sẵn có: light/dark, màn hình hẹp, text scale lớn và luồng đại diện của mỗi nhóm; chạy integration test khi môi trường và dữ liệu cho phép.
- [ ] Cập nhật hướng dẫn sử dụng `app_ui.dart`, ví dụ sử dụng các thành phần và quy tắc thêm ngoại lệ; tổng hợp các mục chưa kiểm chứng.

## Tiêu chí hoàn thành

- Toàn bộ màn hình đã được kiểm kê và dùng component `App*` tương ứng cho các mẫu đã chuẩn hóa; các trường hợp không dùng được có lý do được ghi rõ.
- Không có thay đổi ngoài ý muốn trong luồng nghiệp vụ hoặc giao diện đã đối chiếu; sáng/tối và responsive được kiểm tra thực tế trong khả năng môi trường.
- Các kiểm tra cần thiết có kết quả được ghi lại; lỗi hoặc giới hạn còn lại được nêu rõ, không coi build/test thành công là bằng chứng đã kiểm tra giao diện trên thiết bị.

## Nhật ký tiến độ

- Đã khảo sát sơ bộ cấu trúc theme, token, widget và test; lập kế hoạch. Chưa refactor, chạy test hoặc xác minh giao diện trên thiết bị trong lượt này.
- Đã cập nhật kế hoạch theo cấu trúc component dùng chung của Fialda RN sau khi kiểm tra danh sách file tham chiếu; chưa triển khai component.
- [x] Thêm bước đầu `AppText`, `AppButton` và file export `app_ui.dart`; test mới báo 2 test đạt, nhưng lệnh Flutter trả exit code 1 kèm hai dòng `The system cannot find the path specified.` Cần xác định nguyên nhân môi trường và kiểm tra lại. Chưa chuyển các màn hình sang component này; giai đoạn 2 vẫn chưa hoàn thành.
- [x] Bổ sung API core UI ban đầu theo danh sách dự kiến, sử dụng lại dialog, snackbar, empty state và status hiện có. `flutter analyze --no-pub lib/apps/ui` báo không có issue nhưng tiến trình trả exit code 1 kèm hai dòng lỗi đường dẫn; `flutter analyze --no-pub` toàn dự án báo 430 issue. Smoke test hiện có báo 29 test đạt nhưng cũng trả exit code 1; có log timeout API. Chưa xác minh giao diện trên thiết bị.
- [x] Thêm `AppTokens`, `AppSize`, skeleton và quy tắc trong `AGENTS.md`; loading mới dùng skeleton. Test `app_button_test.dart` thất bại vì vẫn yêu cầu `CircularProgressIndicator`, trái với yêu cầu skeleton mới; giữ nguyên test theo chỉ dẫn. Test `AppText` và 12 test trong `design_consistency_test.dart` đạt trong cùng lượt chạy. Cần xử lý xung đột test khi có chỉ dẫn cho phép sửa test.
- [x] Chuyển nút gửi yêu cầu trong `forgotpassword_screen.dart` sang `AppButton` và skeleton khi tải. Analyze riêng file báo một info có sẵn về `BuildContext` qua async gap; chưa kiểm tra luồng thực tế trên thiết bị. Nhóm xác thực chưa hoàn tất.
- [x] Bổ sung component core cho screen/app bar, bottom sheet, dialog nội dung tùy biến, button có icon và variant, input mật khẩu, selection, navigation/tab, avatar và surface. Analyzer core trước đó báo không có issue, nhưng exit code vẫn là 1 do wrapper báo lỗi đường dẫn. Chưa kiểm tra giao diện và tương tác thực tế; việc đối chiếu API với toàn bộ màn hình vẫn còn.
- Build preview Android trước khi nhận yêu cầu dừng test thất bại tại `:app:compileFlutterBuildDebug`: Flutter trả exit code 1. Preview tạm đã xóa; từ đây không chạy test/build phục vụ kiểm chứng theo yêu cầu mới.
- [x] Chuyển helper `botton`, `CustomTextField` sang core và nút đăng nhập mật khẩu sang `AppButton` với skeleton khi tải. Việc này ảnh hưởng các màn hình đang dùng hai helper; chưa xác minh tương tác theo yêu cầu hoãn test. Nhóm xác thực vẫn còn các vị trí chưa chuyển.
- [x] Chuyển nút đổi mật khẩu trong `change_password_screen.dart` sang `AppButton` với skeleton khi tải; chưa kiểm tra luồng trên thiết bị.
- [x] Chuyển dialog nộp bài và kết quả quiz sang `AppAlertDialog`, `AppButton`, `AppTextField`; chưa kiểm tra luồng theo yêu cầu hoãn test. Các màn hình quiz khác chưa hoàn tất.
- [x] Chuyển ba form dialog bài học, câu hỏi và quiz của mentor sang `AppAlertDialog`, `AppTextField`, `AppButton`, `AppText` và token khoảng cách; chưa kiểm tra thao tác thực tế. Dashboard mentor chưa hoàn tất.
- [x] Chuyển `QuestionListDialog` và các hộp thoại liên quan sang component dialog, button, card và list dùng chung; chưa kiểm tra thao tác thực tế.
- [x] Chuyển button và text trong `CustomDialog`, `EmptyStateWidget` sang core; các màn hình đang dùng helper này kế thừa thay đổi. Chưa kiểm tra giao diện thực tế.
- [x] Chuyển `LanguageScreen` và `SecurityScreen` sang screen, app bar, card, text và status dùng chung; chưa kiểm tra giao diện thực tế. Nhóm cài đặt còn các màn hình khác.
- [x] Chuyển `HelpScreen` và `PrivacyScreen` sang screen, app bar, card, input, button, snackbar và text chung; chưa kiểm tra giao diện hoặc thao tác mở ứng dụng ngoài.
- [x] Chuyển `InviteScreen` và `PaymentScreen` sang screen, app bar, card, text và trạng thái chung; chưa kiểm tra giao diện thực tế.
- [x] Chuyển `NotificationSettingScreen` sang screen, card, switch, button và skeleton chung; chưa kiểm tra lưu tùy chọn hoặc giao diện thực tế.
- [x] Chuyển trạng thái tải/rỗng/lỗi của `MyOngoingCoursesScreen`, `MyCompletedCoursesScreen` và card khóa học sang core; chưa kiểm tra giao diện và thao tác thực tế. Nhóm học viên vẫn còn màn hình khác.
- [x] Chuyển trạng thái tải/rỗng/lỗi và card trong `NotificationsScreen` sang component chung; chưa kiểm tra tải lại, đánh dấu đã đọc và xoá thực tế.
- [x] Chuyển trạng thái tải/rỗng/lỗi của `BookmarkScreen` sang core. Chưa kiểm tra thao tác thực tế.
- [x] Bổ sung `AppSearchAppBar` bọc hành vi tìm kiếm/menu hiện có và chuyển `BookmarkScreen` sang API chung; chưa kiểm tra tìm kiếm thực tế.
- [x] Chuyển `ListCoursescreen` và `ListMentorScreen` sang screen, app bar, skeleton và trạng thái chung; card giảng viên dùng core. Chưa kiểm tra tìm kiếm, tải ảnh hoặc điều hướng thực tế.
- [x] Chuyển text và ảnh đang tải trong `CourseCard` dùng chung sang `AppText` và `AppSkeleton`; chưa kiểm tra trên thiết bị.
- [x] Chuyển toàn bộ loading cũ, kể cả vòng xoay tùy biến và loading trong nút, sang skeleton có animation; giữ kích thước phù hợp từng vị trí và hỗ trợ giảm chuyển động.
- [x] Chuyển loading danh sách quiz/kết quả, tab bài học/đánh giá và tab bài học/quiz của mentor sang `AppLoadingState`; nút lưu bài học dùng `AppButton` khi tải. `AppLoadingState` có thể cuộn trong vùng thấp.
- [x] Chuyển loading của `BookmarkButton`, `CourseCategoryWidget`, `ListCoursesWidget` và `RoleGuard` sang skeleton phù hợp kích thước; chưa kiểm tra giao diện thực tế.
- [x] Chuyển loading toàn trang và khối dữ liệu trong dashboard admin/mentor, quản lý khóa học/người dùng, yêu cầu mentor và chi tiết giảng viên sang skeleton; chưa kiểm tra giao diện thực tế.
- [x] Chuyển loading của danh sách/câu hỏi quiz, chi tiết khóa học/bài học và nút gửi yêu cầu mentor sang skeleton; chưa kiểm tra các luồng thực tế.
- [x] Rà lại skeleton theo bố cục thực tế từng màn hình: tinh chỉnh `AppLoadingVariant.dashboard`, `profile`, `quizzes` và `lessons` sát bố cục thực tế hơn; chưa kiểm tra trên thiết bị.
- [x] Thay loading cũ trong `SplashScreen`, `EnrollButton` và `CourseManagementScreen` bằng skeleton tương ứng; chưa kiểm tra khởi động, đăng ký hoặc danh sách trên thiết bị.
- [x] Thay thế toàn bộ loading cũ còn lại (`LoadingIndicator`, `CourseFormScreen`, `CategoryManagementScreen`, `SignUpScreen`, `EditProfileScreen`) và chuẩn hóa các utils (`SocialLoginButton`, `RoleGuard`, `SearchBarWidget`).
- [x] Chuyển các màn hình và hộp thoại còn lại trong nhóm xác thực, intro, splash, học viên, chi tiết khóa học/bài học, quiz, hồ sơ, thông báo, yêu cầu mentor và dashboard mentor/admin sang component `App*`, giữ nguyên các thay đổi nghiệp vụ chưa commit của người dùng. Chưa chạy test và chưa kiểm tra trên thiết bị theo yêu cầu bàn giao.

## Sử dụng core UI

Import `package:lms/apps/ui/app_ui.dart`, sau đó chọn variant và `AppSize` theo ngữ nghĩa, ví dụ `AppText('Tiêu đề', variant: AppTextVariant.titleLarge)` hoặc `AppButton.label(onPressed: onSave, label: 'Lưu')`. `AppTextField` nhận `InputDecoration` và validator; `AppEmptyState` / `AppErrorState` nhận nội dung và hành động phù hợp ngữ cảnh. `AppSnackBar.show` chọn `AppSnackBarTone`; `AppStatusChip` nhận `StatusTone`. Dùng `AppLoadingState` cho danh sách hoặc `AppSkeleton.text`, `.avatar`, `.card` cho bố cục riêng. `AppTokens` dùng lại `AppSpacing`, `AppRadius` và `AppSizes`; màu và typography lấy từ theme. API sẽ được mở rộng khi đối chiếu các màn hình thực tế.

- [x] Đổi loading UserDetailScreen sang variant mentorDetail; skeleton mô phỏng header gradient, nút quay lại, avatar, tên, badge, thẻ giới thiệu, thông tin cá nhân và nút liên hệ. Chưa chạy test/build theo yêu cầu trước đó.

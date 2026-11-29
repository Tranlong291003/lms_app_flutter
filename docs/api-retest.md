# Báo cáo kiểm thử API qua ứng dụng Flutter

Ngày kiểm thử: 24/11/2026  
Ứng dụng: `com.example.lms` trên Android emulator `Pixel_10`  
Phương thức: thao tác UI app qua Mobile MCP. Không gọi endpoint trực tiếp từ test client, curl hay Postman.

## Cách đọc kết quả

- **HTTP 200**: có log app ghi mã phản hồi.
- **UI có dữ liệu**: thao tác trong app thành công và dữ liệu được render; chưa có log HTTP status.
- **UI rỗng**: app hiển thị trạng thái không có dữ liệu; chưa đủ để kết luận HTTP status nếu service không log response.
- **Chưa kiểm thử**: không có dữ liệu/role phù hợp hoặc thao tác sẽ ghi dữ liệu nghiệp vụ không dễ hoàn tác.
- **Không thấy nơi gọi trong service**: URL chỉ khai báo ở `ApiConfig`, không thấy service hiện hành gọi route đó.

## API được gọi bởi service

| API | Kết quả qua app | Bằng chứng / giới hạn |
|---|---|---|
| `POST /api/auth/login` | Đã kiểm thử; tài khoản QA đăng nhập thành công. | UI vào được Home và hiển thị hồ sơ; tài khoản demo `test2@gmail.com` bị app từ chối với “Email hoặc mật khẩu không đúng”. HTTP status không ghi nhận. |
| `POST /api/auth/register` | Đã kiểm thử; tạo tài khoản QA thành công. | App hiện Home sau đăng ký. Tài khoản kiểm thử vẫn còn trên backend. |
| `GET /api/auth/me` | Đã kiểm thử gián tiếp khi khôi phục session. | Đóng/mở app qua Mobile MCP vẫn trở lại Home với session và hồ sơ; chưa có HTTP status riêng cho route này. |
| `POST /api/auth/logout` | UI logout hoạt động; kết quả phía server chưa xác nhận. | App trở về màn đăng nhập. `AuthService.logout()` bỏ qua lỗi request rồi luôn xóa token local. |
| `POST /api/auth/change-password` | Đã kiểm thử qua app; đổi mật khẩu rồi khôi phục mật khẩu QA ban đầu và đăng nhập lại thành công. | Xác nhận bằng luồng UI; chưa thu HTTP status. |
| `POST /api/auth/forgot-password` | App báo yêu cầu thành công. | Chưa xác nhận email được gửi hoặc token reset dùng được. |
| `POST /api/auth/refresh` | Chưa kiểm thử. | Cần access token hết hạn/401; không chủ động làm hết hạn session trong phiên hiện tại. |
| `POST /api/auth/reset-password` | Chưa kiểm thử. | Cần token nhận qua email. |
| `GET /api/courses` | Đã kiểm thử qua Home và danh sách khóa học. | App render danh sách; tìm `React` có kết quả, chuỗi không khớp cho empty state. Không có HTTP status trong log. |
| `GET /api/course-categories` | Đã kiểm thử qua Home. | App hiển thị danh mục; chọn “Phát triển phần mềm” lọc danh sách. Không có HTTP status trong log. |
| `POST /api/course-categories/create`, `PUT /api/course-categories/update/:id`, `DELETE /api/course-categories/delete/:id` | Chưa kiểm thử. | Các thao tác quản lý danh mục; cần quyền quản trị phù hợp và có thể thay đổi dữ liệu dùng chung. |
| `GET /api/courses/:courseId` | Đã kiểm thử qua chi tiết khóa học. | App hiển thị tên, giá, đánh giá, giảng viên và nội dung. Không có HTTP status trong log. |
| `GET /api/courses/mentor/:uid` | Chưa kiểm thử. | Dùng màn quản lý khóa học của mentor; tài khoản hiện tại là student. |
| `POST /api/courses/create`, `PUT /api/courses/update/:id`, `PATCH /api/courses/:id/status`, `DELETE /api/courses/delete/:id` | Chưa kiểm thử. | Các thao tác quản lý khóa học cần mentor/admin; tạo/xóa/đổi trạng thái có ảnh hưởng dữ liệu dùng chung. |
| `GET /api/enrollments/check/:uid/:courseId` | Luồng chi tiết khóa học mở được và nút hiện “Đăng ký khoá học”. | Đây là bằng chứng UI cho trạng thái chưa đăng ký, không có HTTP status/response riêng. |
| `POST /api/enrollments/register` | Chưa kiểm thử. | Đăng ký khóa học có giá và tạo enrollment thật; không gửi để tránh giao dịch/dữ liệu khó hoàn tác. |
| `GET /api/enrollments/user/:uid` | Đã mở tab “Khoá học của tôi”; UI báo chưa có khóa học đang học. | Kết quả rỗng phù hợp tài khoản mới; HTTP status không ghi nhận. |
| `GET /api/enrollments/progress` | Chưa thấy UI/repository gọi service method này. | `CourseService.getCourseProgress()` chỉ được định nghĩa và chưa có nơi gọi bên ngoài service. |
| `GET /api/lessons/courses/:courseId/:uid` | Đã kiểm thử qua tab Bài học. | App hiển thị ba bài học; không có HTTP status. |
| `GET /api/lessons/detail/:lessonId` | Đã kiểm thử qua chi tiết bài đầu. | App hiển thị tiêu đề, nội dung, thời lượng, ngày tạo, thứ tự. Không có HTTP status. |
| `POST /api/lessons/complete` | Chưa kiểm thử. | Ghi tiến độ học; không có đường hoàn tác rõ trong app. |
| `POST /api/lessons/create`, `PUT /api/lessons/update/:id`, `DELETE /api/lessons/delete/:id` | Chưa kiểm thử. | Các thao tác quản lý lesson; tài khoản student không có quyền phù hợp. |
| `GET /api/bookmarks/:uid` | Đã kiểm thử qua danh sách đã lưu. | Thêm/xóa bookmark qua app làm danh sách thay đổi tương ứng; không có HTTP status. |
| `POST /api/bookmarks/create` | Đã kiểm thử; tạo bookmark thành công. | Khóa học xuất hiện trong danh sách đã lưu; thao tác đã được hoàn nguyên bằng xóa bookmark. |
| `DELETE /api/bookmarks/delete` | Đã kiểm thử; xóa bookmark thành công. | Danh sách đã lưu trở lại rỗng. |
| `GET /api/quizzes/getquizuser/:uid` | Đã mở tab Tất cả bài kiểm tra. | UI báo chưa có quiz và yêu cầu hoàn thành bài học để mở khóa; không có HTTP status. |
| `GET /api/quiz-results/users/:uid/results` | Đã mở tab Bài đã làm. | UI báo chưa làm bài kiểm tra nào; không có HTTP status. |
| `GET /api/quizzes/getquizbycourse/:courseId` | Chưa kiểm thử. | Chưa có enrollment/bài học đủ điều kiện để mở quiz trong app. |
| `GET /api/questions/:quizId`, `POST /api/quiz-results/submit`, `GET /api/quiz-results/:resultId` | Chưa kiểm thử. | Chưa có quiz được mở hoặc lượt làm bài để kiểm tra câu hỏi, nộp bài và chi tiết kết quả. |
| `POST /api/quizzes/create`, `PUT /api/quizzes/update/:id`, `DELETE /api/quizzes/delete/:id` | Chưa kiểm thử. | Chức năng quản lý quiz cần mentor/admin và dữ liệu phù hợp. |
| `POST /api/questions/createbyuser`, `POST /api/questions/createbyai`, `PUT /api/questions/update/:id`, `DELETE /api/questions/delete/:id` | Chưa kiểm thử. | Chức năng quản lý câu hỏi cần mentor/admin; không thao tác dữ liệu quiz thật. |
| `GET /api/reviews/course/:courseId` | Đã kiểm thử qua tab Đánh giá. | App hiển thị nhiều đánh giá, người viết, ngày và nội dung. Không có HTTP status. |
| `POST /api/reviews/create`, `PUT /api/reviews/update/:id`, `DELETE /api/reviews/delete/:id` | Chưa kiểm thử trong lượt này. | Không tạo/sửa/xóa đánh giá trên khóa học có dữ liệu thật. |
| `POST /api/notifications` | Đã kiểm thử qua lịch sử thông báo; UI báo chưa có thông báo. | Service dùng POST để tải danh sách; chưa có HTTP status. |
| `POST /api/notifications/mark-read`, `DELETE /api/notifications/delete/:id` | Đã kiểm thử ở lượt trước qua UI; đánh dấu đọc/xóa hoạt động trên thông báo QA. | Không có HTTP status được lưu trong bằng chứng hiện có. |
| `GET /api/users/listmentor` | Đã kiểm thử qua Home và “Xem tất cả”. | App render sáu hồ sơ mentor. Không có HTTP status. |
| `GET /api/users/:uid` | Đã kiểm thử qua chi tiết mentor. | Thông tin tên/mô tả mentor render trên app. Không có HTTP status. |
| `PUT /api/users/update/:uid` | **HTTP 200**. | Log app lúc `2026-11-24 14:04:05` ghi bắt đầu `PUT /api/users/update/:id`, sau đó `phản hồi HTTP 200`; màn hình trở về hồ sơ. Biểu mẫu gửi lại thông tin đang có và phone/bio rỗng. |
| `GET /api/users` | Đã kiểm thử bằng tài khoản admin QA; danh sách người dùng hiển thị trong app. | Dashboard đếm 37 người dùng; UI danh sách render dữ liệu, chưa có HTTP status. |
| `PATCH /api/users/:uid/status`, `PUT /api/users/updaterole`, `DELETE /api/users/delete/:uid` | Chưa kiểm thử. | Chưa chạy thao tác thay đổi hoặc xóa dữ liệu người dùng. |
| `GET /api/users/checkactive/:uid` | Đã kiểm thử gián tiếp khi mở lại tab Home; session vẫn hoạt động. | `HomeScreen` gọi kiểm tra trạng thái tài khoản; sau khi vào Home app tiếp tục hiển thị hồ sơ QA. Không có HTTP status trong log. |
| `POST /api/mentor-requests` | Chưa kiểm thử. | Form Đăng ký Mentor yêu cầu ảnh minh chứng; chưa gửi request. |
| `GET /api/mentor-requests` | Đã kiểm thử qua app với admin QA; màn duyệt hiển thị yêu cầu Chờ duyệt và Đã duyệt. | Không đổi trạng thái yêu cầu; chưa có HTTP status. |
| `POST /api/app-stats` | Đã kiểm thử gián tiếp từ Dashboard admin; UI hiện 8 khóa học, 37 người dùng, 8 quiz, 20 lượt đánh giá. | Chưa ghi nhận HTTP status riêng. |
| `POST /api/quiz-results/quiz-results/:id/grade` | Chưa kiểm thử. | Cần mentor/admin và kết quả quiz có câu tự luận. |

## URL khai báo nhưng chưa thấy service hiện hành gọi

Các URL dưới đây có trong `ApiConfig` nhưng tìm kiếm chỗ dùng không thấy service gọi trong luồng hiện tại; không xếp chúng vào API đã kiểm thử:

- `/api/users/login`, `/api/users/create`
- `GET /api/lessons` (service hiện dùng route theo course và user)
- `/api/users/delete` (service gọi route xóa theo UID)
- `ApiConfig.getMentorDetail` (service lấy mentor qua `getUserByUid`)
- `GET /api/enrollments/progress` (service method có định nghĩa nhưng chưa có nơi gọi ngoài service)
- `DELETE /api/enrollments/delete/:id` (URL chỉ khai báo; chưa có service gọi)

`PUT /api/users/updaterole` có service gọi trong `AdminUserService`; chưa kiểm thử thao tác đổi role qua UI admin.

## Lỗi app đã tái hiện và sửa trước đó

- Đổi tài khoản làm repository thông báo giữ UID session cũ; đã sửa repository đọc UID session hiện tại trước mỗi request. Đã tái hiện và xác nhận danh sách/thao tác thông báo theo đúng tài khoản sau sửa.
- Validation hồ sơ trước đây từ chối phone/bio để trống; đã sửa và lưu thành công trên emulator, endpoint cập nhật trả HTTP 200.
- Đăng ký thành công tự đăng nhập nhưng dialog cũ yêu cầu bấm đăng nhập thêm lần nữa; đã sửa nút dialog chỉ đóng thông báo.

## Kiểm tra mã nguồn

- `flutter analyze --no-pub`: hoàn tất, báo 430 warning/info hiện có.
- `git diff --check`: sạch ở lần kiểm tra gần nhất.
- `flutter build apk --debug`: thất bại trước khi build/cài APK do Gradle `Unable to establish loopback connection`, kể cả khi chạy `gradlew assembleDebug --no-daemon`.

## Việc còn lại

Chưa thể kết luận toàn bộ API đã tốt: phần lớn chỉ có bằng chứng UI/data, chưa có HTTP status; các mutation admin/mentor, enrollment, quiz, refresh và reset password còn chưa kiểm thử đủ. Không gọi API trực tiếp; kiểm thử qua app theo yêu cầu.



## Lỗi tái hiện trong lần kiểm thử này

- Màn Quản lý danh mục tải được tên, mô tả và số khóa học nhưng icon lỗi host, ví dụ `lms.tranlong291003.workers.devcode`. Nguyên nhân là `_getIconUrl()` nối `baseUrl + icon` khi icon thiếu dấu `/`; đã sửa để dùng `ApiConfig.getImageUrl()` trong `lib/screens/dashboard/admin/category_management_screen.dart`.
- Tài khoản admin QA mới được tạo qua UI; chỉ cấp role dmin cho đúng hàng email QA trong Cloudflare D1. Sau đăng xuất và đăng nhập, app hiện Dashboard và mở được các màn quản trị.

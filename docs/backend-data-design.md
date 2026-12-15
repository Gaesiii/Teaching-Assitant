# Thiết kế backend và lưu trữ dữ liệu (bản đề xuất)

Cập nhật: 2026-12-15
Trạng thái: SQLite đã được chọn; phần backend đầu tiên đang được triển khai.

## Mục tiêu bản đầu

- Chạy trên một máy Windows, chỉ truy cập khi có Internet theo yêu cầu đã ghi nhận.
- Bắt đầu với dữ liệu lớp trống; người dùng tự tạo lớp và hồ sơ học viên.
- Lưu nội dung giáo trình dùng chung theo chương trình, cấp và buổi; màn hình lớp tự lấy nội dung tương ứng, không yêu cầu nhập lại.
- Giữ lịch sử ghi danh, quan sát, điểm và các phiên bản nhận xét; thao tác sửa không xóa lịch sử cũ.
- Nhận xét AI ở trạng thái nháp cho đến khi giảng viên chỉnh sửa nếu cần và bấm lưu một lần.
- Không đưa API key ra trình duyệt, log, Git hoặc tệp xuất.

## Các nhóm dữ liệu

1. **Tài khoản**: người dùng nội bộ, trạng thái, vai trò, thông tin xác thực đã băm. Hai tài khoản thử nghiệm `admin1` và `admin2` là tài khoản đăng nhập, không phải mật khẩu mẫu; mật khẩu được thiết lập an toàn khi khởi tạo.
2. **Chương trình và cấp**: Coding/Robotics/LEGO, chương trình (Scratch, GameMaker, Python, Web, PRE, ARM, SEMI), cấp B/A/I và cấu hình thứ tự buổi.
3. **Mẫu giáo trình**: khóa duy nhất theo chương trình + cấp + số buổi; tiêu đề, mục tiêu/nội dung, loại buổi, phiên bản và thời điểm cập nhật. Đây là nội dung chung mà màn hình “Giáo trình & rubric” nhập.
4. **Lớp**: mã lớp, chương trình/cấp, lịch, trạng thái hoạt động/lưu trữ và chủ sở hữu.
5. **Hồ sơ học viên**: định danh ổn định, tên, tên gọi, ghi chú chung và trạng thái. Không dùng tên làm khóa ghép.
6. **Ghi danh**: liên kết học viên-lớp có ngày bắt đầu/kết thúc, trạng thái và lý do chuyển; tạo ghi danh mới khi chuyển lớp, không ghi đè lần cũ.
7. **Buổi học**: lớp + số buổi + ngày, tham chiếu mẫu giáo trình theo chương trình/cấp/số buổi; quan sát học viên được ghi riêng theo học viên/buổi.
8. **Quan sát**: ghi nhận theo học viên/buổi, thời điểm, nguồn, trạng thái xác minh và người nhập; đính chính tạo lịch sử phiên bản.
9. **Rubric và đánh giá**: rubric có phiên bản, chương trình/cấp áp dụng, tiêu chí/trọng số; điểm gắn với phiên bản rubric và buổi/checkpoint/demo. Competency Score tính từ đúng 9 tiêu chí Checkpoint; Practice và Checkpoint Score tách biệt. Pass/Fail Demo chỉ do giảng viên chọn.
10. **Nhận xét**: bản nháp, nội dung đã chỉnh, trạng thái duyệt, căn cứ dữ liệu, model/API metadata không chứa bí mật, thời điểm và người duyệt. Các lần tạo/sửa giữ thành phiên bản.
11. **Nhật ký và tác vụ dữ liệu**: các sự kiện quan trọng, import/export/backup/restore và kết quả; không ghi nội dung nhạy cảm hay API key vào log.

## Quy tắc lưu trữ

- Xóa lớp mặc định là lưu trữ; xóa học viên có lịch sử bị chặn hoặc chuyển thành quy trình quản trị có backup và xác nhận rõ.
- Giáo trình chung không cần nhập lại cho mỗi lớp. Buổi đang lên lịch ưu tiên nội dung giáo trình hiện tại khớp chương trình/cấp/số buổi; nội dung snapshot của buổi giữ lịch sử sau khi buổi chuyển khỏi trạng thái lên lịch.
- Dữ liệu chưa xác minh có cờ/trạng thái riêng; không tự gắn điểm vào kỳ đánh giá khi thiếu lớp, buổi hoặc phiên bản rubric.
- Vắng không có điểm thì bỏ qua tạo nhận xét và lưu lý do. Thiếu dữ liệu khác thì cảnh báo hoặc yêu cầu bổ sung.
- Ghi chú nội bộ “học viên cần lưu ý” được phân quyền và không gửi nguyên văn sang AI/nhận xét phụ huynh.
- Tạo lớp lên khóa/chuyển roster là một thao tác nguyên tử: lớp nguồn và lịch sử cũ được giữ nguyên, lớp/ghi danh mới được tạo cùng lần xác nhận.

## Luồng backend

1. Giao diện gửi yêu cầu tới API cục bộ; backend kiểm tra phiên đăng nhập, quyền sở hữu và dữ liệu đầu vào.
2. Backend đọc/ghi qua lớp dịch vụ nghiệp vụ; không để giao diện truy cập trực tiếp database.
3. Các thao tác nhiều bản ghi (lên khóa, lưu đánh giá, lưu nhận xét chính thức, restore) chạy trong transaction để tránh trạng thái dở dang.
4. Trước khi tạo nhận xét, backend dựng danh sách căn cứ hiện tại và trả preview cho giảng viên. Chỉ sau xác nhận mới gửi dữ liệu tối thiểu tới Gemini. Giáo trình chỉ là ngữ cảnh chủ đề, không phải bằng chứng học viên đã thực hành/đạt kết quả.
5. API key chỉ được lấy từ nơi lưu bí mật của máy chủ cục bộ; phản hồi/log không chứa key. AI tạo bản nháp và ghi rõ dữ liệu nguồn.
6. Khi có Internet bị mất, ứng dụng hiển thị trạng thái offline và chặn thao tác theo yêu cầu; không âm thầm xếp hàng để đồng bộ sau.

## Nhóm API dự kiến

- `/api/auth`: đăng nhập, đăng xuất, phiên hiện tại, đổi mật khẩu.
- `/api/programs`, `/api/course-templates`: chương trình/cấp và CRUD nội dung giáo trình theo buổi.
- `/api/classes`, `/api/classes/{id}/enrollments`: lớp, lưu trữ, roster và chuyển/lên khóa.
- `/api/students`: hồ sơ, lịch sử ghi danh và timeline.
- `/api/classes/{id}/sessions`, `/api/sessions/{id}/observations`: buổi theo giáo trình, điểm danh và quan sát.
- `/api/rubrics`, `/api/assessments`: phiên bản rubric, điểm và kiểm tra hợp lệ.
- `/api/feedback/drafts`, `/api/feedback/{id}/save`: tạo nháp, lưu nhận xét chính thức và lịch sử.
- `/api/data/import-preview`, `/api/data/export`, `/api/backups`: xem trước import, xuất và backup/restore.
- `/api/settings/ai`: trạng thái cấu hình AI; không trả API key về trình duyệt.

## Bảo vệ và khôi phục

- Chỉ bind dịch vụ vào loopback; không mở cổng LAN/công khai trong bản local.
- Mật khẩu băm bằng thuật toán chuyên dụng, cookie phiên bảo vệ, giới hạn thử đăng nhập; không lưu mật khẩu rõ.
- Backup nhất quán được tạo qua API database, có manifest phiên bản, checksum và quy trình restore có xác nhận; backup không bao gồm API key.
- Import luôn có bước preview, cảnh báo trùng và xác minh; mặc định không nhập dữ liệu handoff cũ.
- Database, backup và file cấu hình bí mật nằm ngoài Git; log chỉ lưu mã định danh cần thiết.

## Stack và tiến độ triển khai

- Runtime: Node.js 24 LTS; HTTP API: Express 5; SQLite driver: better-sqlite3.
- Database ở `data/teacher-assistant.sqlite`, mặc định WAL, bật foreign keys và chờ khóa ngắn khi có kết nối đồng thời.
- Migration SQL lưu trong `database/migrations/`; dữ liệu lớp/học viên không được seed.
- Đã triển khai health/programs, API đọc/lưu giáo trình và danh sách/chi tiết lớp.
- Buổi đang lên lịch tự lấy giáo trình hiện tại; quan sát theo học viên được lưu kèm lịch sử và API preview cho xem dữ liệu sẽ gửi Gemini.
- API tạo nhận xét gọi Gemini Interactions API ở backend với `store: false`, lưu bản nháp/phiên bản và có một thao tác lưu chính thức.
- API key được lưu mã hóa DPAPI ngoài dự án, nhập qua lời nhắc ẩn PowerShell và truyền tạm qua environment khi backend chạy.
- Chưa có đăng nhập; backend hiện chỉ bind loopback và chỉ được dùng với dữ liệu giả cho tới khi hoàn tất xác thực/backup.

## Quyết định còn mở trước các module kế tiếp

1. Cách kiểm tra Internet: endpoint kiểm tra kết nối và thông báo/chặn thao tác khi không truy cập được.
2. Cách thiết lập hai tài khoản admin ban đầu và khôi phục quyền truy cập nếu quên mật khẩu.
3. Chính sách backup: thư mục đích, lịch nhắc, số bản giữ và có mã hóa bằng mật khẩu do người dùng tự đặt hay không.

Sau khi chốt các chính sách vận hành, triển khai từng module còn lại theo migration và API tương thích.

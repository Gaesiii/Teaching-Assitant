# Teacher Assistant

Ứng dụng hỗ trợ giảng viên quản lý lớp/học viên, lưu lịch sử học tập và soạn nhận xét có căn cứ. Dự án đang triển khai theo từng phần; lớp GB1 dùng học viên giả lập để thử luồng.

## Chạy bản hiện tại trên Windows

Yêu cầu Node.js 24 LTS hoặc mới hơn.

```powershell
npm install
npm start
```

Mở `http://127.0.0.1:4173`. Dừng máy chủ bằng `Ctrl+C` trong cửa sổ terminal.

Để bật Gemini, dùng `npm run start:secure`. Lần đầu, nhập key ở lời nhắc ẩn; Windows sẽ mã hóa và lưu key theo tài khoản hiện tại tại `%LOCALAPPDATA%\TeacherAssistant\gemini-api-key.dpapi`, bên ngoài thư mục dự án. Các lần chạy sau tự đọc key đã lưu.

Đổi key bằng:

```powershell
npm run key:set
```

Xóa key đã lưu bằng:

```powershell
npm run key:remove
```

Key chỉ được giải mã tạm trong tiến trình launcher/backend khi đang chạy và không nằm trong source, Git, database hay command history. DPAPI chỉ cho đúng tài khoản Windows trên máy này giải mã; nếu chuyển sang tài khoản/máy khác hoặc Windows không đọc được key, chạy `npm run key:set` để nhập lại. `npm start` vẫn khởi động mà không bật Gemini.

Backend chỉ bind vào `127.0.0.1`. Database SQLite được tự tạo tại `data/teacher-assistant.sqlite`; thư mục dữ liệu đã được Git ignore. Có thể đặt vị trí dữ liệu khác bằng biến môi trường `TA_DATA_DIR`.

## Mở ứng dụng từ Desktop

Các shortcut Desktop mở ứng dụng mà không cần Visual Studio:

- `Mo Teacher Assistant`: khởi động backend ẩn (nếu chưa chạy), đợi health check rồi mở trình duyệt.
- `Dung Teacher Assistant`: yêu cầu backend do shortcut mở đóng SQLite gọn gàng; không dừng tiến trình được mở thủ công từ terminal.
- `Doi Gemini API Key`: nhập key mới bằng lời nhắc ẩn, mã hóa và thay key đã lưu.
- `Xoa Gemini API Key`: xóa key đã lưu.

Shortcut mở/dừng lưu PID và token đóng cục bộ trong `%LOCALAPPDATA%\TeacherAssistant`. Có thể tạo lại shortcut bằng `npm run app:shortcuts`. Nếu máy chủ được chạy thủ công bằng `npm start`, vẫn dừng nó bằng `Ctrl+C` trong terminal đó.

## Phần đang hoạt động

- API health và danh sách chương trình.
- Nhập, đọc và cập nhật nội dung giáo trình theo chương trình, cấp B/A/I và buổi 1–14.
- Lưu phiên bản lịch sử mỗi lần thay đổi giáo trình.
- Đọc danh sách lớp, sĩ số và roster/chi tiết lớp từ database.
- Màn hình lớp tự lấy nội dung của buổi hiện tại từ Giáo trình & rubric theo chương trình, cấp và số buổi; quan sát đã xác minh vẫn được lưu riêng theo học viên và có lịch sử chỉnh sửa.
- Tạo nhận xét cho một lớp trong một yêu cầu Gemini (tối đa 20 học viên); mỗi em có bản nháp riêng dựa trên quan sát, điểm đã lưu, đặc điểm, giáo trình và nhận xét đã lưu trước. Batch bỏ qua nhận xét đã có; nếu chưa chọn đặc điểm cho buổi này, hiện dùng tự động đặc điểm hồ sơ, rồi đặc điểm từ snapshot nhận xét đã lưu gần nhất. Đặc điểm hồ sơ có phiên bản lịch sử. Ngữ cảnh giáo trình được tách chủ đề/bài tập kể cả khi dữ liệu bị dính dòng; prompt bắt buộc liên hệ nhận xét với chủ đề buổi hiện tại. Học viên không có căn cứ được liệt kê để bổ sung. Giảng viên rà soát/sửa rồi lưu riêng từng nhận xét.
- Điểm rubric Checkpoint Coding buổi 5/9 và Robotics buổi 4/8 được nhập riêng theo từng học viên; mỗi lần lưu tạo phiên bản lịch sử. Practice Score và Checkpoint Score lưu cùng lần đánh giá.
- Các nhận xét đã lưu của cùng học viên trong lớp được đưa vào ngữ cảnh buổi sau để đối chiếu; bản nháp chưa lưu không được dùng làm lịch sử.
- Yêu cầu Gemini dùng `store: false`; API key không được gửi tới trình duyệt.
- Database schema đã có cấu trúc nền cho tài khoản, lớp, học viên, ghi danh, buổi học, quan sát, rubric, đánh giá, nhận xét, audit và backup.

## Giới hạn hiện tại

- Danh sách lớp và chi tiết GB1, nội dung giáo trình, quan sát, bản nháp nhận xét, điểm Checkpoint và phiên bản đặc điểm hồ sơ được lưu/đọc qua SQLite. Lựa chọn đặc điểm cho buổi hiện tại vẫn tách khỏi hồ sơ dài hạn. Nhận xét batch là một lần gọi Gemini cho một lớp (tối đa 20 học viên), không phải một lần cho toàn bộ lớp học; từng bản nháp cần rà soát và lưu riêng. Demo, tạo/sửa lớp, học viên, backup/import/export vẫn chưa được nối đầy đủ.
- Gemini chỉ gọi được khi backend khởi động với API key hợp lệ và máy có Internet. Nếu model chính trả lỗi model 404, quota 429 hoặc lỗi dịch vụ 5xx, backend thử model dự phòng `gemini-3.5-flash-lite`; quota và khả dụng vẫn phụ thuộc giới hạn project/model của Google. Chưa xác thực trực tiếp với tài khoản Gemini của người dùng trong phiên này.
- Chưa có đăng nhập hoặc kiểm tra Internet bắt buộc. API cục bộ hiện chỉ bind loopback và chỉ nên dùng dữ liệu giả đến khi hoàn tất xác thực, backup/restore và kiểm chứng.
- Chưa nhập dữ liệu học viên thật; không dùng prototype cho dữ liệu thật cho đến khi hoàn thiện xác thực, phân quyền và backup.
- Prototype mở trực tiếp bằng `file://` sẽ không kết nối backend; hãy chạy máy chủ theo hướng dẫn phía trên.

## Tài liệu dự án

- `AGENTS.md`: quy tắc làm việc và nghiệp vụ.
- `HANDOFF.md`: tiến độ, quyết định và việc tiếp theo.
- `docs/backend-data-design.md`: mô hình dữ liệu và thiết kế backend.
- `Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx`: đặc tả gốc v1.0.

Không commit API key, mật khẩu, database, backup hoặc dữ liệu cá nhân học viên. Gemini key được nhập ẩn và chỉ lưu dưới dạng mã hóa DPAPI bên ngoài dự án.


### Class sessions and comments

Opening a class creates any missing session records up to 14, based on the curriculum. Choose a session in the dropdown to view saved comments per student. Class batch generation skips students who already have a comment for that session and preserves saved comments. It uses the lesson curriculum and the latest saved student traits. Automatic batch comments are enabled for regular lessons only; Checkpoint and Demo are out of scope. Sessions without a scheduled date keep a blank date.

### Giáo trình nhập từ extension

Đã nhập 293 template lấy được từ API giáo trình của MindX Auto Grader: Scratch, GameMaker, Python, Web và Robotics PRE/ARM/SEMI. Đây mới là lần sao chép kỹ thuật; người dùng **chưa audit** xem nội dung từng buổi có chính xác và đầy đủ hay không. Kiểm tra cấu trúc cho thấy API không trả bản ghi Robotics SEMI Intensive buổi 14. Nội dung được chuyển từ HTML sang văn bản và lịch sử template cũ được giữ trong `course_template_versions`. Bản sao lưu trước khi nhập nằm trong `data/backups/`.

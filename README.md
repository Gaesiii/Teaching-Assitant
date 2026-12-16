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
- Thêm hồ sơ học viên mới vào lớp đang hoạt động; hồ sơ và ghi danh được lưu cùng transaction trong SQLite.
- Màn hình lớp tự lấy nội dung của buổi hiện tại từ Giáo trình & rubric theo chương trình, cấp và số buổi; quan sát đã xác minh vẫn được lưu riêng theo học viên và có lịch sử chỉnh sửa.
- Có thể nạp nhanh đặc điểm hồ sơ đã lưu cho tất cả học viên trong lớp vào lựa chọn của buổi hiện tại; thao tác chỉ áp dụng cho học viên có hồ sơ, không sửa hồ sơ hoặc lịch sử, và cần rà soát/bỏ tick các mục không đúng với buổi này.
- Tạo nhận xét cho một lớp trong một yêu cầu Gemini (tối đa 20 học viên); mỗi em có bản nháp riêng dựa trên quan sát, điểm đã lưu, đặc điểm đã được giảng viên rà soát, giáo trình và tối đa 6 nhận xét đã duyệt gần nhất. Batch bỏ qua nhận xét đã duyệt; bản nháp cũ được tạo lại thành phiên bản mới để có thể sinh lại trước khi lưu. Truy vấn theo đúng học viên và lớp nên tự bỏ qua buổi trước chưa có nhận xét. Danh sách checkbox hiện có 25 biểu hiện cốt lõi; lựa chọn cũ vẫn nằm trong lịch sử nhưng không tự áp dụng. Học viên thiếu căn cứ được liệt kê để bổ sung. Gemini được yêu cầu viết tiếng Việt có dấu, có một lượt sửa tự động nếu thiếu dấu và backend chặn lưu nếu vẫn sai. Mỗi nhận xét cá nhân có nút sao chép riêng; có thể lưu từng bản hoặc dùng nút lưu toàn bộ các bản nháp sau khi rà soát.
  - Cùng lượt tạo batch có thêm bản nháp thông báo chung cho phụ huynh theo cấu trúc “Kính chào Quý Phụ Huynh” → buổi học và mã lớp → nội dung khái quát → “Cảm ơn Quý Phụ Huynh đã lắng nghe.” Ứng dụng tự đóng khung lời chào, buổi/lớp và lời cảm ơn; Gemini chỉ tạo phần nội dung. Nút “Tạo lại thông báo” tạo riêng version mới, dùng điểm mạnh từ nhận xét đã duyệt của đúng buổi sau khi bỏ tên và các nét chung đã tổng hợp; không chạy lại/ghi đè nhận xét cá nhân. Chỉ dùng xu hướng có nhiều căn cứ; không nêu tên, điểm, nhận xét riêng hay phê bình học viên. Giáo viên rà soát và lưu trước khi sao chép; ứng dụng không tự gửi Zalo. Nếu thiếu giáo trình, nội dung giữa nói rõ sẽ được cập nhật sau.
  - Đã nhập dữ liệu từ các file lớp cục bộ vào SQLite; mã lớp, danh sách học viên và nội dung nhận xét được giữ riêng, không ghi trong repo public. Ngày/lịch/điểm danh không có trong file được để trống. Nhận xét chung phụ huynh được lưu theo buổi kèm lịch sử phiên bản, sau khi rà soát/lưu mới sao chép thủ công sang Zalo.
- Điểm rubric Checkpoint Coding buổi 5/9 và Robotics buổi 4/8 được nhập riêng theo từng học viên; mỗi lần lưu tạo phiên bản lịch sử. Practice Score và Checkpoint Score lưu cùng lần đánh giá.
- Prototype có thao tác lưu trữ lớp và lên cấp tạo lớp kế tiếp, giữ lịch sử ghi danh. Chưa kiểm tra runtime các luồng này.
- Yêu cầu Gemini dùng `store: false`; API key không được gửi tới trình duyệt.
- Database schema đã có cấu trúc nền cho tài khoản, lớp, học viên, ghi danh, buổi học, quan sát, rubric, đánh giá, nhận xét, audit và backup.

## Giới hạn hiện tại

- Danh sách lớp, chi tiết lớp, thêm học viên vào lớp, nội dung giáo trình, quan sát, bản nháp nhận xét, điểm Checkpoint và phiên bản đặc điểm hồ sơ được lưu/đọc qua SQLite. Lựa chọn đặc điểm cho buổi hiện tại vẫn tách khỏi hồ sơ dài hạn. Nhận xét batch là một lần gọi Gemini cho một lớp (tối đa 20 học viên); có thể lưu từng draft hoặc dùng nút lưu toàn bộ sau khi rà soát. Chỉnh sửa hồ sơ học viên, tạo/sửa lớp độc lập, Demo, backup/import/export vẫn chưa được nối đầy đủ.
- Gemini chỉ gọi được khi backend khởi động với API key hợp lệ và máy có Internet. Nếu model chính trả lỗi model 404, quota 429 hoặc lỗi dịch vụ 5xx, backend thử model dự phòng `gemini-3.5-flash-lite`; quota và khả dụng vẫn phụ thuộc giới hạn project/model của Google. Chưa xác thực trực tiếp với tài khoản Gemini của người dùng trong phiên này.
- Chưa có đăng nhập/phân quyền hoặc kiểm tra Internet bắt buộc. Backend chỉ bind loopback. Theo yêu cầu người dùng, SQLite local hiện có dữ liệu học viên thật để thử nghiệm; ứng dụng chưa production-ready, không mở LAN/deploy và không đưa dữ liệu/backup lên Git.
- Prototype mở trực tiếp bằng `file://` sẽ không kết nối backend; hãy chạy máy chủ theo hướng dẫn phía trên.

## Khôi phục dự án

- `RECOVERY.md`: cách khôi phục archive cục bộ và trạng thái dự án khi chuyển sang phiên Codex khác. Archive chứa dữ liệu học viên; không đưa lên Git.

## Tài liệu dự án

- `AGENTS.md`: quy tắc làm việc và nghiệp vụ.
- `HANDOFF.md`: tiến độ, quyết định và việc tiếp theo.
- `docs/backend-data-design.md`: mô hình dữ liệu và thiết kế backend.
- `Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx`: đặc tả gốc v1.0.

Không commit API key, mật khẩu, database, backup hoặc dữ liệu cá nhân học viên. Gemini key được nhập ẩn và chỉ lưu dưới dạng mã hóa DPAPI bên ngoài dự án.


### Class sessions and comments

Opening a class creates any missing session records up to 14, based on the curriculum. Choose a session in the dropdown to view saved comments per student. Class batch generation skips approved comments and preserves them; existing drafts can be regenerated as a new version. The separate class-message regenerate button reads only approved feedback from the same class session, removes student names, and sends only the strengths section plus aggregate trait counts to Gemini; it does not change individual feedback. Teachers may request comments for regular lessons, Checkpoint, or Demo when there is an appropriate evidence source. Individual comments have a copy button and can be saved one at a time or with the save-all button after review; generated Vietnamese text is checked for diacritics before saving. Sessions without a scheduled date keep a blank date.

### Giáo trình nhập từ extension

Đã nhập 293 template lấy được từ API giáo trình của MindX Auto Grader: Scratch, GameMaker, Python, Web và Robotics PRE/ARM/SEMI. Đây mới là lần sao chép kỹ thuật; người dùng **chưa audit** xem nội dung từng buổi có chính xác và đầy đủ hay không. Kiểm tra cấu trúc cho thấy API không trả bản ghi Robotics SEMI Intensive buổi 14. Nội dung được chuyển từ HTML sang văn bản và lịch sử template cũ được giữ trong `course_template_versions`. Bản sao lưu trước khi nhập nằm trong `data/backups/`.

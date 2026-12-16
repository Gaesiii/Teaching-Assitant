# Teacher Assistant — bản bàn giao dự án

Cập nhật: 2026-12-16 (Asia/Saigon)

## Điểm bắt đầu cho Codex tiếp theo

Đọc lần lượt `AGENTS.md`, `HANDOFF.md`, `NEXT_SESSION_PROMPT.md`, `README.md`, rồi mới xem mã liên quan. `RECOVERY.md` hướng dẫn khôi phục gói đầy đủ được giữ cục bộ.

Thông tin trong mục **Trạng thái hiện tại** là nguồn sự thật. Các quyết định nghiệp vụ được ghi ở dưới; lịch sử cũ không được dùng để ghi đè trạng thái mới.

## Trạng thái hiện tại

### Sản phẩm và môi trường

- Teacher Assistant là ứng dụng local-first đang hoàn thiện, chưa phải sản phẩm production hay ứng dụng nhiều tài khoản. Chạy Node.js 24, Express 5, better-sqlite3, giao diện HTML/CSS/JavaScript thuần. Backend mặc định chỉ bind `127.0.0.1:4173`.
- SQLite nằm ở `data/teacher-assistant.sqlite`; dữ liệu thật của học viên đã được người dùng yêu cầu nhập để thử nghiệm cục bộ. Database và `Class/` không có trên remote Git. Không deploy, mở LAN hay đưa dữ liệu này vào Git, log, prompt bàn giao, ảnh chụp hoặc dịch vụ khác ngoài luồng Gemini đã được người dùng xác nhận.
- Gemini key được lưu ngoài repo bằng DPAPI tại `%LOCALAPPDATA%\TeacherAssistant\gemini-api-key.dpapi`. Không đưa key/file DPAPI vào backup chia sẻ hoặc Git. Nếu khôi phục sang Windows/account khác, nhập key lại qua `npm run key:set`.
- Database hiện ở schema migration v5. Snapshot phục hồi gần nhất được giữ trong `data/backups/` local; gói đầy đủ local được nêu trong `RECOVERY.md`.

### Đã làm được

- Giáo trình: 293 template đã được nhập từ bốn collection API extension. Có dữ liệu cho 20/21 tổ hợp môn/cấp; nguồn không có Robotics SEMI Intensive buổi 14. HTML đã chuyển sang text. Các dòng Student Book/bài tập về nhà đã được loại khỏi template và snapshot; người dùng nói nội dung nhìn chung có vẻ đúng nhưng chưa audit đầy đủ với giáo trình chính thức.
- Lớp/học viên: danh sách và chi tiết lớp đọc từ SQLite; thêm học viên tạo ID riêng và ghi danh trong transaction. Có API lưu trữ lớp và lên cấp, giữ lịch sử ghi danh. Các luồng này chưa được xác nhận trực quan/runtime.
- Buổi/quan sát/điểm: lớp có 14 buổi; ngày không có trong nguồn để trống. Quan sát đã xác minh lưu theo học viên/buổi. Checkpoint có schema rubric/assessment và lưu phiên bản; Demo và việc xác nhận điểm cần được rà soát thêm.
- Nhận xét cá nhân: Gemini batch tối đa 20 học viên; loại học viên thiếu căn cứ và trả lý do; bỏ qua nhận xét đã duyệt, còn bản nháp cũ có thể tạo lại thành version mới. Lấy tối đa 6 nhận xét đã duyệt gần nhất của đúng học viên/lớp, tự bỏ qua buổi không có nhận xét. Đặc điểm hiện tại được gửi với cờ giảng viên đã rà soát, để phân biệt đang tiếp diễn, cải thiện, duy trì hoặc suy giảm mà không coi nhận xét cũ là bằng chứng hiện tại. Bản AI là nháp, giảng viên phải rà soát/lưu.
- Nhận xét chung phụ huynh: theo khung cố định “Kính chào Quý Phụ Huynh” → “Trong buổi học thứ N của lớp CODE, ...” → “Cảm ơn Quý Phụ Huynh đã lắng nghe.” Backend tự ghép lời chào/số buổi/mã lớp/lời cảm ơn. Nút “Tạo lại thông báo” gọi Gemini riêng, không tạo lại/ghi đè nhận xét cá nhân; đầu vào gồm giáo trình, số lượng điểm mạnh đã tổng hợp và phần điểm mạnh từ nhận xét đã duyệt của đúng lớp/buổi sau khi loại tên. Chỉ dùng nét lặp lại trong ít nhất hai nhận xét; không dùng draft chưa duyệt, điểm hay phê bình cá nhân. Kết quả là draft có version history, cần giảng viên rà soát/lưu rồi sao chép thủ công sang Zalo. Batch ban đầu vẫn tạo class_message cùng request với draft cá nhân; nút riêng là request tách biệt.
- Danh sách tick đã được rút gọn còn 25 biểu hiện cốt lõi theo yêu cầu người dùng: 12 điểm mạnh và 13 mục cần cải thiện. Mục “Trầm tính, e dè” được đổi thành “Ít chủ động chia sẻ” để tập trung vào hành vi quan sát được. Dữ liệu đặc điểm cũ trong lịch sử không bị xóa; các mục không còn trong danh sách bị lọc khỏi lựa chọn hiện tại.
- Batch và nhận xét cá nhân có hướng dẫn Gemini viết tiếng Việt có dấu; nếu kết quả thiếu dấu, backend thử yêu cầu Gemini sửa một lần rồi từ chối lưu nếu vẫn không đạt. Thêm nút sao chép riêng trên từng nhận xét cá nhân, cả ở batch và màn hình nhận xét một học viên. Chưa thử Gemini hoặc UI sau thay đổi này.
- Theo phản hồi về giọng nhận xét còn máy móc, prompt Gemini cá nhân và batch được bổ sung hướng dẫn viết tự nhiên, tránh câu khuôn/lặp tên/chép nguyên nhãn đặc điểm; nới yêu cầu gắn chủ đề để không ép chủ đề vào mọi mục nhưng vẫn yêu cầu lời khuyên có căn cứ. Prompt nhận xét chung dùng phần thân riêng và backend cố định lời chào/kết. Chưa gọi Gemini để đánh giá kết quả.
- Đặc điểm hồ sơ trên UI có màu xanh cho điểm mạnh, đỏ cho mục cần cải thiện và nút × để gỡ nhanh. Thao tác dùng API lưu hồ sơ tạo version mới; lịch sử cũ được giữ, tick cùng đặc điểm trong lựa chọn buổi đang mở cũng được bỏ. Chưa xác nhận trên trình duyệt.
- Batch giờ chỉ bỏ qua nhận xét đã duyệt; nhận xét nháp chưa lưu có thể được tạo lại và lưu thành version mới. Đã thêm nút “Lưu toàn bộ nhận xét” cho các nháp cá nhân đang hiển thị; lưu tuần tự từng nhận xét qua API duyệt/lưu hiện có, giữ các bản lỗi để thử lại. Nhận xét chung của lớp vẫn được lưu riêng. Chưa kiểm tra runtime.
- Có nút “Nạp đặc điểm hồ sơ cho cả lớp” trên màn hình buổi học. Nút nạp thay lựa chọn buổi hiện tại cho các học viên có hồ sơ, không sửa hồ sơ/lịch sử; yêu cầu giảng viên rà soát lại tính đúng theo buổi trước khi tạo batch. Prompt được siết thêm để tránh cụm nối/khen chê khuôn mẫu. Chưa kiểm tra runtime hoặc gọi Gemini.
- Nút “Tạo lại thông báo” vừa thêm cho class feedback. API riêng truy vấn feedback đã duyệt trong đúng session, trích trường Điểm mạnh, loại họ tên/tên gọi, rồi gửi bản đã khử tên cùng lesson và aggregate trait tích cực tới Gemini. Chỉ số đếm feedback được trả về để UI báo nguồn. Draft cá nhân bị loại; nếu không có feedback được duyệt thì thông báo dựa trên lesson/aggregate traits. Chưa restart server, chạy UI hoặc gọi Gemini sau khi thêm endpoint.
- Lớp demo GB1 vẫn dùng dữ liệu giả. Database local có thêm 7 lớp mới từ file người dùng và PTA24 đã có từ trước. Tổng database snapshot mới nhất: 10 lớp, 59 hồ sơ học viên, 77 feedback records. Bảy lớp mới có 47 hồ sơ và 47 nhận xét lịch sử; PTA24 có 5 nhận xét được cập nhật bằng version mới, không xóa version cũ. Có 14 buổi cho mỗi lớp được nhập. Ngày/lịch/điểm danh/điểm rubric không có trong nguồn nên không tạo. Một dòng ghi chú học viên chưa ghi danh đã không được biến thành hồ sơ. Chi tiết nhận diện lớp và học viên chỉ nằm trong SQLite/file local, không ghi ở đây vì repo public.

### Đang chờ kiểm chứng / lỗi chưa kết luận

- Chưa chạy giao diện thực tế sau các thay đổi gần nhất; cần xác nhận nút “Tạo lại thông báo” trên bản nháp và bản đã duyệt, số lượng nhận xét nguồn, việc version mới không làm đổi draft cá nhân, và thông báo có đúng khung/giọng tự nhiên.
- Chưa gọi Gemini end-to-end sau khi thêm `class_message` và quy tắc dấu tiếng Việt. Chưa đo thời gian phản hồi hoặc xác nhận nội dung nhận xét chung/riêng trong thực tế. Người dùng từng gặp `APIConnectionTimeoutError`; quota, kết nối và model vẫn có thể gây timeout. Không kết luận đây là hết quota nếu chưa có status/code Google cụ thể.
- Batch khởi tạo class message vẫn dùng cùng request với dữ liệu cá nhân đã khử định danh cho nhận xét riêng. Nút tạo lại dùng request riêng, chỉ gửi phần điểm mạnh đã duyệt sau khi bỏ tên và thông tin đếm trait; chưa đánh giá nội dung thực tế hoặc chi phí/độ trễ.
- Lỗi khởi động do syntax trong `gemini.js` đã từng xuất hiện và đã được sửa ở phiên trước. Cú pháp hiện tại đã được kiểm tra tĩnh, nhưng chưa chạy server để xác nhận runtime.
- Học viên/nhận xét thật đang nằm trong SQLite local trong khi ứng dụng chưa có đăng nhập/phân quyền. Chỉ sử dụng trên máy cục bộ, không chia sẻ cổng mạng. Backup có tồn tại nhưng luồng backup/restore trong UI chưa hoàn thiện.
- `Class/` có file riêng của người dùng và bị `.gitignore` loại trừ; không cố thêm bằng `git add -f`.

### Việc nên làm tiếp

1. Khởi động lại backend sau cập nhật và tải trang bằng `Ctrl+F5`.
2. Trên đúng lớp/buổi, dùng “Tạo lại thông báo”; xác nhận nguồn chỉ đếm feedback đã duyệt, model không nhận tên, draft/version cá nhân không đổi và cấu trúc lời chào/số buổi/lớp/nội dung/lời cảm ơn đúng.
3. Nếu không có feedback đã duyệt, xác nhận thông báo chỉ dùng giáo trình/aggregate traits; rà soát, lưu, tải lại và thử sao chép. Chưa bật gửi Zalo tự động.
4. Sau kết quả người dùng, điều tra timeout/latency bằng status/code và cấu hình model hiện tại. Không đổi model/kiến trúc hoặc tăng chi phí khi chưa có dữ liệu đủ rõ.
5. Tiếp tục audit tính đúng/đủ của giáo trình; rồi hoàn thiện và kiểm tra các luồng còn thiếu: đăng nhập/phân quyền, CRUD lớp/học viên, rubric/Demo, backup/restore, kiểm tra kết nối và trạng thái vắng/thiếu dữ liệu.

## Quy tắc nghiệp vụ đã chốt

- Không tự ghép học viên chỉ vì trùng tên. Khi lên lớp, giữ hồ sơ và lịch sử ghi danh cũ; chỉ tạo ghi danh mới theo lựa chọn giảng viên.
- Nhận xét tiếng Việt chuẩn mực, có căn cứ từ đúng nội dung buổi, điểm và quan sát đã xác minh. Không bịa nội dung/điểm/kết quả; không khẳng định hành vi cũ vẫn tiếp diễn nếu buổi hiện tại không xác nhận.
- Ghi chú nội bộ không đưa nguyên văn vào nhận xét phụ huynh. Nhận xét AI phải là nháp để giảng viên kiểm tra.
- Một số lớp không nhận xét ở Checkpoint; lớp khác có thể nhận xét. Nếu dùng nhận xét nhanh, tìm nhận xét gần nhất có dữ liệu trong đúng lớp/học viên, không mặc định chỉ nhìn buổi liền trước.
- Nhận xét chung dùng lời chào/kết đã chốt và có số buổi, mã lớp; nội dung thân tóm tắt tự nhiên, có thể dùng nét chung từ nhiều căn cứ học viên đã ẩn danh, không nêu tên/điểm/nhận xét riêng hoặc phê bình cá nhân, không khẳng định cả lớp đạt điều gì nếu không có căn cứ chung.
- Không thêm `Generate All Classes`; người dùng hiện chỉ dùng một mình nên chưa làm bàn giao nhiều giảng viên.

## Git và tệp cần giữ riêng

- `origin` là GitHub public `Teaching-Assitant`. Chỉ đẩy mã nguồn/tài liệu đã rà soát. Không commit/push `data/`, SQLite, backup ZIP, `Class/`, dữ liệu cá nhân, DPAPI/API key hoặc file chứa học viên.
- `Class/`, `data/`, `node_modules/` và extension tham khảo bị ignore. Khi clone repo ở Codex khác, các dữ liệu local này không tự xuất hiện; cần chuyển bản sao lưu riêng qua phương thức riêng tư nếu tài khoản/máy mới cần tiếp tục trên cùng dataset.
- Mã nguồn và handoff được rà soát, commit/push riêng; kiểm tra `git log -1` để xem commit mới nhất. SQLite, dữ liệu lớp và archive vẫn chỉ có ở máy gốc; Git không mang theo dataset.
- `RECOVERY.md` mô tả gói phục hồi cục bộ. Gói ZIP có dữ liệu học viên; không push lên remote.

## Kiểm chứng gần nhất

- Database snapshot: `PRAGMA integrity_check` trả `ok`; `foreign_key_check` không có hàng lỗi; schema version 5.
- Đã kiểm tra cú pháp Node của backend và compile tĩnh 4 script inline trong HTML ở phiên triển khai class message. Chưa chạy app, test tự động hoặc gọi Gemini sau những thay đổi mới nhất.
- `git diff --check` đã chạy sau các thay đổi tài liệu; đây không thay thế kiểm tra runtime.

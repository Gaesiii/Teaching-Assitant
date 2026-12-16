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
- Nhận xét cá nhân: Gemini batch tối đa 20 học viên; loại học viên thiếu căn cứ và trả lý do; bỏ qua nhận xét đã tồn tại ở buổi hiện tại. Lấy tối đa 6 nhận xét đã duyệt gần nhất của đúng học viên/lớp, tự bỏ qua buổi không có nhận xét. Đặc điểm hiện tại được gửi với cờ giảng viên đã rà soát, để phân biệt đang tiếp diễn, cải thiện, duy trì hoặc suy giảm mà không coi nhận xét cũ là bằng chứng hiện tại. Bản AI là nháp, giảng viên phải rà soát/lưu.
- Nhận xét chung phụ huynh: Gemini trả thêm `class_message`, giọng trung tính, chỉ dẫn dùng nội dung giáo trình, không nhắc cá nhân hoặc đánh giá lớp. Lưu theo buổi và có version history; có thể sửa/lưu rồi sao chép thủ công sang Zalo, không tự gửi. Lưu ý kỹ thuật: phần này dùng chung một yêu cầu Gemini với ngữ cảnh nhận xét cá nhân; prompt tách riêng `class_context`, nhưng dữ liệu không được cách ly thành request riêng. Cần giảng viên rà soát bản nháp.
- Danh sách tick đã được rút gọn còn 25 biểu hiện cốt lõi theo yêu cầu người dùng: 12 điểm mạnh và 13 mục cần cải thiện. Mục “Trầm tính, e dè” được đổi thành “Ít chủ động chia sẻ” để tập trung vào hành vi quan sát được. Dữ liệu đặc điểm cũ trong lịch sử không bị xóa; các mục không còn trong danh sách bị lọc khỏi lựa chọn hiện tại.
- Batch và nhận xét cá nhân có hướng dẫn Gemini viết tiếng Việt có dấu; nếu kết quả thiếu dấu, backend thử yêu cầu Gemini sửa một lần rồi từ chối lưu nếu vẫn không đạt. Thêm nút sao chép riêng trên từng nhận xét cá nhân, cả ở batch và màn hình nhận xét một học viên. Chưa thử Gemini hoặc UI sau thay đổi này.
- Lớp demo GB1 vẫn dùng dữ liệu giả. Database local có thêm 7 lớp mới từ file người dùng và PTA24 đã có từ trước. Tổng database snapshot mới nhất: 10 lớp, 59 hồ sơ học viên, 77 feedback records. Bảy lớp mới có 47 hồ sơ và 47 nhận xét lịch sử; PTA24 có 5 nhận xét được cập nhật bằng version mới, không xóa version cũ. Có 14 buổi cho mỗi lớp được nhập. Ngày/lịch/điểm danh/điểm rubric không có trong nguồn nên không tạo. Một dòng ghi chú học viên chưa ghi danh đã không được biến thành hồ sơ. Chi tiết nhận diện lớp và học viên chỉ nằm trong SQLite/file local, không ghi ở đây vì repo public.

### Đang chờ kiểm chứng / lỗi chưa kết luận

- Chưa chạy giao diện thực tế sau các thay đổi gần nhất; người dùng cần xác nhận lớp mới, nút thêm học viên, menu tùy chọn lớp/lên cấp, 25 checkbox, nút sao chép cá nhân và thẻ nhận xét chung trên trình duyệt.
- Chưa gọi Gemini end-to-end sau khi thêm `class_message` và quy tắc dấu tiếng Việt. Chưa đo thời gian phản hồi hoặc xác nhận nội dung nhận xét chung/riêng trong thực tế. Người dùng từng gặp `APIConnectionTimeoutError`; quota, kết nối và model vẫn có thể gây timeout. Không kết luận đây là hết quota nếu chưa có status/code Google cụ thể.
- Phần class message được tạo cùng request với dữ liệu cá nhân đã khử định danh cho nhận xét riêng. Prompt chỉ dẫn không dùng dữ liệu ấy, nhưng nếu yêu cầu cách ly dữ liệu thật sự thì cần thiết kế request Gemini riêng và xin chốt chi phí/độ trễ trước khi triển khai.
- Lỗi khởi động do syntax trong `gemini.js` đã từng xuất hiện và đã được sửa ở phiên trước. Cú pháp hiện tại đã được kiểm tra tĩnh, nhưng chưa chạy server để xác nhận runtime.
- Học viên/nhận xét thật đang nằm trong SQLite local trong khi ứng dụng chưa có đăng nhập/phân quyền. Chỉ sử dụng trên máy cục bộ, không chia sẻ cổng mạng. Backup có tồn tại nhưng luồng backup/restore trong UI chưa hoàn thiện.
- `Class/` có file riêng của người dùng và bị `.gitignore` loại trừ; không cố thêm bằng `git add -f`.

### Việc nên làm tiếp

1. Khởi động lại backend sau cập nhật, tải trang bằng `Ctrl+F5`; xác nhận danh sách lớp/roster/buổi, còn đúng 25 mục tick, và thử sao chép từng nhận xét cá nhân.
2. Thử nhận xét lớp ở một lớp/buổi có nhận xét lịch sử; ghi lại Gemini trả nội dung mới, dùng đúng căn cứ, và thời gian phản hồi. Nếu lỗi, lưu status/code/tên lỗi, không chia sẻ API key.
3. Tạo nhận xét chung; xác nhận cả nhận xét chung và từng nhận xét cá nhân có dấu tiếng Việt. Rà soát nội dung, sửa/lưu, tải lại để xác nhận lưu/version, thử nút sao chép. Chưa bật gửi Zalo tự động.
4. Sau kết quả người dùng, điều tra timeout/latency bằng status/code và cấu hình model hiện tại. Không đổi model/kiến trúc hoặc tăng chi phí khi chưa có dữ liệu đủ rõ.
5. Tiếp tục audit tính đúng/đủ của giáo trình; rồi hoàn thiện và kiểm tra các luồng còn thiếu: đăng nhập/phân quyền, CRUD lớp/học viên, rubric/Demo, backup/restore, kiểm tra kết nối và trạng thái vắng/thiếu dữ liệu.

## Quy tắc nghiệp vụ đã chốt

- Không tự ghép học viên chỉ vì trùng tên. Khi lên lớp, giữ hồ sơ và lịch sử ghi danh cũ; chỉ tạo ghi danh mới theo lựa chọn giảng viên.
- Nhận xét tiếng Việt chuẩn mực, có căn cứ từ đúng nội dung buổi, điểm và quan sát đã xác minh. Không bịa nội dung/điểm/kết quả; không khẳng định hành vi cũ vẫn tiếp diễn nếu buổi hiện tại không xác nhận.
- Ghi chú nội bộ không đưa nguyên văn vào nhận xét phụ huynh. Nhận xét AI phải là nháp để giảng viên kiểm tra.
- Một số lớp không nhận xét ở Checkpoint; lớp khác có thể nhận xét. Nếu dùng nhận xét nhanh, tìm nhận xét gần nhất có dữ liệu trong đúng lớp/học viên, không mặc định chỉ nhìn buổi liền trước.
- Nhận xét chung chỉ tóm tắt nội dung học tập bằng ngôn ngữ giáo dục trung tính; tránh câu khẳng định cả lớp đều đạt/thể hiện điều gì nếu không có quan sát chung đã xác minh.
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

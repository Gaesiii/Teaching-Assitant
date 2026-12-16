# Hướng dẫn tiếp nhận Teacher Assistant cho Codex

Bạn đang tiếp nhận dự án Teacher Assistant. Trước khi sửa, đọc `AGENTS.md`, `HANDOFF.md`, `README.md` và `RECOVERY.md`. Dùng mục “Trạng thái hiện tại” trong HANDOFF làm nguồn sự thật; lịch sử cũ có thể không còn đúng.

## Nắm nhanh

- Ứng dụng local-first Node.js 24/Express 5/SQLite, chưa production, chưa có đăng nhập/phân quyền.
- UI/batch Gemini lưu nhận xét cá nhân vào SQLite theo học viên và buổi; nhận xét AI phải là nháp.
- Thông báo phụ huynh theo khung lời chào/buổi+lớp/nội dung/lời cảm ơn. Nút tạo lại riêng gọi Gemini chỉ cho thông báo; dùng phần điểm mạnh từ feedback đã duyệt ở đúng buổi sau khi bỏ tên, không thay đổi feedback cá nhân. Chưa kiểm tra runtime.
- Database local có schema v5, tổng 10 lớp/59 học viên/77 feedback records ở snapshot mới nhất. Dữ liệu học viên thật và file `Class/` không nằm trong Git; không cố lấy từ remote và không đưa dữ liệu riêng lên Git.
- Repo `origin` là public. Chỉ push mã/tài liệu đã rà soát. API key Gemini nằm ngoài repo, bảo vệ bằng DPAPI.

## Việc gần nhất đã làm

- Nhập 7 lớp từ `Class/*.txt`; giữ PTA24 đã có; tạo buổi, nhập các nhận xét lịch sử gần nhất, và giữ version cũ của PTA24 khi cập nhật.
- Tạo migration 005 cho bảng nhận xét chung và lịch sử version; nối Gemini batch, API đọc/lưu và UI sửa/lưu/sao chép.
- Tạo archive phục hồi đầy đủ trên máy gốc; vị trí/cách khôi phục trong `RECOVERY.md`. Archive chứa dữ liệu cá nhân nên không push.
- Danh sách tick đã rút còn 25 mục (12 tích cực, 13 cần cải thiện); nhận xét cá nhân có nút sao chép. Prompt Gemini yêu cầu tiếng Việt có dấu; thiếu dấu thì thử sửa một lần, vẫn lỗi thì không lưu. Cần người dùng xác nhận qua runtime.
- Có thể nạp đặc điểm hồ sơ cho cả lớp, gỡ từng đặc điểm bằng ×, lưu từng nhận xét batch hoặc lưu toàn bộ sau khi rà soát. Draft batch cũ tạo lại được version mới; feedback đã duyệt được giữ nguyên.
- Mã và tài liệu bàn giao đã được rà soát để commit/push riêng; kiểm tra `git log -1`. Dataset thật và archive không có trên remote.

## Tiếp tục từ đây

1. Trên máy gốc, giữ `data/` và `Class/` hiện có; khởi động lại bằng `npm run start:secure`, tải lại trang `Ctrl+F5`.
2. Kiểm tra “Tạo lại thông báo” ở một session có ít nhất hai feedback cá nhân đã duyệt; xác nhận chỉ thông báo chung đổi version và không có tên/thông tin riêng trong Gemini input/output. Feedback nháp chưa duyệt không được dùng làm căn cứ.
3. Rà soát thông báo mới, lưu rồi tải lại để xác nhận version/persistence; thử sao chép thủ công. Không tự gửi Zalo.
4. Dựa vào kết quả thực tế mới quyết định xử lý timeout, latency hoặc nội dung; không suy đoán hết quota khi chưa có thông tin lỗi Google.
5. Xem HANDOFF cho việc chưa hoàn tất: audit curriculum, đăng nhập/phân quyền, CRUD lớp/học viên, rubric/Demo, backup/restore và kiểm tra runtime.

Không chạy test, cài package, triển khai hoặc thay đổi kiến trúc nếu chưa được người dùng yêu cầu/duyệt. Không commit/push `Class/`, `data/`, database, backup archive, dữ liệu học viên hoặc DPAPI key lên remote public; archive phải được chuyển riêng tư.

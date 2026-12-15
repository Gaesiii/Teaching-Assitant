# Prompt bàn giao cho tài khoản tiếp theo

Bạn tiếp nhận dự án Teacher Assistant trong thư mục `D:\Work\midx\NhanXet`. Hãy đọc theo thứ tự `AGENTS.md`, `HANDOFF.md`, `README.md`, rồi xem các file mã liên quan trước khi sửa.

## Trạng thái hiện tại

- Web local-first dùng Node.js/Express và SQLite trên Windows; dữ liệu lớp/học viên/nhận xét là dữ liệu giả lập. Chưa dùng dữ liệu học viên thật.
- UI tổng thể đã được người dùng chấp thuận. SQLite, màn hình lớp/giáo trình/quan sát/nhận xét, batch Gemini, điểm Checkpoint và lưu đặc điểm học viên đã nối một phần.
- GB1 có 6 học viên giả lập và 14 buổi. Màn hình lớp có dropdown từng buổi; batch nhận xét bỏ qua học viên đã có nhận xét trong buổi đó. Batch chỉ bật cho buổi thường; Checkpoint/Demo để giai đoạn sau.
- Đã nhập 293 template giáo trình lấy được từ bốn API của extension MindX Auto Grader vào SQLite. Theo kết quả tải API, 20/21 tổ hợp môn/cấp có đủ 14 buổi; không có bản ghi nguồn cho Robotics SEMI Intensive buổi 14 nên không tự tạo.
- Nội dung được chuyển HTML sang text; các bản ghi cũ GameMaker B buổi 1/2 có version lịch sử. Mình chỉ kiểm tra cấu trúc DB (số bản ghi, nội dung rỗng/HTML còn sót, khóa ngoại); **người dùng chưa audit tính đúng và đủ của nội dung**. Không được diễn đạt rằng nội dung giáo trình đã được người dùng kiểm chứng.
- Người dùng sẽ tải lại UI bằng `Ctrl+F5` và audit các môn/buổi đã nhập trước khi quyết định làm tiếp. Chưa xác nhận trực quan UI hay đối chiếu nội dung từng buổi với chương trình chính thức.

## Bản sao lưu và Git

- Bản sao SQLite mới nhất ở `data/backups/teacher-assistant-handoff-20261215T093502Z.sqlite` (293 templates; foreign-key check sạch). Bản này và toàn bộ `data/` phải ở local, không đưa lên Git.
- Bản trước khi nhập giáo trình: `data/backups/teacher-assistant-before-curriculum-import-2026-12-15T09-23-27-200Z.sqlite`.
- GitHub remote `origin` là repository public. Người dùng yêu cầu đẩy mã và tài liệu cần thiết lên Git. Chỉ commit mã nguồn và tài liệu đã rà soát; tuyệt đối không đẩy SQLite/backup, API key, file DPAPI, dữ liệu cá nhân hoặc tài liệu handoff có thông tin học viên.
- Mã nguồn và handoff đã được commit và push thành công lên `origin/main` tại commit `53026ab` (handoff này có thể được cập nhật thêm ở commit kế tiếp). Repository public; không đưa SQLite/backup/API key/file DPAPI/tài liệu riêng lên Git.
- Thư mục `Mindx-auto-grader-extension-main/` là mã extension tham khảo do người dùng cung cấp, hiện chưa được commit. Chỉ đưa lên Git nếu đã rà soát quyền/secret và thấy thực sự cần; nội dung giáo trình đã được copy vào SQLite.

## Quy tắc nghiệp vụ quan trọng

- Không suy diễn hành vi cũ thành hành vi hiện tại nếu không có quan sát mới. Đặc điểm hồ sơ hoặc đặc điểm trong nhận xét trước chỉ dùng theo quy trình đã lưu và phải tránh khẳng định tiến bộ khi thiếu bằng chứng.
- Nhận xét phải có căn cứ nội dung đúng buổi, điểm/quan sát đã xác minh và đặc điểm đã lưu; không bịa kết quả hay ngày.
- Nhận xét AI là bản nháp để giảng viên sửa/lưu. Không tự động gửi cho phụ huynh.
- API key Gemini chỉ được đọc bởi backend qua DPAPI/local secret; không đưa key vào Git, chat, log hay prompt.
- Không thêm lại `Generate All Classes`. Không sửa tài liệu nguồn hoặc dữ liệu hiện có ngoài yêu cầu.
- Theo `AGENTS.md`: không chạy test, cài package, deploy hay thao tác ngoài phạm vi nếu người dùng chưa yêu cầu. Khi có thay đổi đáng kể, cập nhật `HANDOFF.md`.

## Việc tiếp theo

1. Chờ người dùng audit các template đã nhập trên UI; hiện chưa có xác nhận nội dung nào là chính xác/đầy đủ. Nếu họ chỉ ra sai sót, sửa theo yêu cầu và giữ lịch sử phiên bản.
2. Hoàn tất xác thực GitHub/push commit local nếu credential đã được cấu hình; không hỏi hoặc nhận API key/mật khẩu qua chat.
3. Tiếp tục các hạng mục sản phẩm sau khi người dùng báo audit xong. Checkpoint/Demo, đăng nhập/phân quyền, backup/restore và CRUD vẫn là các phần chưa hoàn thiện.

Giao tiếp với người dùng bằng tiếng Việt, chủ động nêu chính xác những gì đã kiểm tra và giới hạn chưa xác minh. Không nói đã kiểm tra UI runtime nếu chỉ xem database hoặc mã nguồn.

# Quy tắc làm việc trong dự án

## Trước khi thay đổi

- Đọc `HANDOFF.md` và `README.md`; với thay đổi tính năng, đọc thêm đặc tả gốc trong `docs/` hoặc file DOCX/HTML ở thư mục gốc.
- Phân biệt prototype UI hiện tại với ứng dụng production. Không trình bày dữ liệu/nút demo như tính năng thật.
- Đặc tả người dùng cung cấp là nguồn yêu cầu. Không tự ý bỏ tiêu chí, thay đổi quy trình, sửa file gốc hoặc mở rộng phạm vi.
- Nếu có mâu thuẫn nghiệp vụ hoặc quyết định ảnh hưởng kiến trúc, giải thích rõ và xin người dùng chốt trước khi triển khai phần phụ thuộc.

## Phê duyệt và phạm vi

- Người dùng yêu cầu duyệt thiết kế trước khi bắt đầu ứng dụng thật. Chưa được code production, cài package, tạo database thật, deploy hoặc thay đổi kiến trúc cho tới khi được duyệt rõ.
- Có thể chỉnh prototype UI đã được cho phép; ghi rõ đây chỉ là mô phỏng.
- Không tự thêm lại chức năng `Generate All Classes`; người dùng muốn bỏ chức năng này khỏi phạm vi ban đầu.
- Không hỏi lại điều đã được chốt; nếu thông tin thiếu, tiếp tục phần độc lập và nêu câu hỏi ngắn gọn.

## Dữ liệu và bảo mật

- Không ghi API key, mật khẩu, token, dữ liệu cá nhân học viên thật hoặc ghi chú nhạy cảm vào Git, prototype, log, screenshot hay tài liệu handoff.
- API key Gemini chỉ được dùng ở backend/secret store; không gửi key cho AI để “kiểm tra”. Hướng dẫn người dùng tự cấu hình qua nơi an toàn.
- Dùng dữ liệu giả lập cho prototype và ảnh minh họa.
- Ngoại lệ hiện trạng: người dùng đã yêu cầu nhập dữ liệu các lớp thật vào SQLite trên máy local để thử nghiệm. `Class/`, `data/` và archive phục hồi chứa thông tin học viên thật; giữ chúng riêng trên máy, không commit/push, không đưa lên log, prompt, ảnh hoặc dịch vụ khác. Ngoại lệ này không cho phép deploy/mở LAN hoặc nhập thêm dữ liệu ngoài yêu cầu cụ thể.
- Không tự ghép học viên chỉ vì trùng tên. Giữ lịch sử ghi danh, lớp, điểm và quan sát; không ghi đè lịch sử khi chuyển lớp.
- Ghi chú “học viên cần lưu ý” là dữ liệu nội bộ; không tự chẩn đoán, gắn nhãn hoặc đưa nguyên văn vào nhận xét phụ huynh.

## Quy tắc AI nhận xét

- Nhận xét bằng tiếng Việt chuẩn mực trong môi trường giáo dục, có căn cứ trong nội dung buổi học, điểm và quan sát đã xác minh.
- Tách đặc điểm dài hạn và quan sát của từng buổi. Không suy diễn rằng hành vi cũ vẫn đang xảy ra nếu buổi hiện tại không có bằng chứng.
- Không bịa điểm, hành vi, nội dung giáo trình, kết quả Pass/Fail hoặc tiến bộ.
- Nhận xét AI phải ở trạng thái nháp để giảng viên rà soát, sửa và duyệt.
- Xử lý học viên vắng/thiếu dữ liệu theo điều kiện đã thống nhất; giải thích lý do bỏ qua.

## Cách làm và báo cáo

- Ưu tiên thay đổi nhỏ, dễ xem xét. Không di chuyển/xóa file người dùng nếu chưa rõ mục đích.
- Không chạy test, cài thư viện hay làm thao tác bên ngoài phạm vi trừ khi người dùng yêu cầu hoặc đã duyệt trong kế hoạch.
- Sau khi sửa, báo cáo file nào đổi, giới hạn còn lại, và việc đã/ chưa kiểm chứng. Không nói “đã kiểm thử” nếu chỉ xem mã hoặc ảnh tĩnh.
- Cập nhật `HANDOFF.md` sau mỗi phiên có tiến độ đáng kể; cập nhật `README.md` khi cách chạy/cấu trúc thay đổi.

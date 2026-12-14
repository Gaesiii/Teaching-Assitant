# Teacher Assistant – Trợ lý quản lý và nhận xét học viên

Ứng dụng dự kiến giúp giảng viên quản lý lớp/học viên, lưu lịch sử học tập và tạo nhận xét có AI hỗ trợ. Hiện dự án đang ở giai đoạn prototype giao diện; chưa có ứng dụng production.

## Xem prototype

Mở file `teacher-assistant-prototype.html` trực tiếp bằng trình duyệt trên Windows. Không cần cài package hoặc API key.

Prototype dùng dữ liệu giả lập. Các thao tác không lưu bền vững và không gọi Gemini API; không nhập thông tin học viên thật hoặc bí mật vào đó.

## Cấu trúc

- `HANDOFF.md`: trạng thái, quyết định, giới hạn và việc cần làm tiếp.
- `AGENTS.md`: nguyên tắc dành cho Codex/AI khi làm dự án.
- `teacher-assistant-prototype.html`: bản UI minh họa hiện tại.
- `Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx`, `Teacher_Assistant_Data_Handoff_for_Codex.docx`, `spec_temp.html`: tài liệu được tạo/cung cấp trước đó; cần đối chiếu với yêu cầu mới nhất trước khi dùng làm căn cứ triển khai.
- `src/`, `database/`, `assets/`, `docs/`, `data/`: thư mục khung cho các giai đoạn sau, hiện chưa chứa ứng dụng chạy thật.

## Trạng thái và kế hoạch

Chưa chốt stack frontend/backend, database, hosting, xác thực hoặc quy trình cấu hình Gemini. Chưa có dữ liệu học viên thật được nhập. Trước khi lập trình production, cần chốt các điểm chưa thống nhất trong `HANDOFF.md` và trình thiết kế chi tiết để người dùng duyệt.

## Bảo mật

Không commit `.env`, API key, database thật, backup có dữ liệu cá nhân hoặc thông tin đăng nhập. Nếu triển khai Gemini, mọi yêu cầu phải đi qua backend/secret store; không đặt key trong trình duyệt.

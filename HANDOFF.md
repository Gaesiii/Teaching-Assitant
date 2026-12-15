# Teacher Assistant — bàn giao trạng thái dự án

Cập nhật: 2026-12-15
Ngôn ngữ trao đổi và giao diện: tiếng Việt.

## Trạng thái hiện tại — nguồn sự thật khi tiếp nhận

- Người dùng **chưa audit** 293 nội dung giáo trình vừa nhập và chưa xác nhận chúng đúng/đủ. Assistant chỉ kiểm tra cấu trúc SQLite; không gọi kết quả đó là kiểm chứng giáo trình. Đây là việc đang chờ người dùng làm trên giao diện sau `Ctrl+F5`.
- Đã nhập 293 template từ bốn collection API của extension; 20/21 tổ hợp môn/cấp có 14 buổi theo dữ liệu trả về, thiếu Robotics SEMI Intensive buổi 14. Các bản trùng PRE Basic buổi 1–5 được chọn theo nội dung HTML dài hơn. Nội dung chuyển HTML→text, chưa được đối chiếu nghiệp vụ.
- SQLite đã được backup cục bộ tại `data/backups/teacher-assistant-handoff-20261215T093502Z.sqlite`; file có thể mở, chứa 293 template và kiểm tra khóa ngoại không báo lỗi. Không đưa database/backup lên Git.
- Đã push mã nguồn và tài liệu bàn giao đã rà soát, không chứa dữ liệu riêng, lên `origin/main`; kiểm tra `git log -1` để xem commit mới nhất. Repo là public. API key, DPAPI, database, backup và dữ liệu học viên không lên Git. Thư mục extension tham khảo ở máy local và bị `.gitignore` loại trừ.
- Lớp GB1 có 6 học viên giả lập, dropdown 14 buổi; khi mở lớp backend tạo các buổi còn thiếu. Nhận xét cũ xem theo từng học viên/buổi; batch bỏ qua nhận xét đã có và chỉ bật cho buổi thường. Checkpoint/Demo chưa làm.
- Với batch nhận xét, code hiện ưu tiên đặc điểm tick ở buổi hiện tại; nếu trống thì tự dùng đặc điểm hồ sơ; nếu profile trống thì tìm snapshot đặc điểm trong nhận xét đã lưu gần nhất. Đây là carry-forward người dùng đã yêu cầu, không cần hỏi lại. Nhận xét trước chỉ tham chiếu, không được dùng để tự khẳng định hành vi/tiến bộ hiện tại.
- Nội dung giáo trình buổi 1/2 từng không hiện do frontend không gán dữ liệu trả về; đã sửa phần gán UI, nhưng chưa xác nhận trực quan sau sửa. SQLite templates cũ được giữ lịch sử version khi nhập API.
- Gemini chưa được kiểm chứng end-to-end sau thay đổi gần nhất; UI runtime chưa được xác nhận. Không tuyên bố đã kiểm thử ứng dụng.
- Các mục còn lại: đợi user audit giáo trình; sau đó làm theo sai lệch họ chỉ ra. Checkpoint/Demo, đăng nhập/phân quyền, CRUD lớp/học viên, backup/restore và kiểm tra Internet vẫn chưa hoàn tất. Không tiếp tục feature khác trước khi user hoàn thành audit nếu chưa có chỉ dẫn mới.

Các ghi chú theo phiên bên dưới là lịch sử và có thể mô tả trạng thái cũ; khi mâu thuẫn, ưu tiên mục “Trạng thái hiện tại — nguồn sự thật khi tiếp nhận” và prompt `NEXT_SESSION_PROMPT.md`.

## 1. Mục tiêu

Teacher Assistant là ứng dụng hỗ trợ giảng viên quản lý lớp, học viên, tiến trình học, điểm đánh giá và viết nhận xét bằng AI. Mục tiêu trước mắt là một bản dùng thử cho một giảng viên; về sau có thể mở rộng thành dịch vụ nhiều giảng viên, mỗi người có tài khoản và dữ liệu riêng.

Đây là ứng dụng local-first đang hoàn thiện, chưa phải bản production. Backend Node/SQLite đã nối một phần màn hình lớp, giáo trình, quan sát, bản nháp nhận xét, batch Gemini và rubric Checkpoint. GB1 dùng học viên giả lập. Không dùng dữ liệu học viên thật cho đến khi hoàn thiện đăng nhập/phân quyền và backup; không ghi API key hoặc thông tin nhạy cảm vào repo/handoff.

## 2. Cấu trúc dự án hiện tại

```text
NhanXet/
├── HANDOFF.md                         # Tài liệu tiếp nhận công việc này
├── AGENTS.md                          # Quy tắc cho Codex/AI làm việc trong dự án
├── README.md                          # Tổng quan và hướng dẫn chạy ứng dụng local
├── .gitignore                         # Loại trừ khóa bí mật, dữ liệu và backup
├── teacher-assistant-prototype.html   # Prototype UI hiện tại
├── Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx
├── Teacher_Assistant_Data_Handoff_for_Codex.docx # local-only; ignored by Git (contains student data)
├── spec_temp.html                     # Tài liệu đặc tả HTML được tạo trước đó
├── build_spec.ps1                     # Script tạo tài liệu đặc tả trước đó
├── src/                               # Backend Node/Express và SDK Gemini
├── database/                          # SQL migrations
├── assets/                            # Tài nguyên giao diện
├── docs/                              # Đặc tả, quyết định và tài liệu thiết kế
└── data/                              # Dữ liệu chạy cục bộ; không đưa vào Git
```

`src/server/` hiện có backend Node.js/Express; `database/migrations/` có schema SQL; `data/` giữ SQLite cục bộ và bị Git ignore. Prototype vẫn là giao diện tham khảo, chỉ giáo trình, danh sách/chi tiết lớp, nội dung buổi, quan sát và nhận xét cá nhân đã nối backend. Tài liệu Word/HTML gốc vẫn ở thư mục gốc. `Teacher_Assistant_Data_Handoff_for_Codex.docx` là tài liệu riêng có dữ liệu học viên, không đọc hoặc import.

## 3. Công nghệ hiện có

- Giao diện: HTML/CSS/JavaScript thuần; các màn hình chưa nối backend còn dùng dữ liệu giả.
- Backend: Node.js 24, Express 5, better-sqlite3; Gemini dùng SDK `@google/genai` ở backend.
- Database: SQLite tại `data/teacher-assistant.sqlite`; migrations tăng version, foreign keys và WAL.
- API key không nằm trong dự án hoặc database. `start.ps1` đọc key đã mã hóa bằng DPAPI theo tài khoản Windows hiện tại tại `%LOCALAPPDATA%\TeacherAssistant\gemini-api-key.dpapi`; khi chạy, key được giải mã tạm và truyền qua environment cho backend.
- Chưa có đăng nhập, deploy, backup/restore hay chính sách truy cập nhiều máy.

## 4. Đã hoàn thành

- Tạo giao diện prototype có Dashboard, danh sách/chi tiết lớp, hồ sơ học viên, nhận xét, giáo trình/rubric và màn hình dữ liệu/cấu hình.
- Tạo database SQLite và migration nền cho tài khoản, chương trình, lớp, học viên, ghi danh, buổi học, quan sát, rubric/điểm, nhận xét, audit và tác vụ dữ liệu.
- Nối API lưu/đọc giáo trình và phiên bản lịch sử; danh sách/chi tiết lớp đọc từ SQLite.
- Nối đọc nội dung giáo trình theo chương trình/cấp/số buổi trên màn hình lớp; quan sát theo học viên được lưu riêng với lịch sử sửa.
- Nối preview dữ liệu AI, gọi Gemini Interactions API (`store: false`), lưu bản nháp, sửa phiên bản và duyệt.
- Tạo dữ liệu giả GB1, GameMaker Basic, buổi 1, sáu học viên A–F để thử giao diện.
- Có các luồng minh họa: chọn đặc điểm, nhập quan sát, tạo nháp mẫu, lọc nhận xét, duyệt/sao chép mẫu, chỉnh sửa nội dung demo, xem rubric Checkpoint/Demo, chọn lịch 14 buổi, xem trước import, backup/API/account settings.
- Có dữ liệu học viên giả lập; không phải dữ liệu thật được import từ GPT.
- Màn hình giáo trình có 14 buổi/cấp, Checkpoint của Coding ở buổi 5 và 9, Robotics ở buổi 4 và 8, Demo ở buổi 14.
- Danh sách cấp độ đã được chỉnh theo B → A → I.
- Đã tạo tài liệu bàn giao, quy tắc dự án, README và khung thư mục trong lượt làm việc hiện tại.

## 5. Chức năng còn dang dở / chưa có

Ứng dụng mới có lát cắt để thử luồng giáo trình/lớp/quan sát/nhận xét; chưa sẵn sàng dùng dữ liệu học viên thật. Còn cần:

1. Đăng nhập, thiết lập an toàn hai tài khoản admin và kiểm tra quyền.
2. CRUD lớp, học viên, ghi danh/chuyển lớp và lịch sử đầy đủ qua giao diện/API.
3. Hoàn thiện điểm/rubric theo phiên bản; xác minh đủ 9 tiêu chí và Demo Pass/Fail thủ công.
4. Batch nhận xét một lớp, lưu draft riêng từng học viên và lịch sử checkpoint đã được nối; cần xác nhận với Gemini thật sau khi người dùng khởi động backend và khi quota cho phép. Demo chưa nối.
5. Rà soát luồng tạo nhanh cho một lớp và xử lý vắng/thiếu dữ liệu theo nghiệp vụ.
6. Import/export, backup/restore, kiểm tra Internet bắt buộc và hướng dẫn khôi phục.
7. Kiểm thử nghiệp vụ/bảo mật và deploy bản local sau khi có xác nhận dữ liệu/đăng nhập.

`Generate All Classes` đã được người dùng cho biết nên bỏ khỏi phạm vi vì quá phức tạp. Không tự thêm lại nếu chưa được duyệt.

## 6. Lỗi và giới hạn đã biết

- Cú pháp backend và script inline đã kiểm tra tĩnh; chưa khởi động ứng dụng hoặc kiểm tra runtime sau cập nhật batch/checkpoint.
- Lớp GB1 và học viên A–F là dữ liệu giả. Các thao tác ở những màn hình chưa nối API vẫn chỉ là minh họa.
- Gemini chưa được kiểm chứng end-to-end bằng yêu cầu thật sau các cập nhật gần đây; API key được quản lý cục bộ bằng DPAPI (không ghi plaintext vào repo).
- Prototype chưa được kiểm thử hồi quy đầy đủ sau các chỉnh sửa gần nhất. Không khẳng định các thao tác demo ổn định ngoài những gì đã quan sát trực quan.
- Các tài liệu Word/HTML cũ cần được đọc và đối chiếu trước khi xem là nguồn đặc tả nhất quán; giữ nguyên bản gốc, không tự sửa nội dung.
- Không có repository Git tại thời điểm lập handoff.

## 7. Quy tắc nghiệp vụ đã xác định

### Chương trình và cấp độ

- Coding: Scratch (8–10 tuổi), GameMaker (10–13), Python (12–14), Lập trình web (14–17).
- Robotics: PRE (7–8 tuổi, VEX GO cơ bản), ARM (8–9 tuổi, nâng cao hơn PRE), SEMI (8–10 tuổi, VEX IQ).
- LEGO hiện để trống vì giảng viên hiện tại chưa dạy.
- Mỗi chương trình/cấp có 14 buổi; thứ tự cấp là Basic (B) → Advanced (A) → Intensive (I).
- Coding: Checkpoint buổi 5 và 9; Robotics: buổi 4 và 8; Demo buổi 14.
- Học viên có thể học cấp/lớp tiếp theo; sau buổi 14 có luồng lên cấp, cho phép sửa mã lớp và cập nhật danh sách. Tình huống lớp gộp/chuyển học viên phải giữ nguyên lịch sử lớp cũ.

### Đánh giá và nhận xét

- Checkpoint cần đủ 9 tiêu chí: kiến thức tự học; kiến thức đã học tại lớp; giao tiếp/hợp tác; sử dụng máy tính; giải quyết vấn đề; sáng tạo; tư duy máy tính; luyện tập ở nhà; học tập trên lớp.
- Demo có thể đánh Fail theo lựa chọn của giảng viên; không để AI tự quyết kết quả này.
- Nhận xét phải dùng ngôn ngữ giáo dục, cụ thể, tôn trọng và không bịa hành vi, điểm, nội dung buổi học hay tiến bộ.
- Đặc điểm dài hạn và quan sát theo buổi phải tách biệt. Quan sát cũ không tự động được xem là đang xảy ra; thiếu ghi chú mới không có nghĩa hành vi cũ vẫn tiếp diễn.
- Quan sát cần ngày/thời điểm, nguồn và trạng thái xác minh; có thể theo dõi tiến bộ hoặc hành vi lặp lại nhưng phải thể hiện mốc thời gian.
- Học viên cần lưu ý có khu vực nội bộ riêng. Không đưa nguyên văn ghi chú riêng vào nhận xét gửi phụ huynh; không chẩn đoán hoặc gắn nhãn y tế/tâm lý.
- Khi chuyển lớp, giữ lịch sử lớp cũ, tạo ghi danh mới; lớp mới ưu tiên dữ liệu của lớp mới và không coi dữ liệu lớp trước là trạng thái hiện tại.
- Nút tạo nhanh của lớp dùng nội dung buổi hiện tại và thông tin liên quan trong ít nhất 3 tuần; cần xác nhận rằng không có thay đổi trước khi tạo. Có thể bỏ qua học viên thiếu dữ liệu/vắng không có đánh giá.

## 8. Quyết định quan trọng và điểm cần xác nhận

### Đã được người dùng nêu

- Trước mắt dùng một mình; về sau muốn mở rộng cho nhiều giảng viên với tài khoản/dữ liệu riêng.
- Muốn có hai tài khoản admin để thử (`admin1`, `admin2`); hiện prototype chưa có chức năng tài khoản nên chưa tạo tài khoản thật. Mật khẩu không được ghi trong HANDOFF/README/source; phải cấu hình an toàn khi backend được làm.
- Không muốn truy cập ứng dụng khi offline. Chưa cần deploy công khai hay mở cho nhiều giảng viên lúc này.
- Giai đoạn một dùng API key Gemini của chính người dùng; cách tính quota/chi phí và quản lý key cho nhiều giảng viên sẽ được quyết định khi mở rộng. Key không bao giờ được nhúng vào frontend.
- Không cần `Generate All Classes` trong bản đầu; giữ nút tạo nhanh cho từng lớp.
- Chưa có nội dung giáo trình; sẽ bổ sung sau.
- Không cần import lại lớp/học viên/nhận xét từ dữ liệu GPT cũ vào ứng dụng. Bản đầu cần danh sách lớp trống; người dùng tự tạo lớp, roster và ghi nhận nhận xét đầu tiên. File dữ liệu handoff cũ chỉ là tài liệu tham khảo, không tự nhập vào database.
- Khi xóa tài khoản, người dùng muốn backup dữ liệu và không xóa sạch không thể phục hồi. Ưu tiên vô hiệu hóa/lưu trữ tài khoản và giữ backup, không hard-delete dữ liệu mặc định.

### Cách chạy Windows và database — đã chốt

- Bản đầu chạy trên chính máy Windows, backend bind localhost, database SQLite đặt cục bộ.
- Người dùng chốt SQL; đã chọn SQLite cho single-user/local-first. Không mở cổng LAN hay tự đưa dữ liệu lên cloud.
- Người dùng yêu cầu không truy cập ứng dụng khi offline; yêu cầu đã chốt nhưng cơ chế kiểm tra Internet/chặn ứng dụng chưa triển khai.
- Nếu sau này cần nhiều máy/giảng viên, phải thiết kế hosting, xác thực, phân quyền và database máy chủ riêng.

### Các quyết định vận hành còn mở

1. Cách kiểm tra Internet khi app chạy cục bộ và thông báo/chặn thao tác khi mất kết nối.
2. Cơ chế khởi tạo hai tài khoản admin và khôi phục mật khẩu an toàn.
3. Cách quản lý key/quota Gemini khi mở rộng nhiều giảng viên.
4. Quy trình backup, quyền restore và thời hạn lưu bản backup.
5. Rubric Demo chính thức theo từng chương trình trước khi tính điểm tự động.

## 9. Việc tiếp theo cho tài khoản GPT/Codex mới

1. Đọc `AGENTS.md`, `README.md` và handoff này. Đặc tả gốc là `Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx` / `spec_temp.html`.
2. Người dùng đã duyệt thiết kế và chốt SQLite; tiếp tục làm backend theo module, không hỏi lại lựa chọn này.
3. Khởi động lại server bằng `npm run start:secure` để nạp code mới; lần đầu nhập key ở lời nhắc ẩn để lưu DPAPI. Dùng `npm run key:set` để thay và `npm run key:remove` để xóa. Không yêu cầu người dùng gửi key trong chat.
4. Cho người dùng thử với GB1 giả lập, sửa lỗi quan sát được, sau đó hoàn thiện đăng nhập, CRUD, điểm/rubric, backup và kiểm tra Internet.
5. Chưa dùng dữ liệu học viên thật; chưa deploy hoặc mở truy cập LAN/cloud nếu chưa được duyệt riêng.

## 11. Tiến độ phiên hiện tại

- Người dùng xác nhận thiết kế tổng thể đã ổn và yêu cầu bắt đầu đào sâu lưu trữ/backend.
- Đã soạn `docs/backend-data-design.md`: nhóm dữ liệu, quy tắc lịch sử, luồng backend, nhóm API và bảo vệ/backup.
- Người dùng xác nhận màn hình Giáo trình & rubric là nơi nhập nội dung buổi học. Nội dung dùng chung theo chương trình/cấp/buổi; màn hình lớp lấy nội dung giáo trình theo buổi, còn quan sát học viên được lưu riêng.
- Người dùng chốt dùng SQL nếu phù hợp; triển khai SQLite cho bản cục bộ trên Windows.
- Đã thêm backend Node.js 24/Express 5 + better-sqlite3, migration SQL và API cho giáo trình, danh sách/chi tiết lớp, quan sát và nhận xét.
- Quan sát có lịch sử chỉnh sửa; API tạo bản nháp lấy ngữ cảnh đúng học viên/lớp và 21 ngày quan sát đã xác minh, không lấy ghi chú nội bộ. Nhận xét Gemini lưu thành phiên bản draft, có sửa/duyệt.
- Giao diện giáo trình, danh sách lớp, chi tiết GB1 và luồng quan sát/preview/nhận xét đã nối API SQLite. Những màn hình khác vẫn còn prototype.
- Tích hợp Gemini qua SDK chính thức `@google/genai`, Interactions API với `store: false`; prompt yêu cầu JSON đúng ba mục và không suy diễn từ kế hoạch giáo trình. Chưa xác nhận gọi API thật vì chưa nhập key.
- `start.ps1`/`npm run start:secure` tự đọc key DPAPI; lần đầu nhập key ẩn để lưu. `npm run key:set` thay key; `npm run key:remove` xóa. Không gửi key qua chat.
- Đã sửa lời nhắc trong `start.ps1` thành ASCII sau lỗi PowerShell parser trên máy người dùng; cú pháp script đã được PowerShell parser chấp nhận.
- Theo yêu cầu, đã tạo dữ liệu giả lớp GB1 (GameMaker cấp B), buổi 1 ngày 2026-12-15, trạng thái đang lên lịch; roster gồm Học viên A–F. Buổi học lấy snapshot từ mẫu GameMaker B buổi 1. Chưa tạo quan sát, điểm hay nhận xét.
- Lớp GB1 hiện có trong SQLite; buổi 1 đang lên lịch ngày 2026-12-15, roster A–F. Chưa tạo điểm/quan sát/nhận xét trước khi người dùng bắt đầu nhập.
- README đã cập nhật cách chạy, gồm khởi động thường và khởi động nhập Gemini key ẩn. `npm install` đã hoàn tất; chưa chạy ứng dụng hoặc kiểm thử trong phiên này.
- Cần người dùng khởi động lại backend để nạp migration/API mới, nhập key qua lời nhắc ẩn nếu muốn bật Gemini, rồi dùng dữ liệu giả GB1 để thử.
- Còn thiếu trước khi dùng dữ liệu thật: đăng nhập/mật khẩu an toàn, tạo/sửa lớp và hồ sơ học viên từ UI, điểm/rubric đầy đủ, backup/restore, kiểm tra Internet bắt buộc và kiểm chứng nghiệp vụ.
- Không nhập dữ liệu học viên thật cho tới khi xác thực/backup và toàn bộ luồng liên quan được hoàn thiện.

### Cập nhật tiếp theo — bản nháp Gemini và rubric

- Sửa lỗi danh sách lớp trước đó: giao diện truyền ngược thứ tự tham số vào hàm xác định CP/Demo, khiến lỗi hiển thị như mất kết nối database.
- Bỏ điểm rubric hard-code trong màn hình GB1; màn hình nêu rõ chưa chọn học viên/chưa có điểm lưu và chưa kết nối lưu điểm.
- Khắc phục việc checkbox đặc điểm không tới Gemini: preview và yêu cầu tạo nháp gửi danh sách đặc điểm được giảng viên tick; backend chỉ nhận các giá trị thuộc danh mục cho phép.
- Các đặc điểm tick hiện chỉ áp dụng cho lần nhận xét đó, chưa lưu vào hồ sơ dài hạn. Ghi chú nội bộ tiếp tục không được đưa vào context AI.
- Loại ngày của buổi hiện tại và kế hoạch giáo trình khỏi context gửi Gemini; ngày của quan sát cũ vẫn được giữ để phân biệt mốc quá khứ, còn prompt yêu cầu không nêu ngày cụ thể trong nhận xét.
- Làm rõ giao diện: lưu bản sửa tạo phiên bản mới ở trạng thái chờ duyệt; duyệt chỉ xác nhận trong ứng dụng, không tự gửi phụ huynh.
- Rút gọn prompt và giới hạn output Gemini để giảm thời gian chờ; thời gian phản hồi vẫn phụ thuộc mạng và dịch vụ Gemini.
- Cần khởi động lại backend để nạp endpoint preview mới, sau đó tải lại trình duyệt. Chưa chạy Gemini trực tiếp sau cập nhật này.

### Cập nhật quy trình lưu nhận xét

- Người dùng xác nhận chỉ cần AI soạn nhận xét để giảng viên sửa, lưu và tự copy/paste sang học bạ; không cần hai nút lưu sửa/duyệt riêng.
- UI hiện có một nút `Lưu nhận xét`: lưu nội dung đã chỉnh sửa thành phiên bản mới và chuyển nhận xét sang trạng thái đã lưu/chính thức. Không có thao tác gửi tự động cho phụ huynh.
- Context của buổi sau tham chiếu tối đa sáu nhận xét đã lưu gần nhất của cùng học viên trong cùng lớp. Nhận xét nháp chưa lưu không được dùng làm lịch sử.
- Preview hiển thị các nhận xét trước sẽ gửi làm ngữ cảnh. Prompt chỉ dùng chúng để tránh lặp và đối chiếu; không suy ra tiến bộ nếu dữ liệu buổi hiện tại không chứng minh.
- API lưu nhận xét gộp lưu nội dung và chốt trạng thái trong một giao dịch SQLite. Cần khởi động lại backend để dùng phiên bản mới; chưa gọi Gemini trực tiếp sau thay đổi.

### Cập nhật lưu khóa Gemini trên Windows

- Theo yêu cầu người dùng, lần đầu chạy `npm run start:secure` hoặc dùng `npm run key:set` sẽ nhập key bằng lời nhắc ẩn và lưu dạng DPAPI trong `%LOCALAPPDATA%\TeacherAssistant\gemini-api-key.dpapi`, ngoài thư mục dự án.
- Các lần sau `npm run start:secure` tự giải mã theo đúng tài khoản Windows hiện tại; `npm run key:set` thay key và `npm run key:remove` xóa bản lưu.
- Key không nằm trong Git, source, SQLite hoặc command history. Khi chạy, tiến trình launcher truyền key vào environment để backend dùng và xóa environment khi backend dừng.
- Mã hóa DPAPI gắn với hồ sơ Windows hiện tại; khi đổi máy/tài khoản hoặc không giải mã được, cần chạy `npm run key:set` với key mới.
- Cần dừng tiến trình đang chạy rồi khởi động lại bằng `npm run start:secure` để nạp thay đổi. Chưa kiểm thử giải mã với key thật và không đọc/ghi key người dùng trong phiên này.

### Nội dung buổi học hiển thị trong lớp

- Người dùng xác nhận không cần nhập lại nội dung buổi học trong màn hình lớp; mỗi buổi lấy nội dung trực tiếp từ Giáo trình & rubric theo chương trình, cấp và số buổi.
- Với buổi đang lên lịch, API chi tiết lớp ưu tiên bản giáo trình hiện tại; nếu chưa có template thì dùng snapshot lưu trên buổi. Buổi đã hoàn thành dùng snapshot lịch sử.
- Ô nội dung giáo trình trong lớp chuyển thành chỉ đọc và không còn nút lưu nội dung thực tế. Căn cứ AI nhận nội dung giáo trình làm chủ đề dự kiến, không được xem là bằng chứng học viên đã thực hành/đạt kết quả; quan sát và điểm là bằng chứng riêng.
- Cần khởi động lại server để áp dụng thay đổi; chưa kiểm tra trực tiếp trên giao diện người dùng.
- Khi người dùng thử mở lớp, endpoint chi tiết trả HTTP 500 do truy vấn join giáo trình có cột `id/session_number` không ghi rõ bảng. Đã sửa bằng cách thêm tiền tố `cs.`; cần khởi động lại server và xác nhận mở lớp.

### Tối ưu mở/chạy ứng dụng từ Desktop

- Theo yêu cầu người dùng, tạo luồng dùng hằng ngày không cần mở Visual Studio: shortcut Desktop khởi động backend ẩn, đợi `/api/health` rồi mở `http://127.0.0.1:4173/`.
- Shortcut dừng chỉ dừng tiến trình Node do shortcut mở. Launcher ghi PID, thời điểm tạo, đường dẫn entry point, dấu nhận diện và token shutdown trong `%LOCALAPPDATA%\TeacherAssistant\managed-server.json`; backend xác thực token rồi gọi shutdown để đóng SQLite gọn gàng. Tiến trình mở thủ công không bị shortcut dừng.
- Thêm shortcut đổi/xóa Gemini key; đổi key mã hóa bằng DPAPI, cần dừng và mở lại ứng dụng để backend mới nhận key.
- Các shortcut thực tế trên Desktop: `Mo Teacher Assistant`, `Dung Teacher Assistant`, `Doi Gemini API Key`, `Xoa Gemini API Key`. Tên ASCII để tránh lỗi mã hóa tên shortcut trong PowerShell/OneDrive Desktop.
- Thêm lệnh `npm run app:open`, `npm run app:stop`, `npm run app:shortcuts`; README hướng dẫn cách dùng.
- Đã kiểm tra cú pháp PowerShell và JSON package. Shortcut đã tạo trên Desktop. Chưa chạy luồng mở/dừng thực tế, chưa gọi Gemini; cần dừng mọi tiến trình chạy thủ công trước lần dùng shortcut đầu tiên.

## 10. Bàn giao giữa các tài khoản GPT

- Mỗi lần chuyển tài khoản, yêu cầu GPT/Codex đọc `HANDOFF.md` và các file dự án trước khi tiếp tục.
- Sau mỗi phiên có thay đổi, cập nhật phần trạng thái, lỗi, quyết định và việc kế tiếp trong file này.
- Giữ bản sao backup ở nơi an toàn; không đưa dữ liệu học viên thật, API key, mật khẩu hay token vào tài liệu bàn giao.
- Nếu cần dùng nhiều GPT account, có thể gửi file handoff và các tài liệu dự án cho tài khoản mới. Không cần gửi cả lịch sử chat nếu handoff được cập nhật đầy đủ.
- Quota ChatGPT không phải quota Gemini API. Mức phí/quota của Gemini cần kiểm tra trong Google AI Studio/Google Cloud lúc cấu hình; không suy ra miễn phí vĩnh viễn từ ảnh giới hạn tại một thời điểm.
- Git remote đã tạo: `https://github.com/datvipprono1/Teaching-Assitant.git`, nhánh `main`, snapshot đầu `2dd2431` đã được xác nhận trùng remote. File dữ liệu học viên không nằm trong commit.
- Lần kiểm tra GitHub sau khi push hiển thị repository là Public. Người dùng cần quyết định/đổi visibility nếu muốn private trước khi tiếp tục đẩy cập nhật mới. Không chứa dữ liệu học viên trong commit hiện tại.

### Cập nhật chẩn đoán lỗi Gemini

- Giao diện chỉ báo lỗi Gemini chung dù backend đã có giá trị API key; trạng thái `aiConfigured: true` không xác nhận key hợp lệ hoặc còn quota.
- API tạo bản nháp nay phân loại lỗi 401 (key bị từ chối), 403 (quyền), 429 (quota/giới hạn), 404 (model/endpoint), 400 (yêu cầu), lỗi dịch vụ 5xx và lỗi kết nối. Backend chỉ log HTTP status, mã lỗi và loại lỗi; không log nội dung lỗi có thể chứa thông tin nhạy cảm hay API key.
- Chưa gọi Gemini thật hoặc xác minh key. Cần khởi động lại backend, bấm “Thử lại” và xem thông báo mới trên giao diện để xác định nguyên nhân cụ thể. Người dùng chỉ cần chia sẻ thông báo/mã HTTP, không chia sẻ key.
### Sửa lỗi Gemini HTTP 400

- Nguyên nhân tìm thấy trong payload Interactions API: giới hạn token được gửi ở `max_output_tokens` cấp ngoài, trong khi SDK/API khai báo trường này trong `generation_config`.
- Đã chuyển sang `generation_config: { max_output_tokens: 350 }` trong `src/server/gemini.js`. Cấu trúc `response_format` và model giữ nguyên.
- Đã kiểm tra cú pháp JavaScript; chưa gọi Gemini/key thật. Cần dừng rồi mở lại backend, sau đó thử tạo nhận xét để xác nhận Google chấp nhận payload.
### Bổ sung chẩn đoán khi Gemini vẫn lỗi

- Sau khi sửa vị trí `max_output_tokens`, giao diện vẫn nhận lỗi chung. Mở rộng trích xuất mã trạng thái theo các thuộc tính SDK (`status`, `statusCode`, và `error.code`) vì có thể SDK đặt mã HTTP ở cấu trúc khác.
- Nếu Google trả thông điệp lỗi, backend hiển thị tối đa 320 ký tự trong giao diện và che chuỗi API key/Bearer; backend chỉ log status, code và tên loại lỗi; chi tiết chỉ hiển thị tại giao diện cục bộ và được lọc key/Bearer.
- Chưa gọi Gemini. Cần nạp backend mới và xem thông báo có dòng “Chi tiết Google” để xử lý đúng nguyên nhân.
### Xử lý phản hồi chậm và phân biệt lỗi lưu bản nháp

- Gemini request có timeout 25 giây để tránh chờ vô hạn; lỗi timeout/kết nối có thông báo riêng.
- Route tạo nhận xét ghi nhận riêng lỗi SQLite khi lưu draft: nếu Gemini trả lời nhưng DB không lưu được, giao diện báo lỗi lưu thay vì gán nhầm cho Gemini. Log chỉ ghi code và tên loại lỗi.
- Chưa gọi Gemini hoặc chạy bộ test. Đã kiểm tra cú pháp `src/server/gemini.js` và `src/server/index.js`.
### Sửa nguyên nhân SyntaxError khi nhận xét AI

- Log terminal người dùng gửi cho thấy `SyntaxError` lúc yêu cầu nhận xét, xảy ra ở bước parse JSON từ Gemini, không phải kết nối database. Giới hạn 350 output tokens có thể cắt JSON vì Gemini tính cả thought tokens vào giới hạn.
- Giảm `thinking_level` xuống `low`, tăng `max_output_tokens` lên 900; phản hồi `incomplete` và JSON không hợp lệ nay được báo rõ thay vì lỗi chung. Timeout vẫn 25 giây.
- `No saved assessment` trong preview chỉ nghĩa là buổi này chưa lưu điểm/rubric; không phải trạng thái lưu nhận xét. Quan sát và đặc điểm tick vẫn là căn cứ riêng.
- Đã kiểm tra cú pháp hai file JavaScript. Chưa gọi Gemini bằng key người dùng; cần khởi động lại backend để áp dụng rồi thử lại.
### Tăng mức cá nhân hóa nhận xét theo nội dung buổi

- Người dùng phản hồi bản nháp còn chung chung và có thể lặp giữa các buổi dù giáo trình thay đổi.
- Điều chỉnh prompt để Gemini gắn ít nhất một lời khuyên thực hành với khái niệm/hoạt động cụ thể trong giáo trình, đồng thời coi giáo trình là chủ đề dự kiến, không phải bằng chứng học viên đã làm/đạt.
- Yêu cầu tổng hợp đặc điểm tick với quan sát hiện tại thay vì liệt kê, và tránh lặp cấu trúc/câu chữ từ nhận xét đã lưu. Không tự suy ra tiến bộ.
- Chưa gọi Gemini; cần khởi động lại backend để áp dụng và xem xét bản nháp mới.
### Batch nhận xét theo lớp và lưu điểm Checkpoint

- Theo yêu cầu người dùng, một lớp được gửi trong một yêu cầu Gemini, tối đa 20 học viên; kết quả tạo bản nháp riêng cho từng em, sau đó giảng viên rà soát/sửa và lưu riêng. Không có nút tạo cho toàn bộ các lớp.
- Batch lấy dữ liệu theo từng học viên từ giáo trình hiện tại, quan sát đã xác minh, điểm assessment đã lưu, đặc điểm được tick ở lượt hiện tại và tối đa sáu nhận xét đã lưu trước. Chỉ gửi mã tham chiếu ẩn danh cho Gemini, không gửi tên; bỏ qua học viên chưa có quan sát, điểm hoặc đặc điểm giảng viên xác nhận và trả lý do. Tất cả phản hồi phải đủ trước khi ghi draft, mỗi draft có source snapshot và phiên bản SQLite riêng.
- Bổ sung fallback `GEMINI_FALLBACK_MODEL` (mặc định `gemini-3.5-flash-lite`) khi model chính trả lỗi model 404, HTTP 429 hoặc lỗi dịch vụ 5xx/UNAVAILABLE; không bảo đảm model dự phòng còn quota/khả dụng vì giới hạn tính theo project/model.
- Thêm lưu rubric Checkpoint cho Coding buổi 5/9 và Robotics buổi 4/8; GET/PUT theo học viên, kiểm tra đủ 9 tiêu chí, lưu Practice/Checkpoint Score, tạo snapshot phiên bản và audit event. Demo chưa nối. Migration DB 003 thêm version assessment và bảng snapshot; rubric seed sau seed program.
- UI nối nút batch trong lớp, consent trước khi gửi, hiển thị các bản nháp riêng để sửa/lưu; tab điểm nạp/lưu dữ liệu theo học viên. Điểm chỉ được nhập đúng session checkpoint của chương trình.
- Người dùng báo nhận xét batch còn chung chung và chưa liên hệ đủ với nội dung buổi. Đọc riêng course template GB1/buổi 1 (chỉ dùng nội dung giáo trình, không đọc dữ liệu khác): nội dung lưu thành một chuỗi dính, không xuống dòng. Thêm chuẩn hóa ranh giới chữ thường/chữ hoa để tách chủ đề và bài tập; truyền `lesson.topics`/`lesson.homework` có cấu trúc vào AI. Siết prompt: ít nhất hai trong ba mục liên hệ với chủ đề hiện tại, lời khuyên bắt buộc có thao tác luyện cụ thể, không chuyển workshop sang “buổi tới”, không khẳng định đã thực hành nếu thiếu quan sát/điểm; xử lý tick mâu thuẫn và tránh lặp giữa học viên.
- Nhận xét đã lưu trước đó không tự đổi; tạo batch lại sẽ tạo phiên bản mới cho từng học viên, sau đó có thể rà soát và lưu bản muốn dùng.
- Người dùng báo trang giáo trình hiển thị trống ở GameMaker B buổi 1 nhưng buổi 2 vẫn có nội dung. Đọc chỉ hai template GameMaker B buổi 1/2 ở SQLite: nội dung cả hai vẫn còn, đều version 1. Tìm thấy `loadCurriculumFromBackend()` nạp template rồi gọi `renderCurriculum()`, hàm này lưu lại ô buổi đang hiển thị (rỗng ban đầu) trước khi vẽ, ghi đè bản vừa tải trong bộ nhớ. Đã thêm chế độ render sau khi hydrate để không lưu đè ô cũ; chưa sửa dữ liệu SQLite.
- Người dùng báo đặc điểm tick mất sau khi rời học viên, và batch chỉ tạo cho A/F. Thêm migration 004 lưu bộ đặc điểm hồ sơ theo từng học viên, có phiên bản lịch sử; API GET/PUT và roster trả hồ sơ. UI tách đặc điểm dài hạn khỏi xác nhận cho buổi hiện tại: xem profile, nạp đặc điểm profile vào buổi hiện tại theo từng học viên, lưu lựa chọn vào hồ sơ. Batch có checkbox xác nhận dùng profile còn phù hợp cho học viên chưa tick lần này; mặc định không tự áp dụng. Hiển thị tên và lý do từng học viên bị bỏ qua (thay vì chỉ báo số lượng). A/F có quan sát lưu; B-E thiếu quan sát/điểm nếu không có đặc điểm đang chọn hoặc opt-in dùng hồ sơ.
- Migration 004 và backend mới chưa được nạp vào tiến trình đang chạy; cần khởi động lại server để tạo bảng. Đã kiểm tra cú pháp Node và biên dịch tĩnh bốn script inline; chưa chạy ứng dụng, migration thật hoặc Gemini.
- Ảnh người dùng cho thấy 503, sau đó log cho thấy NotFoundError 404 ở các lượt thử. HTTP 503 không đồng nghĩa với hết quota/key sai; 404 có thể là model/endpoint không được project đó phục vụ. Đã đổi fallback mặc định từ model 2.5 có điều kiện truy cập lịch sử sang model hiện hành 3.5 Flash-Lite, và cho fallback thử khi model chính trả 404. Cần dừng/khởi động lại server để áp dụng; nếu vẫn lỗi, cần phần “Chi tiết Google” trên giao diện để phân biệt model và endpoint.
- Đã chạy kiểm tra cú pháp Node cho ba module backend và biên dịch tĩnh bốn script inline trong HTML bằng `new Function`; không chạy test, không gọi API Gemini, không kiểm tra runtime UI hay thao tác database thật. Xác nhận một lượt Gemini thật cần quota Google còn và model phản hồi.
- Giới hạn cần biết: đặc điểm tick chưa được lưu dài hạn; Demo, quản lý tạo/sửa lớp/học viên, backup/restore, đăng nhập/phân quyền chưa hoàn tất. Bản này là ứng dụng local-first thử nghiệm, chưa phù hợp dữ liệu học viên thật cho đến khi hoàn thiện kiểm soát truy cập và backup.


### Class sessions, comments, and curriculum display fix

- Opening a class creates missing session records up to 14. Sessions without a known class date retain an empty date. The session dropdown opens each lesson and saved comments per student.
- Batch generation skips students who already have a comment in that session. It uses currently selected traits, saved profile traits, or traits from the latest saved feedback snapshot. Batch comments are enabled for regular lessons only; Checkpoint and Demo remain out of scope.
- User reported missing curriculum content on lessons 1 and 2. Read only the relevant SQLite metadata: GameMaker B templates for lessons 1 and 2 still contain 146/255 characters; GB1 is linked to `gamemaker`/B and class session snapshots exist. The backend join returns lesson 1 content correctly. `openBackendClass()` failed to assign `currentSession.content` to the page controls.
- Restored assignments for lesson content, session metadata, status, and curriculum source when opening/changing lessons. SQLite content was not changed. Inline scripts compile statically; the app has not been opened at runtime to visually confirm. Reload after the updated app is served.

### Import giáo trình từ MindX Auto Grader

- Theo yêu cầu người dùng, đọc bốn collection API mà extension dùng; không sửa extension. Thu được 298 bản ghi nguồn, gồm 5 bản trùng PRE Basic buổi 1–5. Với bản trùng, chọn nội dung HTML dài hơn từ collection Robotics.
- Chuyển nội dung HTML sang văn bản, giữ tiêu đề mục, danh sách và bài tập; nhập các bản ghi hợp lệ vào `course_templates`. Mapping theo mã khóa trong extension: Scratch SB/SA/SI, GameMaker GB/GA/GI, Python PTB/PTA/PTI, Web JSB/JSA/JSI, PRE, ARM và SEMI mỗi nhóm B/A/I.
- Đã ghi 293 template duy nhất: tạo 291, cập nhật 2 template GameMaker B buổi 1/2; mỗi thay đổi có version trong `course_template_versions` và audit event `curriculum.imported`. Bản cũ của GameMaker B buổi 1/2 được giữ làm version trước.
- Đã tạo SQLite backup trước khi ghi tại `data/backups/teacher-assistant-before-curriculum-import-2026-12-15T09-23-27-200Z.sqlite`.
- Kiểm tra cấu trúc DB sau import (do assistant thực hiện, không phải audit nội dung): theo kết quả lấy API, 20/21 tổ hợp chương trình/cấp có đủ 14 buổi; Robotics SEMI Intensive có buổi 1–13, API không trả record buổi 14. 293 template không rỗng, không còn HTML thô, `PRAGMA foreign_key_check` trả về 0 lỗi. Các kiểm tra này không xác nhận tính đúng/đủ về nghiệp vụ của từng nội dung.
- Sau lần nhập đầu, đã sửa mã hóa dấu tiếng Việt trong 293 tiêu đề và cập nhật tiêu đề ở phiên bản hiện hành. Nội dung lesson không bị ảnh hưởng. Kiểm tra lại không còn dấu `?` trong tiêu đề.
- Cần người dùng tải lại trang (Ctrl+F5) để xem giáo trình. Chưa xác nhận trực quan UI; không gọi Gemini. Nội dung được sao chép vào SQLite nên việc extension/API ngừng hoạt động không ảnh hưởng việc đọc giáo trình đã nhập.
- Người dùng chưa audit dữ liệu giáo trình sau import và chưa xác nhận nội dung từng buổi là đúng/đủ. Đây vẫn là bước chờ; không trình bày kết quả truy vấn/cấu trúc SQLite như xác nhận nội dung học thuật. Người dùng muốn xem toàn bộ trên UI rồi mới làm tiếp.

### Bàn giao tài khoản tiếp theo

- Theo yêu cầu người dùng, tạo bản SQLite snapshot `data/backups/teacher-assistant-handoff-20261215T093502Z.sqlite`; xác minh file đọc được, có 293 course templates và `foreign_key_check` sạch. Backup này và data directory bị ignore, chỉ giữ trên máy.
- Tạo `NEXT_SESSION_PROMPT.md` với trạng thái, đường dẫn backup, quy tắc bảo mật/nghiệp vụ và các bước tiếp theo; tài khoản kế tiếp cần đọc prompt cùng `AGENTS.md`, `HANDOFF.md`, `README.md`.
- Người dùng yêu cầu đẩy mã/tài liệu lên Git. Commit `53026ab` đã được push thành công lên `origin/main`. Repository origin là public. Không đưa database/backup/API key/file DPAPI/tài liệu riêng lên Git.

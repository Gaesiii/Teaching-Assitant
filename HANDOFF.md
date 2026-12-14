# Teacher Assistant — bàn giao trạng thái dự án

Cập nhật: 2026-12-14  
Ngôn ngữ trao đổi và giao diện: tiếng Việt.

## 1. Mục tiêu

Teacher Assistant là ứng dụng hỗ trợ giảng viên quản lý lớp, học viên, tiến trình học, điểm đánh giá và viết nhận xét bằng AI. Mục tiêu trước mắt là một bản dùng thử cho một giảng viên; về sau có thể mở rộng thành dịch vụ nhiều giảng viên, mỗi người có tài khoản và dữ liệu riêng.

Đây không phải ứng dụng đang vận hành: hiện chỉ có một trang HTML prototype với dữ liệu giả lập. Không được nhập dữ liệu học viên thật, API key hay thông tin nhạy cảm vào prototype hoặc các file handoff.

## 2. Cấu trúc dự án hiện tại

```text
NhanXet/
├── HANDOFF.md                         # Tài liệu tiếp nhận công việc này
├── AGENTS.md                          # Quy tắc cho Codex/AI làm việc trong dự án
├── README.md                          # Tổng quan và hướng dẫn mở prototype
├── .gitignore                         # Loại trừ khóa bí mật, dữ liệu và backup
├── teacher-assistant-prototype.html   # Prototype UI hiện tại
├── Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx
├── Teacher_Assistant_Data_Handoff_for_Codex.docx # local-only; ignored by Git (contains student data)
├── spec_temp.html                     # Tài liệu đặc tả HTML được tạo trước đó
├── build_spec.ps1                     # Script tạo tài liệu đặc tả trước đó
├── src/                               # Chỗ dành cho ứng dụng sau khi duyệt thiết kế
├── database/                          # Chỗ dành cho schema/migration sau khi chốt DB
├── assets/                            # Tài nguyên giao diện
├── docs/                              # Đặc tả, quyết định và tài liệu thiết kế
└── data/                              # Dữ liệu chạy cục bộ; không đưa vào Git
```

Các thư mục `src/`, `database/`, `assets/`, `docs/`, `data/` hiện chỉ là khung. Chưa có mã ứng dụng, database hay cấu hình deploy trong đó. Tài liệu cũ vẫn ở thư mục gốc theo yêu cầu không di chuyển. `Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx` và `spec_temp.html` có cùng nội dung văn bản sau khi chuẩn hóa khoảng trắng/định dạng; đây là hai định dạng của cùng đặc tả v1.0, không phải hai nguồn yêu cầu độc lập. `Teacher_Assistant_Data_Handoff_for_Codex.docx` là tài liệu dữ liệu/ghi chú nghiệp vụ riêng, chỉ nằm trên máy này và bị `.gitignore` loại khỏi repository vì chứa dữ liệu học viên.

## 3. Công nghệ hiện có

- Prototype: một file HTML/CSS/JavaScript thuần, không cần cài package để xem.
- Prototype dùng dữ liệu mẫu được khai báo trong JavaScript; trạng thái tương tác chỉ tồn tại trong phiên trang.
- Chưa có frontend framework, backend, database, hệ thống tài khoản, Gemini API, hosting hoặc domain.
- Không có API key trong dự án.
- Chưa chốt stack sản phẩm. Không tự suy diễn rằng prototype hiện tại là công nghệ đã chọn cho production.

## 4. Đã hoàn thành

- Tạo giao diện prototype có Dashboard, danh sách/chi tiết lớp, hồ sơ học viên, nhận xét, giáo trình/rubric và màn hình dữ liệu/cấu hình.
- Có các luồng minh họa: chọn đặc điểm, nhập quan sát, tạo nháp mẫu, lọc nhận xét, duyệt/sao chép mẫu, chỉnh sửa nội dung demo, xem rubric Checkpoint/Demo, chọn lịch 14 buổi, xem trước import, backup/API/account settings.
- Có dữ liệu học viên giả lập; không phải dữ liệu thật được import từ GPT.
- Màn hình giáo trình có 14 buổi/cấp, Checkpoint của Coding ở buổi 5 và 9, Robotics ở buổi 4 và 8, Demo ở buổi 14.
- Danh sách cấp độ đã được chỉnh theo B → A → I.
- Đã tạo tài liệu bàn giao, quy tắc dự án, README và khung thư mục trong lượt làm việc hiện tại.

## 5. Chức năng còn dang dở / chưa có

Prototype chưa phải ứng dụng dùng thật. Còn cần thiết kế, duyệt và triển khai:

1. Chốt kiến trúc triển khai, nơi chạy app và nơi lưu dữ liệu lâu dài.
2. Chốt xác thực/tài khoản. Trước mắt chỉ một giảng viên, nhưng người dùng muốn có đăng nhập; về sau cần cô lập dữ liệu theo tài khoản.
3. Backend và database thật; CRUD lớp, học viên, ghi danh, buổi học, quan sát, điểm và nhận xét.
4. Lưu lịch sử quan sát/đặc điểm theo thời gian và phân biệt dữ liệu hiện tại với quá khứ.
5. Nhập dữ liệu cũ từ tài liệu/chat bằng JSON/CSV/XLSX có xem trước, kiểm tra trùng và xác minh; không tự ghép học viên chỉ vì trùng tên.
6. Quản lý giáo trình thật. Nội dung các buổi học chưa được cung cấp; phải hỗ trợ nhập/bổ sung sau.
7. Tính toán điểm/rubric và kiểm tra hợp lệ. Checkpoint có đủ 9 tiêu chí bắt buộc; Demo có tiêu chí riêng theo môn và giảng viên chọn Pass/Fail.
8. Tích hợp Gemini qua backend. API key do chủ tài khoản tự cấu hình an toàn; tuyệt đối không đưa vào frontend, Git hoặc file export.
9. Tạo nhận xét AI từng học viên, biên tập, duyệt, sao chép, lịch sử phiên bản và xử lý lỗi API.
10. Nút tạo nhanh cho một lớp: nội dung buổi hiện tại + dữ liệu học viên liên quan trong ít nhất 3 tuần. Phải tránh biến quan sát cũ thành khẳng định hiện tại khi không có ghi chú mới.
11. Import/export, backup/restore có kiểm tra và cảnh báo phù hợp.
12. Kiểm thử nghiệp vụ, bảo mật, khôi phục sau lỗi và deploy bản dùng thử.

`Generate All Classes` đã được người dùng cho biết nên bỏ khỏi phạm vi vì quá phức tạp. Không tự thêm lại nếu chưa được duyệt.

## 6. Lỗi và giới hạn đã biết

- Chưa có lỗi runtime production để báo cáo vì chưa có ứng dụng production.
- Toàn bộ lớp/học viên/nội dung/điểm trên prototype là minh họa. Nút “Lưu”, “Duyệt”, “Sao lưu”, “Import”, “API” không đảm bảo lưu dữ liệu thật.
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

### Cách chạy Windows và database — cần chốt

- Có thể chạy web app trên chính máy Windows mà không deploy: backend lắng nghe localhost, người dùng mở giao diện bằng trình duyệt, database nằm trên máy. Máy phải bật và ứng dụng phải chạy để truy cập.
- SQLite từng được đề xuất; người dùng hỏi có thể dùng MongoDB không. Cả MongoDB Community cài cục bộ trên Windows lẫn SQLite đều có thể lưu dữ liệu trên máy. Chưa chọn hệ quản trị; so sánh chi phí vận hành, backup, quyền truy cập và độ phù hợp mô hình lớp/ghi danh/đánh giá trước khi duyệt.
- Người dùng yêu cầu không truy cập ứng dụng khi offline; xem đây là yêu cầu đã chốt. Có thể giữ database ở máy nhưng app phải kiểm tra kết nối Internet và không mở chế độ offline. Gemini API cũng cần Internet.
- Nếu sau này truy cập từ nhiều máy/giảng viên thì cần thiết kế hosting, xác thực, phân quyền và nơi lưu database riêng; không tự ý đưa dữ liệu lên cloud ở bản đầu.

### Chưa thống nhất, cần hỏi trước thiết kế production

1. Người dùng hỏi về lưu database trên máy Windows và khả năng dùng MongoDB. Chưa chọn SQLite hay MongoDB local. Cần chốt cách kiểm tra kết nối Internet khi chạy app cục bộ và cách báo lỗi nếu Internet mất.
2. Hai tài khoản admin đã được yêu cầu, nhưng cần cơ chế thiết lập mật khẩu an toàn; không ghi mật khẩu mẫu vào source/tài liệu. Nếu mật khẩu tạm quá yếu thì yêu cầu đổi trước khi dùng thật.
3. Đổi tài khoản ChatGPT/GPT không chuyển API key, quota Gemini, database hay hosting. Dự án cần được bàn giao bằng thư mục/file, không phụ thuộc lịch sử chat.
4. Cách quản lý key và quota khi mở rộng nhiều giảng viên chưa quyết định.
5. Quy trình backup/lưu trữ khi vô hiệu hóa hoặc xóa tài khoản cần làm rõ (ai có quyền restore, thời hạn lưu, dữ liệu nào được giữ).
6. Đặc tả Demo/rubric có thể khác nhau giữa chương trình; cần rubric chính thức trước khi tính điểm tự động.

## 9. Việc tiếp theo cho tài khoản GPT/Codex mới

1. Đọc `AGENTS.md`, `README.md` và file này. Đặc tả v1.0 nằm ở `Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx`; `spec_temp.html` là bản HTML có cùng văn bản. Tài liệu dữ liệu học viên `Teacher_Assistant_Data_Handoff_for_Codex.docx` không có trong GitHub clone; người dùng đã chốt bắt đầu với danh sách lớp trống, không import dữ liệu GPT cũ. Chỉ yêu cầu người dùng cung cấp riêng tài liệu đó nếu họ đổi quyết định.
2. Tiếp tục giữ `teacher-assistant-prototype.html` làm prototype tham khảo; không nhầm nó với ứng dụng thật.
3. Trả lời các điểm cần chốt ở mục 8, nhất là hosting/DB và loại tài khoản.
4. Soạn thiết kế production: kiến trúc, schema, bảo mật API key, flow nhận xét, wireframe, import/export/backup, triển khai và kiểm thử.
5. Trình thiết kế để người dùng duyệt. Không bắt đầu code production, cài package, thay đổi cấu trúc app hoặc deploy trước khi được duyệt.
6. Sau khi được duyệt, làm từng module; báo cáo file thay đổi và kiểm chứng từng luồng theo kế hoạch đã thống nhất.

## 10. Bàn giao giữa các tài khoản GPT

- Mỗi lần chuyển tài khoản, yêu cầu GPT/Codex đọc `HANDOFF.md` và các file dự án trước khi tiếp tục.
- Sau mỗi phiên có thay đổi, cập nhật phần trạng thái, lỗi, quyết định và việc kế tiếp trong file này.
- Giữ bản sao backup ở nơi an toàn; không đưa dữ liệu học viên thật, API key, mật khẩu hay token vào tài liệu bàn giao.
- Nếu cần dùng nhiều GPT account, có thể gửi file handoff và các tài liệu dự án cho tài khoản mới. Không cần gửi cả lịch sử chat nếu handoff được cập nhật đầy đủ.
- Quota ChatGPT không phải quota Gemini API. Mức phí/quota của Gemini cần kiểm tra trong Google AI Studio/Google Cloud lúc cấu hình; không suy ra miễn phí vĩnh viễn từ ảnh giới hạn tại một thời điểm.
- Git remote đã tạo: `https://github.com/datvipprono1/Teaching-Assitant.git`, nhánh `main`, snapshot đầu `2dd2431` đã được xác nhận trùng remote. File dữ liệu học viên không nằm trong commit.
- Lần kiểm tra GitHub sau khi push hiển thị repository là Public. Người dùng cần quyết định/đổi visibility nếu muốn private trước khi tiếp tục đẩy cập nhật mới. Không chứa dữ liệu học viên trong commit hiện tại.

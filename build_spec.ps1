$ErrorActionPreference = 'Stop'
$outPath = Join-Path (Get-Location) 'Dac_ta_xay_dung_web_nhan_xet_hoc_vien.docx'
$htmlPath = Join-Path (Get-Location) 'spec_temp.html'
$script:html = [System.Text.StringBuilder]::new()

function Add-Text([string]$Text, [string]$Style='Normal') {
  $tag = if ($Style -eq 'Title' -or $Style -eq 'Heading 1') {'h1'} elseif ($Style -eq 'Heading 2') {'h2'} else {'p'}
  [void]$script:html.Append('<' + $tag + '>' + [Net.WebUtility]::HtmlEncode($Text) + '</' + $tag + '>')
}
function Add-Title([string]$Text) { Add-Text $Text 'Title' }
function Add-H1([string]$Text) { Add-Text $Text 'Heading 1' }
function Add-H2([string]$Text) { Add-Text $Text 'Heading 2' }
function Add-Table([string[]]$Headers, [object[]]$Rows) {
  [void]$script:html.Append('<table><thead><tr>')
  foreach ($header in $Headers) { [void]$script:html.Append('<th>' + [Net.WebUtility]::HtmlEncode($header) + '</th>') }
  [void]$script:html.Append('</tr></thead><tbody>')
  foreach ($row in $Rows) {
    [void]$script:html.Append('<tr>')
    for ($c=0; $c -lt $Headers.Count; $c++) { [void]$script:html.Append('<td>' + [Net.WebUtility]::HtmlEncode([string]$row[$c]) + '</td>') }
    [void]$script:html.Append('</tr>')
  }
  [void]$script:html.Append('</tbody></table>')
}
function Add-Bullets([string[]]$Items) { [void]$script:html.Append('<ul>'); foreach($item in $Items) { [void]$script:html.Append('<li>' + [Net.WebUtility]::HtmlEncode($item) + '</li>') }; [void]$script:html.Append('</ul>') }
function Add-Numbered([string[]]$Items) { [void]$script:html.Append('<ol>'); foreach($item in $Items) { [void]$script:html.Append('<li>' + [Net.WebUtility]::HtmlEncode($item) + '</li>') }; [void]$script:html.Append('</ol>') }

$html.Append('<!doctype html><html><head><meta charset="utf-8"><style>body{font-family:Arial,sans-serif;font-size:10pt;color:#222;line-height:1.35}h1{font-size:17pt;color:#17365D;margin-top:20pt;margin-bottom:8pt}h2{font-size:12pt;color:#2F5597;margin-top:12pt;margin-bottom:5pt}p,li{margin:4pt 0}table{border-collapse:collapse;width:100%;margin:8pt 0 12pt;font-size:9pt}th{background:#D9E2F3;text-align:left}th,td{border:1px solid #8497B0;padding:5px;vertical-align:top}ul,ol{margin-top:3pt;margin-bottom:8pt}.cover{page-break-after:always;text-align:center;padding-top:120px}.cover h1{font-size:26pt}.cover h2{font-size:20pt;color:#333}.small{font-size:11pt;color:#555}</style></head><body><div class="cover"><h1>ĐẶC TẢ XÂY DỰNG WEBSITE</h1><h2>TRỢ LÝ NHẬN XÉT HỌC VIÊN</h2><p class="small">Tài liệu yêu cầu sản phẩm và lộ trình triển khai</p><p class="small">Phiên bản 1.0  |  Ngày 14/12/2026</p></div>') | Out-Null
Add-Text 'Mục tiêu: tạo ứng dụng quản lý lớp và hỗ trợ giảng viên viết nhận xét có căn cứ, lưu lịch sử lâu dài, dùng riêng trên máy ở giai đoạn đầu và có cấu trúc sẵn cho nhiều tài khoản giảng viên khi triển khai sau này.'

Add-H1 '1. Tóm tắt quyết định đã thống nhất'
Add-Table @('Hạng mục','Quyết định') @(
  @('Giai đoạn hiện tại','Chỉ người dùng chính sử dụng; chưa triển khai công khai. Thiết kế dữ liệu có chủ sở hữu để hỗ trợ nhiều giảng viên về sau.'),
  @('Dữ liệu bài học','Chưa nhập nội dung từng buổi/môn; thiết kế để bổ sung sau theo chương trình, cấp và buổi.'),
  @('Tạo nhận xét','AI qua API là lựa chọn mong muốn; API key do người dùng cung cấp và không đặt trong frontend/source/Git. Có thể có chế độ quy tắc không dùng AI.'),
  @('Kiểm duyệt','Nhận xét AI luôn là bản nháp, giảng viên xem/sửa/duyệt trước khi lưu hoặc xuất.'),
  @('Lưu trữ','Bản đầu local-first trên Windows; có sao lưu/khôi phục và xuất dữ liệu.'),
  @('Đánh giá Demo','Giảng viên tự chọn Pass hoặc Fail; không tự động quyết định theo điểm.'),
  @('Lên khóa','Sau buổi Demo có nút Lên khóa; đề xuất mã khóa tiếp theo, cho phép sửa, rồi hỏi có cập nhật roster không.'),
  @('Xóa lớp','Ưu tiên lưu trữ lớp để ẩn khỏi danh sách hoạt động nhưng giữ lịch sử; chỉ xóa hẳn qua thao tác quản trị có cảnh báo.')
)

Add-H1 '2. Phạm vi sản phẩm'
Add-H2 '2.1 Bản đầu'
Add-Bullets @('Quản lý tài khoản giảng viên nội bộ (giai đoạn đầu có một tài khoản/người dùng chính).','Tạo và chỉnh sửa khối, chương trình, lớp, cấp độ, roster, học viên và ghi danh theo thời gian.','Nhập nội dung buổi học, quan sát riêng từng học viên, điểm và rubric theo loại buổi.','Tạo nhận xét từng học viên, cả lớp hoặc nhiều lớp; có bước duyệt và lịch sử phiên bản.','Tạo lớp cấp tiếp theo, cập nhật roster, lưu trữ lớp, sao lưu/khôi phục, nhập/xuất dữ liệu.','Thiết kế lớp phân quyền và quyền sở hữu dữ liệu để có thể đưa lên máy chủ nhiều giảng viên trong giai đoạn sau.')
Add-H2 '2.2 Ngoài phạm vi ban đầu'
Add-Bullets @('Đưa web lên Internet công khai hoặc cấp tài khoản cho nhiều giảng viên ngay ở bản đầu.','Tự động gửi nhận xét cho phụ huynh/hệ thống học bạ.','Tự đánh Pass/Fail dựa trên điểm.','Điền sẵn toàn bộ 42 nội dung buổi học cho mọi chương trình; các nội dung sẽ được nhập sau.','Tự khôi phục toàn bộ dữ liệu ChatGPT cũ khi nội dung đó chưa được cung cấp/export.')

Add-H1 '3. Cấu trúc chương trình học'
Add-Text 'Cấu trúc phân cấp: Khối học → chương trình/lớp học → cấp độ → buổi học. Mỗi chương trình được cấu hình độc lập để sau này có thể thêm hoặc sửa khối, cấp, số buổi và rubric.'
Add-Table @('Khối','Chương trình','Độ tuổi tham khảo','Ghi chú') @(
 @('LEGO','Chưa cấu hình','Chưa xác định','Để trống; không dùng ở giai đoạn đầu.'),
 @('Robotics','PRE','7–8','Lắp ráp mô hình và lập trình cơ bản bằng VEX GO.'),
 @('Robotics','ARM','8–9','Lắp ráp và lập trình bằng VEX GO ở mức nâng cao hơn PRE.'),
 @('Robotics','SEMI','8–10','Cấp cao nhất Robotics; dùng code VEX IQ thay VEX GO.'),
 @('Coding','Scratch','8–10','Lập trình Scratch.'),
 @('Coding','GameMaker','10–13','Lập trình game bằng GameMaker.'),
 @('Coding','Python','12–14','Lập trình Python.'),
 @('Coding','Lập trình web','14–17','Lập trình web.')
)
Add-Text 'Mỗi chương trình/lớp có các cấp B (Basic), A (Advanced), I (Intensive). Một học viên có thể học tiếp, gia hạn cùng cấp, chuyển cấp hoặc chuyển chương trình; các lần ghi danh được lưu thành lịch sử riêng.'

Add-H1 '4. Lịch học, loại buổi và rubric'
Add-Table @('Khối','Checkpoint 1','Checkpoint 2','Demo') @(
 @('Coding','Buổi 5','Buổi 9','Buổi 14'),
 @('Robotics','Buổi 4','Buổi 8','Buổi 14'),
 @('LEGO','Chưa cấu hình','Chưa cấu hình','Chưa cấu hình')
)
Add-Bullets @('Mỗi cấp B/A/I có 14 buổi. Buổi 14 là Demo.','Mỗi chương trình có mẫu rubric và thang điểm riêng; không mặc định dùng chung công thức giữa các môn.','Checkpoint hiện có bộ tiêu chí tham khảo 9 mục, mỗi mục thang 5: kiến thức tự học; kiến thức đã học tại lớp; giao tiếp/hợp tác; sử dụng máy tính; giải quyết vấn đề; sáng tạo; tư duy máy tính; luyện tập về nhà; học tập trên lớp.','Competency Score = trung bình cộng đúng 9 tiêu chí. Practice Score và Checkpoint Score là trường riêng, không cộng vào Competency Score. Lưu số gốc chính xác và cấu hình quy tắc làm tròn hiển thị.','Một số dữ liệu cũ có thể theo rubric/công thức khác; mỗi assessment phải gắn với phiên bản rubric, chương trình, cấp và thời điểm áp dụng.','Mẫu Demo GameMaker đã ghi nhận: Tư duy máy tính & thuật toán 2; Sáng tạo 1; Giao tiếp/hợp tác 0.5; Giải quyết vấn đề 0.5; Sử dụng máy tính 1; tổng trọng số 5. Chỉ áp dụng khi lớp/chương trình chọn đúng rubric này.','Pass/Fail ở Demo do giảng viên tự chọn; có thể lưu lý do/ghi chú. Nếu không đánh giá thì trạng thái cần thể hiện rõ, không tự suy ra từ điểm.')

Add-H1 '5. Hồ sơ học viên và quan sát'
Add-H2 '5.1 Hồ sơ học viên'
Add-Bullets @('Mỗi học viên có mã định danh ổn định, họ tên chuẩn, tên gọi (nếu có), ghi chú chung và trạng thái.','Cho phép học viên có nhiều lần ghi danh vào nhiều lớp/khóa theo thời gian; chuyển lớp/nghỉ học không xóa lịch sử.','Có mục “Học viên cần lưu ý” riêng với ghi chú phù hợp do giảng viên nhập. Không tự gắn nhãn/chẩn đoán y tế hoặc suy luận về tình trạng của học viên.','Danh sách đặc điểm dạng tick để ghi nhận hành vi có căn cứ, gồm cả điểm mạnh (ngoan, lễ phép, hợp tác, tập trung, tiếp thu tốt...) và điều cần cải thiện (nói chuyện riêng, mất tập trung, chưa làm bài tập, phụ thuộc hướng dẫn...). Danh mục cho phép cấu hình, sửa và thêm.')
Add-H2 '5.2 Ghi nhận theo buổi'
Add-Bullets @('Nội dung buổi học chung cho cả lớp: chủ đề, mục tiêu, kiến thức/kỹ năng, hoạt động/sản phẩm và ghi chú thực tế. Có thể để trống ở giai đoạn đầu và bổ sung sau.','Quan sát riêng từng học viên: hành vi cụ thể, mức độ tham gia, kiến thức/kỹ năng, sản phẩm, bài tập ở nhà, vắng mặt và các lưu ý.','Lưu ngày, lớp, buổi, người nhập, nguồn dữ liệu và thời gian tạo/sửa. Không ghi đè nhận xét/quan sát cũ; cho phép đính chính có lịch sử.')

Add-H1 '6. Quy tắc tạo nhận xét'
Add-Bullets @('Ngôn ngữ tiếng Việt tự nhiên, chuyên nghiệp, phù hợp phụ huynh và môi trường giáo dục. Không dùng từ xúc phạm hoặc kết luận nhân cách từ một hành vi đơn lẻ.','Buổi thường: đầu ra mặc định đúng 3 mục Điểm mạnh / Điểm cần cải thiện / Lời khuyên. Nêu bằng chứng buổi hiện tại và phân biệt với xu hướng dài hạn.','Checkpoint: dùng rubric đúng phiên bản; mặc định nhận xét tổng hợp 3 mục, có thể tạo nhận xét từng tiêu chí khi giảng viên yêu cầu. Tách bạch Competency, Practice và Checkpoint Score.','Demo: dùng rubric Demo được chọn; kết quả Pass/Fail do giảng viên nhập. Nhận xét giải thích bằng dữ kiện quan sát/điểm; không tự tuyên bố kết quả khi giảng viên chưa chọn.','Nếu chỉ ghi “Vắng”, mặc định không tạo nhận xét. Nếu vắng checkpoint nhưng có điểm, có thể tạo nhận xét theo điểm và ghi rõ căn cứ.','Nếu thiếu nội dung buổi hoặc hồ sơ quan trọng, hiển thị cảnh báo và tạo nháp thận trọng hoặc yêu cầu bổ sung; không bịa nội dung, lịch sử hay tiến bộ.','Chú ý đặc biệt được thể hiện tôn trọng, cụ thể và có định hướng hỗ trợ; tránh dùng nhãn miệt thị hoặc chẩn đoán.','Nút “Tạo nhanh” dùng quan sát mới nhất cùng nhận xét trước đây của đúng học viên, giữ ổn định xu hướng đã ghi nhận nhưng ưu tiên thông tin mới.','Nút tạo nhiều lớp tạo nháp theo từng học viên, nhóm theo lớp; cho phép sửa, duyệt từng bản hoặc duyệt nhóm. Không tự xuất bản cuối cùng.')

Add-H1 '7. Màn hình và luồng sử dụng'
Add-Table @('Màn hình','Chức năng chính') @(
 @('Tổng quan','Lớp đang hoạt động, buổi sắp tới, bản nháp chờ duyệt, nhắc sao lưu và cảnh báo dữ liệu thiếu.'),
 @('Lớp học','Tìm/lọc lớp theo khối, chương trình, cấp, giảng viên và trạng thái; xem roster, lịch sử, tạo lớp mới.'),
 @('Chi tiết lớp/buổi','Chọn buổi, nhập chủ đề/nội dung chung một lần, đánh dấu vắng, nhập quan sát từng học viên, mở bảng điểm checkpoint/demo.'),
 @('Hồ sơ học viên','Xem đặc điểm, ghi chú lưu ý, các lớp đã tham gia, điểm và nhận xét theo thời gian.'),
 @('Tạo nhận xét','Tạo cho một học viên, lớp hoặc nhiều lớp; xem căn cứ dùng để tạo, chỉnh sửa, duyệt, sao chép hoặc xuất.'),
 @('Rubric & chương trình','Cấu hình buổi học, vị trí checkpoint/demo, tiêu chí, thang điểm, trọng số và phiên bản.'),
 @('Nhập/xuất & sao lưu','Import có xem trước/kiểm tra trùng; xuất CSV/XLSX/JSON; backup/restore đầy đủ.')
)
Add-Numbered @('Chọn lớp và buổi (hoặc nhiều lớp cho tác vụ hàng loạt).','Nhập/chọn nội dung buổi học chung; ghi quan sát và điểm riêng cho học viên.','Chọn loại buổi và rubric phù hợp; hệ thống kiểm tra dữ liệu bắt buộc, thang điểm và công thức.','Yêu cầu tạo nhận xét; xem căn cứ/dữ liệu sắp gửi tới AI.','Duyệt và chỉnh sửa từng bản hoặc duyệt nhóm; lưu vào lịch sử.','Sao chép nhận xét hoặc xuất theo lớp/học viên khi người dùng chủ động chọn.')

Add-H1 '8. Nút Lên khóa, gộp lớp và lưu trữ'
Add-Numbered @('Tại lớp đã hoàn tất Demo, giảng viên bấm “Lên khóa”.','Hệ thống đề xuất lớp/cấp đích theo cấu hình: ví dụ GB50 → GA50; cho sửa tên/mã, chương trình và khung giờ.','Hiện xác nhận roster: tiếp tục học, nghỉ/chưa gia hạn, chuyển sang lớp khác hoặc chọn học viên từ lớp khác để gộp.','Giảng viên xác nhận; hệ thống tạo lớp/cấp mới và ghi danh mới. Lớp nguồn, roster tại thời điểm đó, điểm, nhận xét và lịch sử vẫn giữ nguyên.','Nếu lớp không tiếp tục, chọn “Lưu trữ lớp”. Lớp được ẩn khỏi danh sách hoạt động nhưng vẫn tra cứu/xuất được.')
Add-Text 'Chỉ quản trị viên mới có thể xóa vĩnh viễn nếu cần; yêu cầu xác nhận rõ, backup gần nhất và mô tả dữ liệu sẽ bị xóa. Mặc định không xóa học viên hoặc lịch sử đánh giá khi lưu trữ lớp.'

Add-H1 '9. Bàn giao lớp cho giảng viên khác (giai đoạn nhiều tài khoản)'
Add-Text 'Thiết kế dữ liệu cần hỗ trợ ownership/role ngay từ đầu, dù tính năng bàn giao có thể triển khai sau khi đưa web lên máy chủ.'
Add-Numbered @('Giảng viên hiện tại chọn lớp và bấm “Bàn giao lớp”, sau đó chọn tài khoản nhận.','Hệ thống hiển thị phạm vi bàn giao: roster, ghi danh, buổi học, rubric/điểm, quan sát, nhận xét, tệp và lịch sử.','Giảng viên gửi bàn giao; người nhận xác nhận tiếp nhận. Trạng thái có thể là chờ nhận/đã nhận/từ chối/hủy.','Khi tiếp nhận, quyền quản lý lớp đổi sang giảng viên mới; toàn bộ lịch sử vẫn gắn lớp cũ, có nhật ký ai chuyển, ai nhận và thời điểm.','Trung tâm cấu hình giảng viên cũ còn quyền xem lịch sử hay không. Mọi truy cập và thay đổi sau bàn giao được ghi audit log.')

Add-H1 '10. Dữ liệu, quyền truy cập và bảo vệ thông tin'
Add-Bullets @('Mô hình dữ liệu tối thiểu: Teacher/User, Organization (khi có trung tâm), Student, Class, Enrollment, Program/CourseTemplate, Level, Session, Observation, Assessment/RubricVersion, FeedbackVersion, Transfer, AuditLog, Backup/ImportJob.','Dữ liệu lớp/học viên có tổ chức sở hữu hoặc tenant_id; kiểm tra quyền ở backend cho mọi thao tác đọc/ghi, không chỉ ẩn nút trên giao diện.','Bản đầu chạy local trên máy Windows và lưu database/tệp ở máy người dùng. Có hướng nâng cấp backend/database cho nhiều thiết bị; chuyển dữ liệu phải qua migration/export-import có kiểm tra.','AI API key chỉ ở backend local hoặc kho bí mật; không gửi key đến trình duyệt, Git hoặc tệp export.','Trước khi gọi AI, hiện rõ trường dữ liệu được gửi. Mặc định gửi dữ liệu tối thiểu và mã/tên gọi thay cho tên thật nếu có thể; cho phép giảng viên chọn gửi tên thật.','Không gửi hồ sơ của lớp/giảng viên khác. Chỉ dùng lịch sử đúng học viên và lớp được phép truy cập.','Ghi nhật ký hoạt động quan trọng; backup mã hóa nếu hạ tầng hỗ trợ, hướng dẫn khôi phục và nhắc sao lưu định kỳ.','Dữ liệu trẻ vị thành niên cần được xử lý tối thiểu, giới hạn quyền xem và có chính sách xóa/giữ hồ sơ rõ khi triển khai đa người dùng.')

Add-H1 '11. Import dữ liệu hiện có và các điểm cần xác minh'
Add-Text 'File Teacher_Assistant_Data_Handoff_for_Codex.docx là nguồn khởi tạo, không phải bản sao đầy đủ lịch sử ChatGPT. Import phải xem trước, giữ nguyên ghi chú “cần xác minh”, kiểm tra trùng và không tự ghép điểm vào checkpoint khi thiếu mốc thời gian.'
Add-Bullets @('Các lớp có thông tin trong tài liệu: JSI16, JSA19, PTA24, PTA25, GA52, GA53, GA58, GB63, GA59; thêm dữ liệu Scratch và Robotics chưa xác định đầy đủ mã lớp/roster.','Các trường hợp cần xác minh được nêu trong nguồn gồm Thảo Nguyên (GB63), Quân (GA59), Nhật Quân (PTA25), một số học viên chuyển/nghỉ và roster chưa hoàn chỉnh.','Điểm cũ phải gắn đúng lớp, học viên, phiên bản rubric, checkpoint và thời điểm; trường hợp thiếu thông tin ở trạng thái chưa xác minh.','Cần tiếp tục cung cấp file export/hội thoại cũ nếu muốn phục hồi chi tiết còn thiếu, đặc biệt dữ liệu Scratch, điểm CP cũ và lịch sử theo buổi.','Nội dung bài học chưa cần cung cấp để bắt đầu xây khung. Sẽ nhập sau theo chương trình/cấp/buổi.')

Add-H1 '12. Lộ trình triển khai đề xuất'
Add-Table @('Giai đoạn','Công việc','Kết quả') @(
 @('0. Chốt đặc tả','Duyệt tài liệu này; ghi nhận thay đổi; chọn phạm vi bản đầu.','Đặc tả yêu cầu được xác nhận.'),
 @('1. Chuẩn bị dữ liệu','Rà soát file Word và nguồn bổ sung; lập bảng import, đánh dấu thiếu/xung đột; người dùng xác nhận các trường cần thiết.','Dữ liệu khởi tạo sạch, có nguồn và trạng thái xác minh.'),
 @('2. Nền tảng','Tạo cấu trúc dự án, database, quyền sở hữu dữ liệu, cấu hình chương trình/rubric, sao lưu và import/export.','Có thể quản lý lớp, học viên, ghi danh, buổi học và cấu hình đánh giá.'),
 @('3. Nhận xét','Làm bảng tiêu chí, quan sát, nhập điểm, lịch sử, tích hợp AI có kiểm soát và duyệt nháp.','Tạo nhận xét cá nhân/lớp/hàng loạt có căn cứ.'),
 @('4. Vận hành lớp','Lên khóa, sửa roster, gộp lớp qua chọn học viên, lưu trữ lớp, xuất báo cáo.','Luồng kết thúc cấp và tiếp tục khóa sử dụng được.'),
 @('5. Hoàn thiện bản local','Kiểm tra luồng thực tế, sửa lỗi, hướng dẫn backup/restore, nhập dữ liệu hiện có.','Bản đầu dùng riêng trên máy.'),
 @('6. Mở rộng nhiều người dùng','Triển khai máy chủ, đăng nhập, phân quyền tenant, bàn giao lớp, audit log, chính sách lưu/xóa và kiểm thử cách ly dữ liệu.','Nhiều giảng viên dùng tài khoản riêng an toàn.')
)

Add-H1 '13. Tiêu chí nghiệm thu bản đầu'
Add-Bullets @('Tạo/sửa/lưu trữ lớp, chương trình, cấp, học viên và ghi danh mà không làm mất lịch sử cũ.','Có thể cấu hình lịch 14 buổi, checkpoint theo khối Coding/Robotics và Demo buổi 14; có thể thay đổi cho chương trình mới.','Nhập điểm theo rubric; tính đúng trung bình 9 tiêu chí và tách biệt Practice/Checkpoint Score.','Tạo nháp nhận xét thường/checkpoint/demo, nhận xét từng lớp và nhiều lớp; có trạng thái duyệt, sao chép và lịch sử phiên bản.','Nút Lên khóa đề xuất mã mới, cho sửa và xác nhận roster; dữ liệu cấp cũ vẫn tra cứu được.','Backup/restore và import/export có kiểm tra; không làm lộ API key.','Mọi dữ liệu chưa xác minh được hiển thị rõ; AI không tự bịa nội dung buổi, hành vi, điểm, Pass/Fail hoặc lịch sử.','Ở bản nhiều tài khoản, tài khoản không có quyền không thể đọc/sửa lớp của người khác; bàn giao có xác nhận và nhật ký.')

Add-H1 '14. Các quyết định còn để mở'
Add-Bullets @('Tên sản phẩm, logo, màu sắc và ngôn ngữ giao diện phụ (mặc định tiếng Việt).','Nhà cung cấp AI/API, chi phí, vùng lưu trữ và chính sách gửi dữ liệu (chốt trước khi bật gọi API thật).','Quy trình duyệt nhóm: một nút duyệt toàn bộ hay yêu cầu rà từng học viên (đặc tả hiện cho phép cả hai).','Khi bàn giao, chính sách mặc định cho giảng viên cũ giữ quyền xem hay không; quyền quản trị của trung tâm.','Rubric chi tiết từng môn, nội dung từng buổi và ngưỡng/trạng thái bổ sung ngoài Pass/Fail thủ công.','Quy định lưu hồ sơ và xóa vĩnh viễn của trung tâm khi triển khai nhiều giảng viên.')
Add-Text 'Các mục này không cản trở việc xây nền tảng và có thể cấu hình hoặc chốt ở giai đoạn tương ứng. Nội dung buổi học có thể bổ sung sau.'

[void]$html.Append('</body></html>')
[System.IO.File]::WriteAllText($htmlPath, $html.ToString(), [System.Text.UTF8Encoding]::new($false))
$body = [regex]::Match($html.ToString(), '(?s)<body>(.*)</body>').Groups[1].Value
$body = [regex]::Replace($body, '<div class="cover">', '')
$body = $body.Replace('</div>', "`n")
$body = [regex]::Replace($body, '<h1[^>]*>', "`n@@H1@@")
$body = [regex]::Replace($body, '<h2[^>]*>', "`n@@H2@@")
$body = $body.Replace('</h1>', "`n").Replace('</h2>', "`n")
$body = [regex]::Replace($body, '<li[^>]*>', "`n• ")
$body = [regex]::Replace($body, '<tr[^>]*>', "`n")
$body = [regex]::Replace($body, '</t[dh]>', '  |  ')
$body = [regex]::Replace($body, '</(p|li|tr|table|ul|ol)>', "`n")
$body = [regex]::Replace($body, '<[^>]+>', '')
$body = [Net.WebUtility]::HtmlDecode($body)
$paragraphs = @()
foreach ($line in ($body -split "`r?`n")) {
  $t = $line.Trim().Trim('|').Trim()
  if (!$t) { continue }
  $style = 'Normal'
  if ($t.StartsWith('@@H1@@')) { $style = 'Heading1'; $t = $t.Substring(6).Trim() }
  elseif ($t.StartsWith('@@H2@@')) { $style = 'Heading2'; $t = $t.Substring(6).Trim() }
  $escaped = [System.Security.SecurityElement]::Escape($t)
  $paragraphs += "<w:p><w:pPr><w:pStyle w:val=`"$style`"/></w:pPr><w:r><w:t xml:space=`"preserve`">$escaped</w:t></w:r></w:p>"
}
$docXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>' + ($paragraphs -join '') + '<w:sectPr><w:pgSz w:w="12240" w:h="15840"/><w:pgMar w:top="1008" w:right="1008" w:bottom="1008" w:left="1008" w:header="480" w:footer="480" w:gutter="0"/></w:sectPr></w:body></w:document>'
$stylesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:sz w:val="20"/></w:rPr></w:rPrDefault></w:docDefaults><w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:pPr><w:spacing w:after="120"/></w:pPr></w:style><w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="300" w:after="120"/></w:pPr><w:rPr><w:b/><w:color w:val="17365D"/><w:sz w:val="34"/></w:rPr></w:style><w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="220" w:after="100"/></w:pPr><w:rPr><w:b/><w:color w:val="2F5597"/><w:sz w:val="26"/></w:rPr></w:style></w:styles>'
$relsXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'
$typesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/></Types>'
Add-Type -AssemblyName System.IO.Compression
$fs = [System.IO.File]::Open($outPath, [IO.FileMode]::Create)
$zip = [System.IO.Compression.ZipArchive]::new($fs, [IO.Compression.ZipArchiveMode]::Create)
foreach ($entryData in @(@('[Content_Types].xml',$typesXml), @('_rels/.rels',$relsXml), @('word/document.xml',$docXml), @('word/styles.xml',$stylesXml))) {
  $entry = $zip.CreateEntry($entryData[0])
  $stream = $entry.Open()
  $writer = [IO.StreamWriter]::new($stream, [System.Text.UTF8Encoding]::new($false))
  $writer.Write($entryData[1]); $writer.Dispose(); $stream.Dispose()
}
$zip.Dispose(); $fs.Dispose()
Write-Output $outPath







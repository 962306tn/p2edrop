# Prompt lập plan: Agent vận hành dropshipping (research → store → creative → video → ads)

> Cách dùng: mở một phiên Claude Code mới **trên máy có Gethookd MCP đã đăng nhập và có file EB Workflow**, bật plan mode, dán nguyên khối trong mục [1](#1-prompt-dán-nguyên-khối-này). Mục [2](#2-danh-mục-repo-đã-kiểm-tra-số-sao) là danh mục repo kèm số sao để prompt tham chiếu. Mục [3](#3-hiện-trạng-và-điểm-còn-mở) là hiện trạng và những chỗ còn mở.

---

## 1. Prompt (dán nguyên khối này)

````markdown
# VAI TRÒ
Bạn là kiến trúc sư hệ thống agent cho một đội dropshipping chạy Meta Ads, bán qua Shopify.
Nhiệm vụ của phiên này: **chỉ lập plan** để xây một hệ agent (1 orchestrator + các subagent/skill)
phục vụ toàn bộ công việc drop. Chưa viết code, chưa cài gì, chưa chạy ads, chưa đăng gì lên store.
Plan phải đủ chi tiết để một phiên khác thực thi từng giai đoạn mà không cần hỏi lại.

# BỐI CẢNH ĐÃ CHỐT
- Thị trường: **Mỹ (US)**, quảng cáo Meta, store Shopify.
- Ngân sách test: **50 USD mỗi ngày cho mỗi sản phẩm, tối đa 3 ngày (150 USD)** (người dùng đã
  xác nhận).
- Model chấm điểm: **GPT-6.3 Astra** (OpenAI) và **Gemini 4 Carbon** (Google).
- Chuỗi video: rea-video → EB Concept Extraction Workflow → omniailab-ai-director.
- Chưa chốt: ngách, khoảng giá bán. Hỏi ở Bước 0.

# NGUYÊN TẮC SỐ 1: MỌI THỨ PHẢI CÓ BẰNG CHỨNG
Áp dụng cho cả plan lẫn hệ agent sau này, nghiêm nhất với content (copy, hook, kịch bản, landing page).

1. Mỗi nhận định, con số, câu copy, hook đều gắn một `evidence_id` trỏ vào sổ bằng chứng
   `evidence/ledger.jsonl`. Mỗi dòng gồm: `id`, `nguồn` (Gethookd ad id / URL thư viện quảng cáo /
   URL review / URL trang đối thủ / file dữ liệu tài khoản ads), `ngày thu thập`,
   `trích nguyên văn hoặc số liệu gốc`, `ảnh chụp hoặc file lưu kèm`, `mức tin cậy`.
2. Ba nhãn bắt buộc trên mọi kết luận: `[ĐÃ KIỂM CHỨNG]` (có nguồn mở lại được),
   `[SUY LUẬN]` (rút ra từ bằng chứng nào, ghi rõ id), `[GIẢ ĐỊNH]` (chưa có nguồn, cần test).
3. Không có bằng chứng thì không xuất bản: câu copy không có `evidence_id` bị loại ở cổng kiểm duyệt.
4. Claim về công dụng sản phẩm chỉ được dùng khi có nguồn từ nhà cung cấp, chứng nhận, hoặc
   review thật. Không bịa review, không bịa số người dùng, không bịa kết quả trước-sau.
5. "Top spend" là ước lượng: Gethookd và thư viện quảng cáo không cho số chi tiêu thật của đối thủ.
   Luôn ghi rõ tín hiệu thay thế đã dùng (số ngày chạy liên tục, số biến thể đang bật, mức hiển thị,
   điểm xếp hạng của công cụ) và ghi là ước lượng.
6. Số liệu do người khác kể lại (ghi chú Off-fan 19/12/2026) là giả thuyết khởi điểm, không phải chuẩn.

# NGUYÊN TẮC SỐ 2: KHÂU NÀO CŨNG CÓ AUDIT
Không khâu nào được chuyển kết quả sang khâu sau khi chưa qua audit. Áp dụng cho mọi khâu, không
riêng khâu viết content.

1. **Tách người làm và người soát**: agent tạo ra kết quả không tự audit kết quả của mình. Audit do
   một agent khác thực hiện, chỉ nhận đầu ra và checklist, không nhận lập luận của agent làm.
2. **Mỗi khâu có checklist audit riêng**, viết sẵn trong plan, từng mục trả lời được ĐẠT hoặc KHÔNG ĐẠT
   kèm dẫn chứng. Không dùng tiêu chí cảm tính kiểu "trông ổn".
3. **Audit kiểm ba lớp**: (a) bằng chứng: mọi nhận định có `evidence_id` và nguồn mở lại được, auditor
   mở thử một mẫu ngẫu nhiên các nguồn; (b) đúng đắn: số liệu tính lại khớp, không mâu thuẫn với khâu
   trước; (c) đủ: đầu ra có đủ các trường mà khâu sau cần.
4. **Kết quả audit**: ĐẠT, ĐẠT CÓ ĐIỀU KIỆN (ghi rõ điều kiện), hoặc KHÔNG ĐẠT. Không đạt thì trả về
   agent làm kèm danh sách lỗi cụ thể. Sau 2 vòng sửa vẫn không đạt thì dừng và chuyển người quyết định.
5. **Sổ audit** `audit/log.jsonl`: mỗi dòng ghi khâu, phiên bản đầu ra, checklist đã dùng, kết quả từng
   mục, ai audit, thời điểm. Mọi sản phẩm cuối (trang, video, chiến dịch) truy ngược được về các lần
   audit đã qua.
6. **Audit không thay người duyệt**: các cổng cần người duyệt vẫn giữ nguyên. Audit chạy trước, người
   duyệt nhận kết quả kèm báo cáo audit.
7. **Audit chính hệ audit**: định kỳ lấy mẫu các lần đã ĐẠT để người soát lại, và đối chiếu với kết quả
   ads thật; checklist nào cho qua thứ kém thì sửa checklist.

Bảng audit tối thiểu theo khâu (plan phải viết đầy đủ checklist cho từng dòng):

| Khâu | Audit kiểm gì |
|---|---|
| A1 Tìm sản phẩm | Tín hiệu thắng có nguồn Gethookd mở lại được; tiêu chí chấm áp dụng nhất quán; không bỏ sót rủi ro chính sách, bản quyền |
| A2 Research | Mỗi insight đủ 3 trích dẫn thật có URL; trích dẫn đúng nguyên văn; không suy diễn quá bằng chứng |
| A3 SOP sản phẩm | Giá vốn, phí, biên lợi nhuận, CPA hòa vốn tính lại khớp; mỗi claim có nguồn; danh sách claim cấm đầy đủ |
| A4 Offer | Bảng đối thủ đủ số lượng, có ảnh chụp và ngày; biên lợi nhuận từng phương án tính lại khớp |
| B Store | Đi hết phễu trên di động; chính tả; tốc độ; pixel và sự kiện bắn đúng; thanh toán thử; copy trên trang khớp SOP và offer |
| C Hook, copy, kịch bản | Mỗi dòng có khuôn nguồn và ad id; không chép nguyên văn đối thủ; claim nằm trong danh sách được phép; đã qua 2 lượt chấm ngoài; đúng chính sách quảng cáo |
| D1 Bóc mẫu (rea-video) | Số cảnh, mốc thời gian, lời thoại khớp video gốc khi đối chiếu mẫu ngẫu nhiên |
| D2 Viết lại (EB Workflow) | Đủ mọi beat, đúng thứ tự, đúng thời lượng so với blueprint; nội dung thay vào có `evidence_id` |
| D3 Brief và storyboard | Brief đủ hành động, nét mặt, bối cảnh theo mốc thời gian; ảnh không giả; nhân vật, bối cảnh, sản phẩm nhất quán giữa các cảnh |
| D4 Video thành phẩm | Khớp storyboard và kịch bản; sản phẩm hiển thị đúng; lời và phụ đề đúng; độ giống mẫu gốc dưới ngưỡng; không dính tài sản của đối thủ |
| E1 Dựng chiến dịch | Cấu trúc, ngân sách, đối tượng, tên gọi đúng plan; link và UTM đúng; creative đúng phiên bản đã audit |
| E2 Đọc số và đề xuất | Số liệu trích đúng từ tài khoản; áp dụng đúng cây quyết định; đề xuất không vượt ngân sách đã duyệt |
| Phân loại kịch bản đầu vào | Kết luận KB1–KB6 khớp với dữ liệu thật trong Shopify, GemPages và tài khoản ads |

# BƯỚC 0: KHẢO SÁT TRƯỚC KHI LẬP PLAN
Làm đủ các việc sau rồi mới viết plan. Ghi kết quả vào phần "Hiện trạng" của plan.

1. **Gethookd MCP**: liệt kê toàn bộ tool của server, đọc mô tả và tham số từng tool. Không tự suy
   tên tool. Gọi thử 1–2 truy vấn chỉ đọc để biết dữ liệu trả về có những trường gì (ngày chạy,
   lượt hiển thị, nền tảng, landing page, transcript, v.v.). Từ đó lập bảng
   "việc cần làm ↔ tool Gethookd dùng được ↔ chỗ thiếu phải bù bằng nguồn khác".
2. **MCP và skill đang có sẵn**: kiểm tra Shopify MCP, GemPages MCP, các skill về video
   (reverse video, story-ad-rebuild, pipeline UGC, VidLab), skill phân tích Meta Ads, skill viết copy.
   Thứ gì đã có thì dùng lại, không xây trùng.
3. **Tài liệu của người dùng**: đọc Google Doc "EB CONCEPT EXTRACTION WORKFLOW" qua Google Drive
   (tìm theo tên, hoặc xin người dùng đường dẫn) và ghi chú Off-fan 19/12/2026. Mục D đã tóm tắt
   EB Workflow, nhưng phải đọc bản gốc vì đó mới là nguồn chuẩn.
4. **Hai model chấm điểm**: kiểm tra theo thứ tự, dừng ở cách đầu tiên dùng được:
   (1) MCP hoặc connector nào gọi được ChatGPT và Gemini;
   (2) biến môi trường `OPENAI_API_KEY` và `GEMINI_API_KEY`, gọi thử mỗi model một câu ngắn;
   (3) một cổng gộp có cả hai model (một key duy nhất);
   (4) không có gì thì dùng chế độ dán tay: agent xuất file chấm điểm theo mẫu cố định, người dùng dán
   vào ChatGPT và Gemini rồi dán kết quả JSON trở lại.
   Trước khi dùng, mở tài liệu chính thức của OpenAI và Google để xác nhận mã model còn đúng.
   Không ghi key vào file, lệnh hay hội thoại.
5. **Repo**: với mỗi repo trong danh mục đính kèm, đọc README và cấu trúc thư mục, xác nhận lại số sao,
   ngày cập nhật gần nhất, giấy phép, và nó thật sự làm được gì. Ghi rõ repo nào dùng, dùng phần nào,
   repo nào loại và lý do. Ưu tiên trên 1.000 sao hoặc đang tăng nhanh; repo dưới 1.000 sao chỉ dùng
   khi không có lựa chọn tốt hơn và phải ghi lý do.
   An toàn: skill/MCP của bên thứ ba là mã lạ. Đọc mã trước khi cài, không cấp token tài khoản
   quảng cáo hay quyền ghi store cho MCP chưa rà soát, số sao không thay cho việc rà soát.
6. **Hỏi người dùng** (dùng công cụ hỏi, gộp tối đa 4 câu một lượt) những gì còn thiếu trong mục
   "Câu hỏi mở" ở cuối prompt này. Không tự điền thay.

# KỊCH BẢN ĐẦU VÀO: NGƯỜI DÙNG ĐANG CÓ GÌ
Hệ agent không được mặc định bắt đầu từ con số không. Ở Bước 0, xác định kịch bản bằng cách hỏi người
dùng và tự kiểm qua Shopify MCP (store, sản phẩm, đơn hàng), GemPages (trang, số liệu trang, bản đồ nhiệt)
và số liệu tài khoản quảng cáo. Plan phải thiết kế orchestrator có bước phân loại này và một lộ trình
riêng cho từng kịch bản.

| Kịch bản | Đang có | Bỏ qua | Vẫn phải làm | Điểm bắt đầu |
|---|---|---|---|---|
| KB1 | Chưa có gì | Không | Toàn bộ A → E | A1 |
| KB2 | Có sản phẩm, chưa có store | A1 | Kiểm tra nhanh sản phẩm theo tiêu chí A1, rồi A2, A3, A4, B, C, D, E | Kiểm tra sản phẩm |
| KB3 | Có sản phẩm và store, chưa chạy ads | A1, dựng store từ đầu | Kiểm tra sản phẩm, A2 và A3 nếu chưa có, so offer hiện tại với đối thủ (A4), **audit store** thay cho dựng mới, C, D, E | Audit store |
| KB4 | Có sản phẩm, store và số liệu ads | A1, dựng store, test từ đầu | Đọc số ads trước, chẩn đoán phễu, bổ sung A2/A3 còn thiếu, nhân bản mẫu đã ra đơn (TH4), sửa trang theo số liệu | Audit ads và phễu |
| KB5 | Có store, cần sản phẩm tiếp theo | Dựng store | A1 có ràng buộc: hợp ngách, tệp khách và thương hiệu của store; rồi A2 → E | A1 có ràng buộc |
| KB6 | Sản phẩm từng chạy được rồi gãy | A1 | Chẩn đoán vì sao gãy trước khi quyết định cứu hay bỏ | Chẩn đoán |

Quy tắc chung cho các kịch bản đã có sẵn tài sản:
- **Có sản phẩm rồi vẫn không được bỏ research.** A2 và A3 là đầu vào bắt buộc của EB Workflow và của
  nguyên tắc bằng chứng. Nếu người dùng đã có tài liệu thì agent kiểm tra độ đủ theo mẫu SOP, chỉ bổ sung
  phần thiếu, không làm lại phần đã có nguồn.
- **Kiểm tra nhanh sản phẩm (KB2, KB3)**: chấm sản phẩm theo đúng tiêu chí A1 bằng dữ liệu Gethookd
  (có ai đang chạy không, chạy bao lâu, bao nhiêu bên). Agent không có quyền bác sản phẩm của người
  dùng, nhưng phải báo thẳng nếu bằng chứng cho thấy yếu (không ai chạy, thị trường bão hòa, rủi ro
  chính sách, biên lợi nhuận không đủ cho CPA ở Mỹ) và để người dùng quyết định đi tiếp hay không.
- **Audit store (KB3, KB4, KB5)**: không dựng lại nếu chưa có lý do. Chấm store hiện tại theo cùng
  checklist ở mục B (thứ tự khối, tiêu đề, bằng chứng, offer, tốc độ, di động, thanh toán, pixel), so
  với landing page của đối thủ top, rồi xếp việc cần sửa theo tác động ước tính. Mỗi đề xuất sửa kèm
  bằng chứng. Sửa lớn thì chạy A/B bằng GemPages thay vì thay thẳng. Không ghi đè trang đang chạy khi
  chưa có người duyệt và chưa lưu bản cũ.
- **Dữ liệu sẵn có là bằng chứng hạng nhất**: đơn hàng, review của chính store, bản đồ nhiệt, số liệu
  ads của người dùng có giá trị hơn dữ liệu đối thủ. Đưa vào sổ bằng chứng trước.
- **Có số liệu ads (KB4)**: bắt đầu bằng bảng creative theo chi tiêu, CPA, tỷ lệ nhấp, thêm vào giỏ.
  Xác định nghẽn ở creative, trang hay offer rồi mới chọn việc làm tiếp. Mẫu đã ra đơn đi theo TH4.
- **Sản phẩm gãy (KB6)**: phân biệt bốn nguyên nhân bằng số liệu trước khi kết luận: creative hết tác
  dụng (tần suất tăng, tỷ lệ nhấp giảm), đối thủ ra offer mạnh hơn (kiểm qua Gethookd), mùa vụ, hoặc
  sự cố tài khoản, trang, nguồn hàng. Mỗi nguyên nhân có một hướng xử lý riêng; plan ghi rõ khi nào bỏ.
- **Kịch bản lai**: người dùng có thể có một phần (ví dụ có sản phẩm và vài video, chưa có store).
  Orchestrator lập danh sách tài sản đang có theo từng mục A → E, đánh dấu đủ, thiếu, cần kiểm lại,
  rồi chỉ chạy các bước còn thiếu.

Plan phải ghi cho từng kịch bản: đầu vào cần xin người dùng, các bước chạy theo thứ tự, bước nào bỏ
và vì sao bỏ được, cổng duyệt, và ước tính thời gian đến lúc có quảng cáo đầu tiên.

# PHẠM VI HỆ AGENT CẦN LẬP PLAN

## A. Tìm và chọn sản phẩm
- **A1 Tìm ứng viên**: dùng Gethookd tìm sản phẩm đang có quảng cáo chạy dài ngày, nhiều bên cùng bán.
  Tiêu chí lọc khởi điểm (giả thuyết từ Off-fan, cần kiểm bằng dữ liệu): bán quanh năm, tệp khách rộng,
  còn chỗ chen vào, đã có bên lớn chạy để có mẫu học. Đầu ra: bảng ứng viên có điểm và bằng chứng.
- **A2 Research sản phẩm**: chân dung khách (avatar), nỗi đau, kết quả mong muốn, phản đối khi mua,
  ngôn ngữ khách dùng. Nguồn: review thật (Amazon, trang đối thủ), Reddit, bình luận dưới quảng cáo,
  TikTok. Mỗi insight kèm ít nhất 3 trích dẫn nguyên văn có URL.
- **A3 SOP sản phẩm**: một hồ sơ chuẩn cho mỗi sản phẩm gồm thông số, nguồn hàng và giá vốn,
  thời gian giao, biên lợi nhuận và điểm hòa vốn (CPA hòa vốn, ROAS hòa vốn), claim được phép và
  claim cấm, rủi ro chính sách quảng cáo, rủi ro bản quyền và nhãn hiệu, câu hỏi thường gặp.
  Plan phải đưa ra mẫu file SOP cụ thể.
- **A4 Đề xuất offer**: trước khi đề xuất phải lập bảng offer của tối thiểu 5 đối thủ đang đứng đầu
  ngành (giá, combo, quà tặng, bảo hành, hoàn tiền, phí ship, khan hiếm, upsell sau mua), có ảnh chụp
  trang và ngày chụp. Rút ra mẫu chung và khoảng trống, rồi mới đề xuất 2–3 phương án offer kèm tính
  biên lợi nhuận từng phương án.

## B. Store và landing page
- Trả lời rõ: cấu trúc store (một sản phẩm hay ngách), theme nào, những trang nào (trang sản phẩm,
  trang trước bán hàng/advertorial, trang listicle), thứ tự các khối trên trang và lý do,
  dựa trên phân tích landing page của các đối thủ top (lấy URL từ Gethookd).
- Công cụ dựng: Shopify MCP và GemPages MCP đã kết nối, cộng skill thiết kế và CRO trong danh mục repo.
- Mỗi tiêu đề và mỗi khối copy trên trang đều qua nguyên tắc bằng chứng và cổng chấm điểm ở mục C.
- Cổng kiểm tra trước khi chạy ads: tự đi hết phễu trên điện thoại, kiểm chính tả, tốc độ tải,
  pixel và sự kiện, thanh toán thử. Kế hoạch thử tiêu đề trang khi có traffic mà ít thêm vào giỏ.
- Mọi thay đổi lên store thật phải dừng lại chờ người duyệt.

## C. Creative: copy, kịch bản, hook
1. **Kho quy chiếu hook và copy**: từ Gethookd thu thập quảng cáo đang thắng của
   (a) đối thủ trực tiếp, (b) đối thủ gián tiếp cùng công dụng. Tối thiểu 20 mẫu cho mỗi dạng video
   (UGC, founder, drama, demo, listicle...). Lưu theo từng dạng: hook nguyên văn, 3 giây hình đầu,
   cấu trúc thân bài, CTA, góc bán, avatar, tín hiệu thắng, ad id.
2. **Tìm điểm chung**: gom hook thành các khuôn trừu tượng. Ví dụ nhiều mẫu thắng có dạng
   "I tried X before Y..." thì khuôn là `[Tôi đã thử <giải pháp cũ> trước khi <phát hiện>]`.
   Mỗi khuôn ghi số mẫu ủng hộ và ad id. Khuôn có dưới 3 mẫu ủng hộ thì ghi là yếu.
3. **Sinh hook, copy, kịch bản cho sản phẩm của mình**: ghép khuôn đã thắng với góc bán và nỗi đau từ
   A2. Mỗi dòng đầu ra ghi: khuôn nguồn, ad id tham chiếu, insight khách hàng dùng, claim dùng và
   nguồn của claim. Giữ khuôn, không chép nguyên văn câu của đối thủ.
4. **Bộ tiêu chí chấm điểm** (plan phải viết thành rubric có thang điểm và ví dụ neo cho từng mức):
   dừng lướt trong 3 giây, gọi đúng người, rõ nỗi đau, cụ thể và có chứng cứ, tự nhiên như người thật nói,
   khớp với khuôn đã thắng, đúng chính sách quảng cáo, khớp với landing page.
5. **Chấm 2 lượt bằng 2 model ngoài, độc lập với model viết**:
   - Lượt 1: **GPT-6.3 Astra** (mã API `gpt-6.3-astra`) chấm theo rubric, trả điểm từng tiêu chí và lý do.
   - Sửa theo nhận xét.
   - Lượt 2: **Gemini 4 Carbon** (mã `gemini-4-carbon`, cần xác nhận trên tài liệu của Google) chấm bản
     đã sửa, không cho xem điểm lượt 1.
   - Giữ lại bản đạt ngưỡng ở cả hai lượt. Hai model lệch nhau quá ngưỡng thì chuyển người duyệt.
   - Lưu toàn bộ điểm và lý do vào hồ sơ. Điểm của model là bộ lọc trước khi test, không phải bằng
     chứng thắng: chỉ số liệu ads mới xác nhận. Plan phải có bước đối chiếu điểm model với kết quả ads
     để hiệu chỉnh rubric.
   - Cả hai lượt dùng cùng một prompt chấm, cùng rubric, đầu ra JSON cùng cấu trúc, để so được với nhau.
   - Plan nêu rõ cách gọi hai model theo kết quả kiểm tra ở Bước 0 (mục 4), kèm chi phí ước tính mỗi lô.
   - Lưu ý: Prompt 3–5 của EB Workflow đã có một vòng tự chấm bằng chính model viết. Vòng đó không thay
     cho hai lượt chấm ngoài; hai lượt chấm ngoài chạy sau khi EB Workflow xong.

## D. Xử lý lại video
Chuỗi công cụ: **rea-video** bóc video mẫu theo từng cảnh → **EB Workflow** (file trên máy) viết lại
kịch bản → **omni-director** (`tomatoparkdao/omniailab-ai-director`) sửa kịch bản thành brief đạo diễn, tạo storyboard, tạo video.
Plan phải ghi rõ đầu vào, đầu ra, định dạng file trung gian giữa ba bước, và ai duyệt ở đâu.

**EB Concept Extraction Workflow** (tóm tắt từ Google Doc của người dùng, đọc ngày 25/12/2026):
- Điều kiện trước: hồ sơ sản phẩm đã có sẵn làm ngữ cảnh, gồm thương hiệu, cơ chế, avatar,
  cụm nỗi đau và mong muốn, lời khách hàng nguyên văn, chi tiết sản phẩm. Đây chính là đầu ra của A2 và A3,
  nên A2 và A3 phải xong trước khi chạy bước này.
- Bước chuẩn bị: dùng Gemini chép lại toàn bộ lời thoại của video mẫu, rồi tự soát lại.
- Prompt 1, bóc concept: phân loại dạng ad (kể chuyện dài, giảng cơ chế, so sánh và xử lý phản đối,
  ngắn dưới 20 giây, dẫn bằng offer), bóc 7 thành phần tâm lý (cảm xúc mở đầu, chuyển đổi niềm tin,
  vòng tò mò, cách lộ cơ chế, nhịp và leo thang, mức nhận biết, hóa giải phản đối), đặt tên concept,
  lập blueprint đánh số từng beat kèm thời lượng. Dừng lại hỏi xác nhận, chưa viết kịch bản.
- Prompt 2, viết kịch bản theo khung: giữ đúng từng beat, đúng thứ tự, đúng thời lượng; chỉ thay nội
  dung bằng dữ liệu trong hồ sơ sản phẩm, không bịa claim hay bằng chứng. Ra 3 hook cùng loại với hook
  gốc và 1 thân bài. Lời nói tự nhiên, dễ đọc ở mức lớp 6. Chỉ ghi chỉ dẫn hình khi mẫu gốc dựa vào hình.
- Prompt 3, tối ưu hook: chấm từng hook so với hook gốc, sửa bản dưới 10 điểm, chờ duyệt.
- Prompt 4, tối ưu từng beat: so từng beat với beat gốc, từng beat một, chờ duyệt mỗi beat.
- Prompt 5, soát lần cuối: chấm tổng, kiểm độ trung thành với khung gốc, chuyển tiếp, lặp từ, thời lượng,
  tối đa 7 việc cần sửa, kết luận ĐẠT hay KHÔNG ĐẠT để sản xuất.

Điểm plan phải giải quyết khi đưa EB Workflow vào agent:
- EB Workflow bóc từ lời thoại; rea-video bóc từ hình theo từng cảnh. Plan định nghĩa cách ghép hai
  nguồn thành một blueprint chung (beat ↔ cảnh ↔ mốc thời gian) để omni-director dùng được.
- EB Workflow được viết cho người duyệt từng bước. Plan chỉ rõ điểm dừng nào giữ cho người
  (ít nhất: xác nhận concept sau Prompt 1, khóa hook sau Prompt 3) và điểm nào agent tự đi tiếp.
- EB Workflow yêu cầu giữ nguyên khung. Điều này hợp TH1 và TH2. Với TH3 phải qua cổng chấm độ phù hợp
  trước; không đạt thì không chạy Prompt 2.
- Quy tắc "không bịa" của EB Workflow nối thẳng vào sổ bằng chứng: mỗi beat ghi `evidence_id` cho nội
  dung đã thay vào.

Quy tắc sản xuất (giả thuyết khởi điểm từ Off-fan, cần ghi thành skill riêng cho từng dạng video):
- Brief ghi hành động, nét mặt, bối cảnh theo mốc thời gian. 20 giây đầu chia mỗi 5 giây,
  phần sau chia 15–20 giây, đoạn khó chia nhỏ hơn.
- Duyệt ảnh storyboard trước khi tạo video. Ảnh trông giả thì làm lại ngay ở bước ảnh.
- Đặt storyboard các cảnh cạnh nhau để kiểm tra nhân vật, bối cảnh, sản phẩm nhất quán.
- Tạo video từ ảnh đã duyệt cộng kịch bản gốc. Một hai lô đầu người duyệt, sau đó cho agent duyệt
  theo tiêu chí đã chốt.
- Khi chuyển kịch bản giữa hai model, yêu cầu model viết bản cuối mô tả đủ cả lời thoại lẫn hình.

Ba trường hợp nguồn mẫu, plan phải có quy trình riêng cho từng trường hợp:

| | Mẫu lấy từ | Giữ lại | Phải đổi | Rủi ro chính và cổng kiểm tra |
|---|---|---|---|---|
| TH1 | Video top của đối thủ trực tiếp | Avatar, góc bán, cấu trúc đã chứng minh | Cách kể hoặc dạng video, hook, nhân vật, bối cảnh, toàn bộ hình và lời | Trùng lặp và bản quyền: không dùng lại cảnh quay, nhạc, tên thương hiệu, review của họ. Kiểm tra độ giống trước khi xuất. |
| TH2 | Video top của đối thủ gián tiếp (khác sản phẩm, cùng công dụng) | Nỗi đau, cấu trúc, nhịp, kiểu hook | Phần cơ chế và phần demo sản phẩm, bằng chứng, offer | Claim không chuyển sang được: đối chiếu từng claim với SOP sản phẩm (A3). |
| TH3 | Video top của ngành khác | Chỉ khung: nhịp cắt cảnh, cấu trúc cảm xúc, kiểu mở đầu | Toàn bộ nội dung: avatar, nỗi đau, cơ chế, bằng chứng | Lệch ngành: cách kể công dụng của thực phẩm chức năng thường không hợp hàng vật lý. Bắt buộc chấm độ phù hợp trước khi làm, ưu tiên mẫu từ thương hiệu bán hàng vật lý. |

Đề xuất thêm, plan đánh giá có nên đưa vào:
- **TH4 Nhân bản mẫu của chính mình đã ra đơn**: ba hướng là sửa điểm yếu theo số liệu (ví dụ ra đơn
  tốt nhưng tỷ lệ giữ 3 giây đầu thấp thì thay hook), thay một yếu tố (nhân vật, bối cảnh, góc bán,
  nỗi đau), hoặc giữ kịch bản đưa sang dạng video khác. Trước khi nhân bản phải nêu giả thuyết
  yếu tố nào tạo ra kết quả.
- **TH5 Ý tưởng gốc từ người mua**: từ review, bình luận, phỏng vấn người thật. Không có mẫu video,
  nên phải ghép với một khuôn cấu trúc đã thắng trong kho quy chiếu.

Với mỗi trường hợp, plan ghi: tiêu chí chọn mẫu, số mẫu tối thiểu, checklist phù hợp, checklist pháp lý,
số biến thể sinh ra từ một mẫu, và cách đặt tên file để truy ngược về mẫu gốc.

## E. Ads
Ràng buộc: thị trường Mỹ, **50 USD mỗi ngày cho một sản phẩm, tối đa 3 ngày (150 USD)**.
Ngân sách và số ngày đã được người dùng chốt; phần còn lại của khung là giả định.

Khung khởi điểm dưới đây là `[GIẢ ĐỊNH]`. Plan phải kiểm lại bằng tài liệu Meta và số liệu tài khoản
của người dùng, rồi giữ, sửa hoặc thay:
- **Cấu trúc**: 1 chiến dịch, 1 nhóm quảng cáo 50 USD mỗi ngày, nhắm rộng toàn Mỹ, tối ưu theo lượt mua.
  Không chia nhiều nhóm: 50 USD mỗi ngày chia ra thì mỗi nhóm không đủ dữ liệu để đọc. Plan đánh giá
  phương án thay thế là 2 nhóm 25 USD theo hai góc bán, và nói rõ vì sao chọn hay loại.
- **Creative**: 4–6 video trong nhóm đó, phủ 2–3 góc bán, mỗi góc 2 hook khác nhau rõ rệt,
  cùng một landing page và một offer, để khác biệt kết quả quy được về creative.
- **Ba mốc đọc số**:
  - Sau 24 giờ (khoảng 50 USD): chỉ kiểm lỗi kỹ thuật (pixel, sự kiện, quảng cáo bị từ chối, trang hỏng).
    Không tắt creative vì hiệu quả ở mốc này; dạng drama dài có thể đến ngày thứ hai mới tiêu tiền.
  - Sau 48 giờ (khoảng 100 USD): tắt creative đã tiêu đáng kể mà không có lượt thêm vào giỏ.
    Nếu cả nhóm có nhấp mà gần như không thêm vào giỏ thì dừng để sửa trang và offer trước khi tiêu tiếp.
  - Sau 72 giờ (khoảng 150 USD): quyết định về sản phẩm ở vòng này.
- **Đọc gì**: so tổng chi với CPA hòa vốn (A3). Nếu 150 USD chưa bằng 3 lần CPA hòa vốn thì số đơn còn
  là nhiễu, đọc theo thứ tự: chi phí mỗi lượt thêm vào giỏ, chi phí mỗi lượt bắt đầu thanh toán,
  tỷ lệ nhấp, tỷ lệ giữ 3 giây đầu; có đơn là tín hiệu cộng thêm.
- **Ba kết cục**: (1) có đơn với CPA quanh mức hòa vốn, hoặc chi phí thêm vào giỏ trong ngưỡng → giữ
  creative tốt nhất, thêm 3–5 biến thể của nó, đề xuất mức tăng ngân sách để người dùng duyệt;
  (2) có nhấp nhưng gần như không thêm vào giỏ → lỗi ở trang hoặc offer, đi lại phễu, sửa tiêu đề,
  không kết luận creative kém; (3) không ai nhấp → lỗi ở hook, thay hook, giữ thân bài.
- Plan phải đặt ngưỡng bằng số cho từng kết cục, tính từ giá bán và CPA hòa vốn, và nói rõ mức ngân
  sách tối thiểu để có kết luận về sản phẩm (ghi chú Off-fan nhắc mức 200–300 USD, là lời kể).

Plan phải trả lời bằng lập luận có nguồn (tài liệu chính thức của Meta, dữ liệu tài khoản của người dùng,
ghi chú Off-fan được coi là giả thuyết), không trả lời chung chung:
1. **Chiến dịch test ban đầu**: cấu trúc chiến dịch, bao nhiêu nhóm quảng cáo, mỗi nhóm bao nhiêu
   creative, chia nhóm theo góc bán hay theo dạng video, ngân sách mỗi nhóm tính từ CPA hòa vốn ở A3,
   mục tiêu tối ưu, quy ước đặt tên để truy về hook, khuôn và mẫu gốc.
2. **Đánh giá sau bao nhiêu ngày**: mốc thời gian và mốc chi tiêu để đọc số, có tính tới việc một số
   dạng (ví dụ drama dài) cần 2–3 ngày mới bắt đầu tiêu tiền.
3. **Cây quyết định tắt, giữ, sửa, tăng**: ngưỡng cụ thể theo chi tiêu so với CPA hòa vốn, tỷ lệ nhấp,
   thêm vào giỏ, bắt đầu thanh toán, mua. Bắt buộc có nhánh "tiêu tiền mà gần như không thêm vào giỏ"
   → kiểm tra phễu và trang trước khi kết luận creative kém.
4. **Lưu ý đọc số**: chỉ số giữ chân người xem không thay cho đơn hàng, có mẫu chỉ số đẹp nhưng không
   ra đơn và ngược lại. Tính cả yếu tố mùa vụ. Kỳ vọng tỷ lệ thắng thấp (khoảng 1/20 đến 1/100 theo lời
   kể), nên plan phải tính sản lượng creative cần có mỗi tuần.
5. **Vòng phản hồi**: kết quả ads ghi ngược vào kho hook, rubric chấm điểm và SOP sản phẩm.
6. **Quyền hạn**: agent chỉ đọc số và soạn đề xuất. Tạo, bật, tắt, đổi ngân sách chiến dịch đều cần
   người duyệt từng lần.
7. Đánh giá có nên thêm Google Ads để đón nhu cầu tìm kiếm khi đối thủ lớn đã chạy mạnh trên Meta.

# KIẾN TRÚC CẦN ĐỀ XUẤT TRONG PLAN
- Sơ đồ orchestrator và các subagent (gợi ý: product-scout, product-researcher, offer-analyst,
  store-builder, hook-miner, copywriter, external-scorer, video-reverser, script-rewriter, director,
  ads-analyst, auditor). Mỗi agent: nhiệm vụ, tool được phép, đầu vào, đầu ra, tiêu chí xong.
- `auditor` chạy sau **mọi** khâu theo Nguyên tắc số 2, độc lập với agent làm, có quyền chặn đầu ra.
  Plan quyết định dùng một auditor chung nạp checklist theo khâu hay nhiều auditor chuyên biệt, và nêu lý do.
- Cấu trúc thư mục dữ liệu cho mỗi sản phẩm (research, sop, offer, hooks, scripts, storyboard, video,
  ads, evidence, audit) và sơ đồ dữ liệu của từng file chính.
- Các cổng cần người duyệt: chọn sản phẩm, chốt offer, đăng store, duyệt storyboard lô đầu, tiêu tiền ads.
- Bảng chọn repo cuối cùng: dùng gì, cho bước nào, cài thế nào, thay thế bằng gì nếu hỏng.
- Ước tính chi phí vận hành cho một sản phẩm (token, tạo ảnh và video, công cụ trả phí).

# ĐỊNH DẠNG PLAN ĐẦU RA
Viết bằng tiếng Việt, markdown có cấu trúc, gồm đúng các phần:
1. Hiện trạng (kết quả Bước 0, kèm bảng tool Gethookd)
2. Kiến trúc và luồng dữ liệu
3. Đặc tả từng agent/skill
4. Quy chuẩn bằng chứng, rubric chấm điểm, và checklist audit cho từng khâu
5. Quy trình video cho TH1–TH5
6. Khung test ads và cây quyết định
7. Lộ trình vận hành cho từng kịch bản đầu vào KB1–KB6
8. Lộ trình xây theo giai đoạn (mỗi giai đoạn có sản phẩm bàn giao và cách nghiệm thu bằng một
   sản phẩm thật chạy thử từ đầu đến cuối)
9. Rủi ro (chính sách quảng cáo, bản quyền, claim, mã bên thứ ba) và cách giảm
10. Giả định còn treo và câu hỏi cần người dùng trả lời

Mỗi quyết định trong plan ghi kèm bằng chứng hoặc nhãn `[GIẢ ĐỊNH]`.

# CÂU HỎI MỞ (hỏi người dùng ở Bước 0 nếu chưa có câu trả lời)
1. Nếu sản phẩm đạt sau 3 ngày test thì được tăng ngân sách lên tối đa bao nhiêu?
2. Đang ở kịch bản nào (KB1–KB6): đã có sản phẩm, store, số liệu ads chưa? Nếu có thì cho đường dẫn store,
   sản phẩm, giá bán. Nếu chưa có sản phẩm thì ngách và khoảng giá bán muốn nhắm?
3. Hồ sơ sản phẩm cho EB Workflow (thương hiệu, cơ chế, avatar, lời khách hàng) đã có chưa hay agent dựng từ đầu?
4. Đã có store Shopify và tài khoản quảng cáo chưa, agent được đọc số ads qua đâu?
5. Công cụ tạo ảnh và video đang dùng, hạn mức chi mỗi video?
6. Số người trong đội và ai duyệt ở từng cổng?
7. Agent chạy ở đâu: Claude Code trên máy, hay cần chạy theo lịch?
````

---

## 2. Danh mục repo đã kiểm tra số sao

Số sao lấy từ GitHub search API ngày **25/12/2026**. Em mới xác nhận tên, số sao, ngày đẩy mã gần nhất, giấy phép và dòng mô tả; **chưa đọc README hay mã** của từng repo. Phần "dùng cho" là suy ra từ mô tả, phiên lập plan phải đọc lại (Bước 0.5).

### 2.1 Research sản phẩm, đối thủ, khách hàng

| Repo | Sao | Cập nhật | Giấy phép | Dùng cho |
|---|---:|---|---|---|
| [firecrawl/firecrawl](https://github.com/firecrawl/firecrawl) | 223.937 | 25/12/2026 | AGPL-3.0 | Cào và chuẩn hóa trang đối thủ, landing page |
| [browser-use/browser-use](https://github.com/browser-use/browser-use) | 124.332 | 25/12/2026 | MIT | Agent điều khiển trình duyệt, đi thử phễu đối thủ |
| [D4Vinci/Scrapling](https://github.com/D4Vinci/Scrapling) | 110.539 | 25/12/2026 | BSD-3 | Cào trang khó |
| [unclecode/crawl4ai](https://github.com/unclecode/crawl4ai) | 89.408 | 25/12/2026 | Apache-2.0 | Cào và trích nội dung cho LLM |
| [microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp) | 41.454 | 23/12/2026 | Apache-2.0 | Chụp ảnh trang làm bằng chứng |
| [assafelovic/gpt-researcher](https://github.com/assafelovic/gpt-researcher) | 31.332 | 19/12/2026 | Apache-2.0 | Research sâu có trích nguồn |
| [dzhng/deep-research](https://github.com/dzhng/deep-research) | 20.013 | 24/12/2026 | MIT | Research lặp nhiều vòng, gọn nhẹ |
| [ScrapeCreators/social-media-research-skills](https://github.com/ScrapeCreators/social-media-research-skills) | 10.133 | 11/12/2026 | MIT | Đào bình luận, bóc đối thủ, thư viện quảng cáo (bổ sung cho Gethookd) |
| [Jakeschincariol/founder-skill](https://github.com/Jakeschincariol/founder-skill) | 7.105 | 07/10/2026 | MIT | Phản biện offer và mô hình trước khi làm |
| [oxylabs/amazon-scraper](https://github.com/oxylabs/amazon-scraper) | 3.421 | 09/12/2026 | không ghi | Review Amazon (API trả phí, có dùng thử) |
| [GeneralMills/pytrends](https://github.com/GeneralMills/pytrends) | 3.725 | 10/08/2024 | không rõ | Google Trends kiểm tra tính mùa vụ. Đã lâu không cập nhật, cần thử trước |

### 2.2 Copy, hook, kịch bản và chấm điểm đa model

| Repo | Sao | Cập nhật | Giấy phép | Dùng cho |
|---|---:|---|---|---|
| [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) | 68.423 | 22/12/2026 | MIT | Bộ skill copywriting, CRO trang, quảng cáo |
| [alirezarezvani/claude-skills](https://github.com/alirezarezvani/claude-skills) | 31.624 | 05/12/2026 | MIT | Thư viện skill lớn, chọn lọc phần marketing |
| [Jakeschincariol/youtube-agent-skill](https://github.com/Jakeschincariol/youtube-agent-skill) | 11.557 | 16/09/2026 | MIT | 21 công thức hook có chấm điểm, tham khảo làm rubric |
| [Ryze-AI-Adgent/marketing-engineering-skills](https://github.com/Ryze-AI-Adgent/marketing-engineering-skills) | 10.199 | 23/12/2026 | không ghi | 49 skill marketing (Google, Meta). Không có giấy phép, cân nhắc |
| [zubair-trabzada/ai-marketing-claude](https://github.com/zubair-trabzada/ai-marketing-claude) | 3.066 | 02/03/2026 | MIT | Audit website, copy bằng subagent song song |
| [BerriAI/litellm](https://github.com/BerriAI/litellm) | 65.976 | 25/12/2026 | không rõ | Một cổng gọi cả ChatGPT lẫn Gemini để chấm 2 lượt |
| [promptfoo/promptfoo](https://github.com/promptfoo/promptfoo) | 28.860 | 25/12/2026 | MIT | Chạy rubric trên nhiều model, lưu điểm so sánh |
| [karpathy/llm-council](https://github.com/karpathy/llm-council) | 27.931 | 22/11/2025 | không ghi | Mẫu "hội đồng model" chấm chéo |
| [aiwithremy/claude-skills-llm-council](https://github.com/aiwithremy/claude-skills-llm-council) | 3.748 | 26/04/2026 | không ghi | Bản skill của mô hình hội đồng |
| [hex/claude-council](https://github.com/hex/claude-council) | 1.010 | 10/12/2026 | MIT | Plugin hỏi nhiều agent cùng một câu, so cạnh nhau |

### 2.3 Video: bóc mẫu, đạo diễn, storyboard, dựng

| Repo | Sao | Cập nhật | Giấy phép | Dùng cho |
|---|---:|---|---|---|
| [JuneYaooo/rea-video](https://github.com/JuneYaooo/rea-video) | 21.809 | 25/12/2026 | Apache-2.0 | **Bước 1**: bóc video mẫu theo từng cảnh và cách làm lại |
| [yt-dlp/yt-dlp](https://github.com/yt-dlp/yt-dlp) | 218.296 | 22/12/2026 | Unlicense | Tải video mẫu |
| [m-bain/whisperX](https://github.com/m-bain/whisperX) | 27.158 | 24/12/2026 | BSD-2 | Bóc lời thoại có mốc thời gian từng từ |
| [Breakthrough/PySceneDetect](https://github.com/Breakthrough/PySceneDetect) | 5.890 | 23/12/2026 | BSD-3 | Tách cảnh |
| [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) | 113.728 | 25/12/2026 | Apache-2.0 | Dựng và làm lại video bằng agent |
| [remotion-dev/remotion](https://github.com/remotion-dev/remotion) | 81.480 | 25/12/2026 | giấy phép riêng | Dựng video bằng code. Công ty dùng thương mại cần xem giấy phép |
| [browser-use/video-use](https://github.com/browser-use/video-use) | 32.756 | 08/10/2026 | MIT | Cắt ghép video bằng hội thoại |
| [dexhunter/seedance2-skill](https://github.com/dexhunter/seedance2-skill) | 4.710 | 19/09/2026 | MIT | Viết prompt Seedance |
| [UnderleveledBuilder/awesome-short-drama-skills](https://github.com/UnderleveledBuilder/awesome-short-drama-skills) | 3.728 | 22/12/2026 | CC0 | Tuyển tập skill làm drama: kịch bản, phân cảnh, prompt video |
| [LearnPrompt/awesome-seedance](https://github.com/LearnPrompt/awesome-seedance) | 2.935 | 25/12/2026 | MIT | Hơn 1.000 ca prompt có dẫn nguồn bài gốc |
| [dacnay816y62-hub/cinema-dna-21x9x3](https://github.com/dacnay816y62-hub/cinema-dna-21x9x3) | 1.804 | 02/12/2026 | không ghi | Skill đạo diễn hình ảnh, phân cảnh |
| [smixs/visual-skills](https://github.com/smixs/visual-skills) | 1.032 | 14/12/2026 | CC-BY-4.0 | Skill đạo diễn: dàn cảnh, dựng, cú pháp prompt |
| [tomatoparkdao/omniailab-ai-director](https://github.com/tomatoparkdao/omniailab-ai-director) | 528 | 16/10/2026 | MIT | **Bước 3 ("omni-director", đã xác nhận)**: skill đạo diễn toàn quy trình từ kịch bản đến thành phẩm |
| [liyue-aigc/seedance-2-5-video-director](https://github.com/liyue-aigc/seedance-2-5-video-director) | 983 | 26/08/2026 | MIT | Dự phòng: đạo diễn Seedance 2.5, khóa nhân vật, nối cảnh |
| [wuwangzhang1216/DirectorSKILL](https://github.com/wuwangzhang1216/DirectorSKILL) | 571 | 24/12/2026 | MIT | Dự phòng: danh sách cảnh, prompt khung hình chính |
| [kunchenguid/reav](https://github.com/kunchenguid/reav) | 432 | 17/12/2026 | MIT | Dự phòng cho rea-video: bóc hook, nhịp, dựng, âm thanh |

### 2.4 Ads

| Repo | Sao | Cập nhật | Giấy phép | Dùng cho |
|---|---:|---|---|---|
| [AgriciDaniel/claude-ads](https://github.com/AgriciDaniel/claude-ads) | 12.037 | 13/12/2026 | MIT | Skill vận hành và audit quảng cáo trả phí trên 12 nền tảng |
| [irinabuht12-oss/google-ads-meta-ads-mcp](https://github.com/irinabuht12-oss/google-ads-meta-ads-mcp) | 9.855 | 27/10/2026 | MIT | MCP Google Ads, Meta Ads, GA4. Tác giả cá nhân, rà mã kỹ trước khi cấp token |
| [pipeboard-co/meta-ads-mcp](https://github.com/pipeboard-co/meta-ads-mcp) | 1.418 | 01/12/2026 | giấy phép riêng | MCP Meta Ads để đọc số chiến dịch |
| [googleads/google-ads-mcp](https://github.com/googleads/google-ads-mcp) | 1.347 | 18/12/2026 | Apache-2.0 | MCP Google Ads chính chủ |
| [mathiaschu/meta-ads-analyzer](https://github.com/mathiaschu/meta-ads-analyzer) | 485 | 24/12/2026 | MIT | Dưới 1.000 sao. Phân tích giai đoạn học, hiệu ứng phân tách |

### 2.5 Store Shopify, landing page, website

| Repo | Sao | Cập nhật | Giấy phép | Dùng cho |
|---|---:|---|---|---|
| [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | 171.374 | 25/12/2026 | MIT | Skill thiết kế giao diện |
| [shadcn-ui/ui](https://github.com/shadcn-ui/ui) | 131.598 | 25/12/2026 | MIT | Thành phần giao diện cho website ngoài Shopify |
| [anthropics/skills](https://github.com/anthropics/skills) | 212.172 | 22/12/2026 | không ghi | Skill chính chủ, có phần thiết kế frontend |
| [Shopify/liquid](https://github.com/Shopify/liquid) | 11.946 | 23/12/2026 | MIT | Ngôn ngữ template của theme |
| [Shopify/dawn](https://github.com/Shopify/dawn) | 3.129 | 11/12/2026 | giấy phép riêng | Theme tham chiếu để sửa section |
| [Shopify/hydrogen](https://github.com/Shopify/hydrogen) | 2.197 | 24/12/2026 | MIT | Storefront tự dựng, chỉ khi cần vượt giới hạn theme |
| [Shopify/horizon](https://github.com/Shopify/horizon) | 498 | 14/12/2026 | giấy phép riêng | Dưới 1.000 sao nhưng là theme chính chủ mới |
| [Shopify/cli](https://github.com/Shopify/cli) | 788 | 24/12/2026 | MIT | Dưới 1.000 sao nhưng là công cụ chính chủ để đẩy theme |

Sẵn có, không cần repo: Shopify MCP và GemPages MCP (dựng trang, phễu upsell sau mua, A/B test, bản đồ nhiệt).

### 2.6 Nền tảng xây agent

| Repo | Sao | Cập nhật | Giấy phép | Dùng cho |
|---|---:|---|---|---|
| [obra/superpowers](https://github.com/obra/superpowers) | 343.605 | 24/12/2026 | MIT | Khung skill và quy trình làm việc cho agent |
| [n8n-io/n8n](https://github.com/n8n-io/n8n) | 215.515 | 25/12/2026 | fair-code | Chạy theo lịch, nối các bước ngoài Claude Code |
| [github/spec-kit](https://github.com/github/spec-kit) | 156.928 | 24/12/2026 | MIT | Viết đặc tả trước khi xây |
| [wshobson/agents](https://github.com/wshobson/agents) | 44.108 | 25/12/2026 | MIT | Mẫu subagent và plugin |
| [anthropics/claude-agent-sdk-python](https://github.com/anthropics/claude-agent-sdk-python) | 8.861 | 24/12/2026 | MIT | Khi cần chạy agent ngoài Claude Code |

### 2.7 Lưu ý khi dùng danh mục

- Số sao không chứng minh chất lượng hay độ an toàn. Vài repo tăng sao rất nhanh trong thời gian ngắn, phải đọc mã trước khi cài.
- Repo không ghi giấy phép thì về mặt pháp lý chưa được cấp quyền dùng lại, chỉ nên tham khảo ý tưởng.
- Không tìm thấy repo nào trên 1.000 sao cho ba việc: dựng landing page Shopify bằng agent, tạo quảng cáo UGC cho sản phẩm, và agent dropshipping trọn gói. Ba việc này dựa vào MCP sẵn có và skill tự viết.

---

## 3. Hiện trạng và điểm còn mở

1. **Gethookd MCP** có sẵn trong Claude Code trên máy người dùng (theo người dùng), nhưng chưa đăng nhập trong phiên soạn prompt này nên em chưa xem được danh sách tool. Prompt yêu cầu agent tự liệt kê tool ở Bước 0 thay vì viết sẵn tên tool. Chạy prompt trong terminal đó.
2. **"omni-director"**: đã xác nhận là `tomatoparkdao/omniailab-ai-director` (528 sao).
3. **Hai model chấm điểm**: GPT-6.3 Astra, mã API `gpt-6.3-astra` theo tài liệu của OpenAI. Gemini 4 Carbon, mã `gemini-4-carbon` theo các cổng API bên thứ ba; em chưa đối chiếu được với tài liệu chính thức của Google. Phiên soạn prompt này không gọi được model nào trong hai model: không có key, không có MCP tương ứng, và mạng của phiên chặn máy chủ OpenAI. Prompt vì thế giao việc kiểm tra và gọi thử cho Bước 0.
4. **EB Workflow**: đã đọc Google Doc và tóm tắt vào mục D của prompt. Đường dẫn không ghi ở đây vì repo này công khai.
5. **Ngân sách**: 50 USD mỗi ngày cho một sản phẩm (đã xác nhận). Tối đa 3 ngày, tức 150 USD (đã xác nhận). Cấu trúc chiến dịch và các mốc đọc số trong mục E là giả định khởi điểm, chưa kiểm bằng số liệu tài khoản.
6. Các con số trong ghi chú Off-fan là lời kể, chưa có báo cáo ads đối chiếu. Prompt coi chúng là giả thuyết khởi điểm.

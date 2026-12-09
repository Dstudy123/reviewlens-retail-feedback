# ReviewLens — phân tích đánh giá bán lẻ

**Prototype portfolio BA · có tích hợp mô hình AI dự đoán sắc thái · dữ liệu minh họa**

## Mô tả ngắn cho form

Dự án giải quyết việc người quản lý cửa hàng khó sàng lọc nhiều đánh giá để nhận ra phản hồi cần xem trước. Em dùng công cụ AI hỗ trợ lập trình prototype dashboard có tìm kiếm, bộ lọc và mô hình đa ngôn ngữ dự đoán sắc thái tích cực, trung tính hoặc tiêu cực; chủ đề như giá và chất lượng hiện được gán thủ công. Bản hiện tại minh họa bằng 24 đánh giá, chưa dùng dữ liệu cửa hàng thật và chưa đánh giá độ chính xác của mô hình trên tập dữ liệu thực tế. Qua dự án, em học cách chuyển bài toán người dùng thành yêu cầu và tiêu chí chấp nhận, đồng thời xác định điều cần kiểm chứng trước khi thử nghiệm thực tế.

## Bài toán

Cửa hàng bán lẻ có nhiều đánh giá bằng văn bản nhưng khó tổng hợp nhanh khách hàng đang hài lòng ở đâu và vấn đề nào lặp lại. ReviewLens minh họa một dashboard để xem phân bố sắc thái và lọc phản hồi cần đọc kỹ.

## Chạy demo

1. Mở PowerShell tại thư mục dự án.
2. Chạy `powershell -ExecutionPolicy Bypass -File .\start-server.ps1`.
3. Mở `http://localhost:8000` trong trình duyệt.
4. Chọn **Phân tích bằng AI**. Lần đầu cần mạng để tải thư viện và mô hình; mô hình lượng tử hóa khoảng 268 MB và có thể được trình duyệt lưu bộ nhớ đệm. Giữ tab mở đến khi phân tích xong.

Trang được mở từ `localhost`; mở trực tiếp `index.html` bằng `file://` có thể khiến trình duyệt chặn tải mô-đun JavaScript.
`start-server.ps1` dùng PowerShell/.NET có sẵn để phục vụ các tệp trong thư mục dự án; không cần cài Python hoặc Node.js.

## AI đang làm gì?

- Prototype dùng `Horizon-Labs/multilingual-sentiment-small` qua Transformers.js để dự đoán một trong ba sắc thái: tích cực, trung tính hoặc tiêu cực.
- Mô hình tải từ Hugging Face và chạy suy luận trong trình duyệt trên máy người dùng; không cần API key. Cần internet lần đầu để lấy thư viện và trọng số mô hình.
- Cột “Điểm mô hình” là score do mô hình trả về, **không phải độ chính xác đã được kiểm chứng** trên dữ liệu này.
- Chủ đề như “Chất lượng”, “Giá”, “Giao hàng” vẫn là nhãn mẫu thủ công hoặc nhãn đi kèm CSV. Hiện chưa có AI phân loại chủ đề.
- 24 đánh giá mặc định và nhãn mẫu đều để minh họa luồng sản phẩm, không đại diện khách hàng thật và chưa được xác thực.

Mô hình được chọn có tệp ONNX cho Transformers.js, hỗ trợ nhiều ngôn ngữ và công bố kết quả benchmark tiếng Việt. Benchmark công khai không thay thế việc kiểm tra riêng trên đánh giá sản phẩm của dự án. Mã mô hình có giấy phép Apache-2.0; kiểm tra model card trước khi dùng hoặc phân phối lại.

## Tính năng prototype

- Dự đoán sắc thái cho các đánh giá hiện có khi người dùng bấm nút AI.
- So sánh dự đoán AI với nhãn mẫu thủ công trên từng dòng.
- Lọc theo chủ đề, sắc thái; tìm theo tên sản phẩm hoặc nội dung.
- Dashboard đếm đánh giá tích cực/tiêu cực và chủ đề cần xem theo sắc thái đang hiển thị.
- Tải CSV với các cột `product`, `topic`, `review`; cột `sentiment` tùy chọn để hiển thị nhãn tham chiếu thủ công.

## Tóm tắt BA

### Người dùng mục tiêu

Quản lý cửa hàng hoặc nhân sự phụ trách sản phẩm muốn nhận ra phản hồi cần xem trước mà không phải đọc thủ công toàn bộ đánh giá.

### User story

> Là quản lý cửa hàng, tôi muốn lọc đánh giá theo chủ đề và sắc thái để ưu tiên kiểm tra phản hồi khách hàng.

### Yêu cầu chức năng

1. Người dùng xem số lượng đánh giá và phân bố sắc thái.
2. Người dùng tìm kiếm nội dung, lọc theo chủ đề và sắc thái.
3. Người dùng xem nội dung gốc cạnh dự đoán AI và nhãn mẫu để tự kiểm tra.
4. Người dùng tải CSV có các cột tối thiểu `product`, `topic`, `review`.
5. Dashboard ghi rõ nguồn của nhãn và cho phép kiểm tra nội dung gốc.

### Tiêu chí chấp nhận cho prototype

- Khi tải CSV hợp lệ có `product`, `topic`, `review`, dashboard hiển thị đủ số dòng đọc được.
- Nếu thiếu nhãn `sentiment`, dashboard đánh dấu “Chưa có nhãn”; không tự coi các dòng đó là tích cực hay tiêu cực.
- Khi mô hình chạy xong, bảng ghi rõ dự đoán AI và nhãn minh họa ở hai cột riêng.
- Bộ lọc phải cập nhật cả bảng và số liệu theo đúng các dòng đang hiển thị.
- Khi mất mạng hoặc không tải được mô hình, dashboard báo chưa phân tích; không hiển thị dữ liệu mẫu như thể đó là dự đoán mới.

### Giả định và phạm vi

- Prototype minh họa luồng cho đánh giá dạng văn bản tiếng Việt của một cửa hàng nhỏ.
- Mỗi đánh giá được gán một sắc thái chính; thực tế một câu có thể vừa khen vừa chê.
- Chủ đề trong bản này do người nhập CSV cung cấp; kết quả đếm chủ đề chỉ đáng tin khi nhãn chủ đề được gán nhất quán.
- Chưa phỏng vấn cửa hàng hoặc kiểm tra với khách hàng thật; đây là giả định sản phẩm để trình bày và cần được xác nhận.

### Chỉ số cần đánh giá trong bước tiếp theo

- Macro-F1 hoặc độ chính xác theo từng lớp trên một tập đánh giá tiếng Việt đã được người gán nhãn kiểm tra.
- Tỷ lệ người dùng đồng ý với dự đoán; ghi nhận riêng trường hợp mỉa mai, câu pha trộn ý, viết tắt.
- Thời gian để người quản lý tìm chủ đề/loại phản hồi cần xem trong một tác vụ thử nghiệm.

Chưa đo các chỉ số này; không nên ghi kết quả hoặc mức cải thiện vào hồ sơ cho đến khi thực sự thử nghiệm.

### Giới hạn và cách giảm rủi ro

- Mô hình có thể nhầm tiếng lóng, mỉa mai, câu có cả khen lẫn chê hoặc ngữ cảnh riêng của sản phẩm.
- Nhãn mẫu thủ công hiện không phải nhãn chuẩn, vì vậy không dùng chúng để tuyên bố mô hình chính xác hay không chính xác.
- Kết quả chỉ giúp sắp xếp phản hồi để xem xét; người quản lý cần đọc lại nội dung gốc trước khi quyết định.
- Không tải lên dữ liệu có tên, số điện thoại, địa chỉ hoặc thông tin cá nhân. Prototype xử lý văn bản trong trình duyệt nhưng thư viện/mô hình vẫn được tải từ bên ngoài.

## Việc thực tế có thể làm tiếp

1. Tự chạy demo và đọc lại một số dự đoán để ghi nhận lỗi, không chọn riêng các ví dụ AI đoán đúng.
2. Tạo tập kiểm tra nhỏ, xin phép người tham gia gán nhãn độc lập, rồi thống nhất nhãn tham chiếu trước khi tính điểm.
3. Hỏi 2–3 người bán hàng xem các bộ lọc và tóm tắt nào giúp họ xử lý phản hồi; ghi rõ đây là phỏng vấn nhỏ nếu đưa vào portfolio.
4. Nếu cần AI phân loại chủ đề, xác định taxonomy trước và đánh giá riêng bước đó; hiện tại demo chưa có tính năng này.

## Tệp

- `index.html`: giao diện dashboard và lời gọi mô hình chạy trong trình duyệt.
- `sample_reviews.csv`: dữ liệu minh họa để thử chức năng tải CSV.
- `start-server.ps1`: máy chủ local để mở dashboard mà không cần Python/Node.js.

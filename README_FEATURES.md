# Danh sách tính năng cần có và tình trạng hoàn thiện (MiniLab)

Tài liệu đối chiếu toàn bộ yêu cầu theo đề cương đề tài **AI-powered Platform Connecting Film Photography Enthusiasts with Film Processing Labs** (*Nền tảng kết nối cộng đồng nhiếp ảnh phim và các Film Lab tích hợp AI*) với trạng thái thực tế của mã nguồn hiện tại trên GitHub.

---

## 1. Chức năng theo 6 vai trò (System Roles)

### 1.1. Khách hàng / Nhiếp ảnh gia (Photographer / Customer)

| STT | Tính năng cần có | Trạng thái | Ghi chú |
|---:|---|---|---|
| 1 | Đăng ký, đăng nhập và quản lý tài khoản cá nhân | Có | Đăng ký, đăng nhập, quên mật khẩu, chỉnh sửa hồ sơ |
| 2 | Tìm kiếm và so sánh các Film Lab | Có | Có lọc tìm kiếm và so sánh 2 Lab trực tiếp; chưa có xếp hạng AI / Semantic Search |
| 3 | Đặt dịch vụ tráng phim, scan phim và in ảnh | Có | Đã có tráng phim và scan phim; chưa có tùy chọn đặt in ảnh riêng |
| 4 | Yêu cầu dịch vụ lấy phim tận nơi (pickup) và giao trả phim | Có | Đã có lấy phim qua AhaMove API v3; chưa có chiều giao trả cuộn phim gốc về khách |
| 5 | Theo dõi tiến độ xử lý đơn hàng theo thời gian thực | Có | Đồng bộ trạng thái từng công đoạn từ Web Lab |
| 6 | Thanh toán trực tuyến (online payment) | Có | VNPAY Sandbox và QR chuyển khoản Lab |
| 7 | Tải về và quản lý các file ảnh scan số | Có | Mở trực tiếp Google Drive trên cả APK và Web |
| 8 | Lưu trữ và quản lý Kho ảnh phim số cá nhân (Digital Film Archive) | Có | Có kho ảnh, quản lý album và metadata |
| 9 | Chấm điểm và đánh giá Film Lab | Có | Đánh giá sao và nhận xét sau hoàn thành đơn |
| 10 | Mua bán, trao đổi thiết bị nhiếp ảnh trên Marketplace | Có | Đăng bán, tiền kiểm, đặt mua, chặn tự mua, trao đổi Zalo; chưa có đánh giá người bán |
| 11 | Tương tác với Trợ lý AI (AI Assistant) | Có | Chatbot Google Gemini tích hợp RAG |

### 1.2. Chủ Film Lab (Film Lab Owner)

| STT | Tính năng cần có | Trạng thái | Ghi chú |
|---:|---|---|---|
| 12 | Quản lý hồ sơ thông tin Film Lab | Có | Cập nhật thông tin, địa chỉ, QR nhận thanh toán |
| 13 | Cấu hình các gói dịch vụ và bảng giá | Có | Thêm, sửa, bật/tắt gói dịch vụ tráng/scan |
| 14 | Tiếp nhận đơn hàng từ khách hàng | Có | Xem hàng đợi đơn và xác nhận nhận phim |
| 15 | Cập nhật trạng thái xử lý phim theo từng công đoạn | Có | Chuyển bước xử lý và đồng bộ thời gian thực |
| 16 | Tải lên (upload) file ảnh scan số giao cho khách | Có | Tự động tạo thư mục & upload lên Google Drive API v3; chưa có AI Vision chấm ảnh |
| 17 | Quản lý danh sách khách hàng | Chưa có | Chưa có tab danh sách khách hàng riêng (mới xem theo từng đơn) |
| 18 | Theo dõi doanh thu và hiệu quả kinh doanh | Có | Thống kê doanh thu và tỷ lệ hoàn thành |
| 19 | Xem báo cáo vận hành | Có | Báo cáo vận hành trên Web Lab |

### 1.3. Chuyên gia nhiếp ảnh (Photography Expert)

| STT | Tính năng cần có | Trạng thái | Ghi chú |
|---:|---|---|---|
| 20 | Đăng bài viết hướng dẫn, đào tạo nhiếp ảnh | Có | Tạo và xuất bản bài viết trên diễn đàn Cộng đồng |
| 21 | Chia sẻ kỹ thuật chụp và xử lý phim | Có | Hỗ trợ phân loại theo danh mục kỹ thuật |
| 22 | Viết bài review loại film, máy ảnh, ống kính và Film Lab | Có | Hỗ trợ bài review kèm ảnh minh họa |
| 23 | Tổ chức sự kiện Workshop và Photowalk | Có | Tạo Photowalk/Workshop trong Cộng đồng, xem danh sách đăng ký, chặn Host tự đăng ký |
| 24 | Trả lời câu hỏi của cộng đồng | Có | Hỗ trợ bình luận, tương tác trên từng bài viết |
| 25 | Đóng góp tri thức chuyên môn vào kho dữ liệu cho AI | Có | Tự động nạp làm nguồn ngữ cảnh RAG cho Chatbot Gemini |

### 1.4. Đối tác vận chuyển (Delivery Partner)

| STT | Tính năng cần có | Trạng thái | Ghi chú |
|---:|---|---|---|
| 26 | Nhận yêu cầu lấy phim (pickup) | Có | Tích hợp đối tác bên thứ 3 AhaMove API v3 Staging |
| 27 | Đến lấy cuộn phim từ khách hàng | Có | Tạo đơn lấy hàng tại địa chỉ khách |
| 28 | Giao cuộn phim tới Film Lab | Có | Chỉ mở bước tráng phim sau khi vận đơn xác nhận đã giao |
| 29 | Giao trả phim đã xử lý về cho khách hàng | Chưa có | Chưa có luồng đặt vận chuyển chiều trả cuộn phim gốc về nhà khách |
| 30 | Cập nhật trạng thái vận chuyển (AhaMove / Lalamove) | Có | Đồng bộ trạng thái vận đơn AhaMove về hệ thống |

### 1.5. Quản trị hệ thống (System Administrator)

| STT | Tính năng cần có | Trạng thái | Ghi chú |
|---:|---|---|---|
| 31 | Quản lý người dùng và phân quyền | Có | Quản lý tài khoản, khóa/mở và phân quyền RBAC |
| 32 | Phê duyệt hồ sơ Film Lab | Có | Duyệt / từ chối hồ sơ đăng ký Film Lab mới |
| 33 | Quản lý hoạt động sàn Marketplace | Có | Tiền kiểm duyệt / từ chối tin đăng thiết bị |
| 34 | Quản lý danh mục dịch vụ | Có | Quản lý quy trình chuẩn và danh sách dịch vụ các Lab |
| 35 | Cấu hình phí giao dịch nền tảng | Chưa có | Đã có bảng cấu hình trong CSDL và module tính phí, chưa có giao diện chỉnh trên Web Admin |
| 36 | Giám sát thanh toán | Chưa có | Chưa có tab lịch sử và đối soát giao dịch thanh toán riêng |
| 37 | Kiểm duyệt đánh giá và nội dung cộng đồng | Có | Có kiểm duyệt bài viết bị báo cáo; chưa có giao diện kiểm duyệt riêng từng bài đánh giá |
| 38 | Giải quyết khiếu nại và tranh chấp | Có | Xử lý tranh chấp, thương lượng và đền bù/hoàn tiền |
| 39 | Giám sát hiệu năng tổng thể của nền tảng | Có | Bảng tổng quan KPI và Nhật ký Audit Log |

### 1.6. Trợ lý AI (AI Assistant)

| STT | Tính năng cần có | Trạng thái | Ghi chú |
|---:|---|---|---|
| 40 | Gợi ý Film Lab phù hợp cho người dùng | Có | Gợi ý trong hội thoại Chatbot Gemini RAG; chưa có khối Recommendation Engine tự động ngoài Trang chủ |
| 41 | Gợi ý loại film phù hợp với nhu cầu chụp | Có | Tư vấn loại film theo ánh sáng, bối cảnh qua Gemini |
| 42 | Trả lời câu hỏi kỹ thuật nhiếp ảnh từ kho tri thức cộng đồng | Có | Chatbot Gemini RAG kết nối dữ liệu thực tế của MiniLab |

---

## 2. Các luồng nghiệp vụ cốt lõi (Core Flows)

| STT | Luồng nghiệp vụ | Trạng thái | Ghi chú |
|---:|---|---|---|
| 1 | Core Flow 1: Khám phá, so sánh và gợi ý Film Lab bằng AI | Có | Đã có tìm kiếm, lọc, so sánh 2 Lab; chưa có Recommendation Engine & Semantic Search |
| 2 | Core Flow 2: Đặt dịch vụ, thanh toán online & thu nhận phim | Có | Đặt dịch vụ, VNPAY/QR và AhaMove Pickup hoàn chỉnh |
| 3 | Core Flow 3: Quản lý vòng đời xử lý phim thời gian thực | Có | Đồng bộ công đoạn giữa Web Lab và App khách |
| 4 | Core Flow 4: Giao ảnh scan đám mây & Digital Film Archive | Có | Google Drive API v3, mở link trực tiếp, quản lý album & metadata |
| 5 | Core Flow 5: Marketplace & trao đổi thiết bị | Có | Tiền kiểm, đặt mua, chặn tự mua, gửi thông tin người mua, nhắn Zalo; chưa có đánh giá người bán |
| 6 | Core Flow 6: Chia sẻ kiến thức & Cộng đồng (Photowalk/Workshop) | Có | Diễn đàn, Photowalk tích hợp trong Cộng đồng, xem người đăng ký, chặn Host tự đăng ký |

---

## 3. Thành phần AI, Tìm kiếm và Nghiên cứu (RBL)

| STT | Hạng mục AI / RBL | Trạng thái | Ghi chú |
|---:|---|---|---|
| 1 | Trợ lý AI hỏi đáp nhiếp ảnh (LLM + RAG) | Có | Dùng Google Gemini API (`gemini-3.5-flash-lite`) kết hợp RAG trên dữ liệu SQL Server |
| 2 | Hệ thống gợi ý Film Lab cá nhân hóa (Recommendation Engine) | Chưa có | Mới gợi ý qua Chatbot; chưa có module xếp hạng đề xuất tự động ngoài màn hình chính |
| 3 | Thị giác máy tính chấm chất lượng ảnh scan (Computer Vision) | Chưa có | Chưa có tính năng phân tích độ nét, phơi sáng, bụi xước ảnh scan trên Web Lab |
| 4 | Tìm kiếm thông minh theo ngữ nghĩa (Semantic Search) | Chưa có | Hiện đang tìm kiếm theo từ khóa thông thường |
| 5 | Đồ thị tri thức (Knowledge Graph) | Chưa có | Chưa triển khai |
| 6 | Đánh giá so sánh thực nghiệm mô hình AI (Comparative Evaluation) | Chưa có | Cần bổ sung bảng số liệu so sánh trong báo cáo Capstone |

---

## 4. Yêu cầu phi chức năng, Hạ tầng và Bàn giao

| STT | Hạng mục kỹ thuật & bàn giao | Trạng thái | Ghi chú |
|---:|---|---|---|
| 1 | Xác thực JWT & phân quyền theo vai trò (RBAC) | Có | Đầy đủ cho Customer, LabOwner, Expert, Admin |
| 2 | Lưu trữ đám mây cho ảnh scan (Cloud Storage) | Có | Dùng Google Drive API v3 (OAuth2) thay cho Azure Blob / Firebase Storage |
| 3 | Kiến trúc module tách Mobile, Web, Backend, AI, Storage | Có | Tổ chức rõ ràng theo thư mục `flutter_app/`, `backend/`, `database/`, `docker/` |
| 4 | Cơ sở dữ liệu quan hệ đầy đủ bảng, Procedures, Triggers, Indexes | Có | Microsoft SQL Server 2022 (`database/init_database.sql`, tự động khởi tạo trong Docker) |
| 5 | CI/CD tự động đóng gói ứng dụng Android APK | Có | GitHub Actions (`.github/workflows/build-apk.yml`) |
| 6 | Triển khai Web & Đóng gói Docker + Tailscale | Có | Web trên Netlify; Backend + SQL Server 2022 + Tailscale trong `docker-compose.yml` |
| 7 | Tài liệu kỹ thuật & Hướng dẫn triển khai | Có | `README.md`, `DOCKER_DEPLOY.md`, `doc/week 1/`, `doc/week 2/` |

---

## Tổng kết

- **Chức năng 6 vai trò:** 38/42 mục **Có**, 4/42 mục **Chưa có**.
- **6 Luồng nghiệp vụ cốt lõi:** 6/6 luồng **Có** (chạy thực tế đầu-cuối).
- **Hạng mục AI / RBL:** 1/6 mục **Có** (Chatbot AI Gemini + RAG), 5/6 mục **Chưa có** (định hướng mở rộng).
- **Kỹ thuật & Triển khai:** 7/7 mục **Có**.

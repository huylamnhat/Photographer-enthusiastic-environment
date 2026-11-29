<p align="center">
  <img src="images/banner.svg" alt="Nền tảng kết nối cộng đồng nhiếp ảnh phim và Film Lab (MiniLab) tích hợp AI" width="100%">
</p>

<h1 align="center">AI-powered Platform Connecting Film Photography Enthusiasts with Film Processing Labs</h1>

<p align="center">
  <b>Nền tảng kết nối cộng đồng nhiếp ảnh phim và các Film Lab (MiniLab) tích hợp AI</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/App%20%26%20Web-Flutter-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Backend-Node.js-339933?logo=nodedotjs&logoColor=white" alt="Node.js">
  <img src="https://img.shields.io/badge/Database-SQL%20Server-CC2927?logo=microsoftsqlserver&logoColor=white" alt="SQL Server">
  <img src="https://img.shields.io/badge/AI-Google%20Gemini%20RAG-4285F4?logo=google&logoColor=white" alt="Gemini AI">
  <img src="https://img.shields.io/badge/Container-Docker%20Compose-2496ED?logo=docker&logoColor=white" alt="Docker">
  <img src="https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white" alt="GitHub Actions">
</p>

---

## Mục lục

1. [Giới thiệu](#giới-thiệu)
2. [Vấn đề cần giải quyết](#vấn-đề-cần-giải-quyết)
3. [Giải pháp đề xuất](#giải-pháp-đề-xuất)
4. [Vai trò trong hệ thống](#vai-trò-trong-hệ-thống)
5. [Tiến độ hoàn thiện theo 6 vai trò](#tiến-độ-hoàn-thiện-theo-6-vai-trò)
6. [Luồng nghiệp vụ chính](#luồng-nghiệp-vụ-chính)
7. [Kiến trúc hệ thống](#kiến-trúc-hệ-thống)
8. [Công nghệ sử dụng](#công-nghệ-sử-dụng)
9. [Yêu cầu phi chức năng](#yêu-cầu-phi-chức-năng)
10. [Sản phẩm đầu ra](#sản-phẩm-đầu-ra)
11. [Bắt đầu](#bắt-đầu)
12. [Thành viên nhóm](#thành-viên-nhóm)

---

## Giới thiệu

Nhiếp ảnh phim đang hồi sinh mạnh mẽ trên toàn thế giới, trong đó có Việt Nam. Ngày càng nhiều người yêu nhiếp ảnh, nghệ sĩ và nhà sưu tầm quay lại với phim nhờ vẻ đẹp đặc trưng và trải nghiệm sáng tạo riêng của nó. Nhu cầu về các dịch vụ **tráng phim, scan phim, in ảnh và lưu trữ số** vì vậy cũng tăng nhanh.

Dự án này xây dựng một **nền tảng số tích hợp AI** kết nối **nhiếp ảnh gia, Film Lab, chuyên gia nhiếp ảnh và đối tác vận chuyển** trong cùng một hệ sinh thái: số hóa quy trình dịch vụ, quản lý đơn hàng minh bạch, hỗ trợ hỏi đáp bằng Trợ lý AI (RAG) và thúc đẩy cộng đồng nhiếp ảnh phim.

## Vấn đề cần giải quyết

| Đối tượng | Hiện trạng |
|---|---|
| **Khách hàng** | Phải hỏi giá, thời gian xử lý, tình trạng đơn qua mạng xã hội, ứng dụng nhắn tin hoặc điện thoại. Chưa có nơi tập trung để tìm kiếm, so sánh, đặt lịch và theo dõi dịch vụ. |
| **Film Lab** | Nhiều lab vẫn làm thủ công: nhận film, theo dõi tiến độ, giao file scan, quản lý khách. Hiệu quả vận hành thấp, khó mở rộng. |
| **Cộng đồng** | Thiếu một hệ sinh thái số nơi mọi người tiếp cận kiến thức chuyên môn, tìm lab uy tín, trao đổi thiết bị, quản lý bộ sưu tập ảnh scan và tham gia hoạt động chung. |

## Giải pháp đề xuất

Nền tảng hoạt động như một hệ sinh thái cho nhiếp ảnh analog:

- **Tìm kiếm & so sánh Film Lab** theo chất lượng, giá, năng lực xử lý, thời gian hoàn thành, vị trí và đánh giá cộng đồng.
- **Đặt dịch vụ trực tuyến**: tráng, scan; yêu cầu pickup qua AhaMove API v3; thanh toán online (VNPAY Sandbox & QR Lab).
- **Theo dõi tiến độ thời gian thực** và nhận file scan số trực tiếp qua Google Drive.
- **Digital Film Archive**: kho lưu trữ cá nhân cho ảnh scan, kèm metadata (loại film, máy ảnh, ống kính, ngày chụp, cách xử lý, thông số scan).
- **Cổng quản lý cho Film Lab**: hồ sơ lab, gói dịch vụ, tiếp nhận và cập nhật trạng thái đơn hàng, upload file scan, doanh thu và báo cáo vận hành.
- **Marketplace**: mua, bán, trao đổi máy ảnh analog, ống kính, film và phụ kiện có tiền kiểm Admin, chặn người bán tự mua, gửi thông tin người mua và trao đổi trực tiếp qua Zalo.
- **Kho kiến thức & Cộng đồng**: chuyên gia đăng hướng dẫn, review thiết bị, bài viết kỹ thuật; tổ chức Workshop và Photowalk ngay trong mục Cộng đồng.
- **Trợ lý AI Nhiếp ảnh (Google Gemini + RAG)**: tư vấn chọn loại film, gợi ý Film Lab và giải đáp kỹ thuật dựa trên dữ liệu thực tế của MiniLab.

## Vai trò trong hệ thống

<p align="center">
  <img src="images/roles.svg" alt="Các vai trò trong hệ thống" width="100%">
</p>

| Vai trò | Chức năng chính |
|---|---|
| **Photographer / Customer** | Đăng ký và quản lý tài khoản; tìm và so sánh Film Lab; đặt dịch vụ tráng, scan; yêu cầu pickup; theo dõi đơn; thanh toán online; tải và quản lý file scan; duy trì Digital Film Archive; đánh giá Film Lab; mua bán thiết bị trên Marketplace; tương tác Trợ lý AI. |
| **Film Lab Owner** | Quản lý hồ sơ lab; cấu hình gói dịch vụ và giá; nhận đơn; cập nhật trạng thái xử lý; upload file scan; theo dõi doanh thu, hiệu quả kinh doanh và báo cáo vận hành. |
| **Photography Expert** | Đăng bài hướng dẫn; chia sẻ kỹ thuật; review film, máy ảnh, ống kính, Film Lab; tổ chức Workshop và Photowalk; trả lời câu hỏi cộng đồng; đóng góp tri thức cho kho dữ liệu AI. |
| **Delivery Partner** | Nhận yêu cầu pickup; lấy film từ khách; giao film đến lab; cập nhật trạng thái vận chuyển thông qua tích hợp AhaMove API v3. |
| **System Administrator** | Quản lý người dùng và phân quyền; duyệt Film Lab; quản lý Marketplace và danh mục dịch vụ; kiểm duyệt nội dung cộng đồng; giải quyết khiếu nại, tranh chấp; theo dõi hiệu năng và nhật ký hệ thống. |
| **AI Assistant** | Gợi ý Film Lab phù hợp; tư vấn loại film theo nhu cầu chụp; trả lời câu hỏi kỹ thuật nhiếp ảnh từ kho tri thức cộng đồng (RAG). |

## Tiến độ hoàn thiện theo 6 vai trò

Tổng kết đối chiếu thực tế mã nguồn trên kho lưu trữ: **38/42 mục Có**, **4/42 mục Chưa có**.

### 1. Khách hàng / Nhiếp ảnh gia (Photographer / Customer)

| Chức năng | Trạng thái | Ghi chú |
|---|---|---|
| Đăng ký, đăng nhập và quản lý tài khoản cá nhân | Có | Đầy đủ |
| Tìm kiếm và so sánh các Film Lab | Có | Có tìm kiếm, lọc và so sánh 2 Lab; chưa có xếp hạng AI / Semantic Search |
| Đặt dịch vụ tráng phim, scan phim và in ảnh | Có | Đã có tráng phim và scan phim; chưa có tùy chọn đặt in ảnh riêng |
| Yêu cầu dịch vụ lấy phim tận nơi (pickup) và giao trả phim | Có | Đã có lấy phim qua AhaMove API v3; chưa có chiều giao trả phim gốc về khách |
| Theo dõi tiến độ xử lý đơn hàng theo thời gian thực | Có | Đầy đủ |
| Thanh toán trực tuyến (online payment) | Có | VNPAY Sandbox và QR chuyển khoản Lab |
| Tải về và quản lý các file ảnh scan số | Có | Mở trực tiếp Google Drive trên APK và Web |
| Lưu trữ và quản lý Kho ảnh phim số cá nhân (Digital Film Archive) | Có | Có quản lý ảnh, album và metadata |
| Chấm điểm và đánh giá Film Lab | Có | Đầy đủ |
| Mua bán, trao đổi thiết bị nhiếp ảnh trên Marketplace | Có | Đã có đăng bán, tiền kiểm, đặt mua, chặn tự mua, trao đổi Zalo; chưa có đánh giá người bán |
| Tương tác với Trợ lý AI (AI Assistant) | Có | Chatbot Gemini RAG |

### 2. Chủ Film Lab (Film Lab Owner)

| Chức năng | Trạng thái | Ghi chú |
|---|---|---|
| Quản lý hồ sơ thông tin Film Lab | Có | Đầy đủ |
| Cấu hình các gói dịch vụ và bảng giá | Có | Đầy đủ |
| Tiếp nhận đơn hàng từ khách hàng | Có | Đầy đủ |
| Cập nhật trạng thái xử lý phim theo từng công đoạn | Có | Đầy đủ |
| Tải lên (upload) file ảnh scan số giao cho khách | Có | Tải lên Google Drive API v3; chưa có AI Vision chấm chất lượng ảnh |
| Quản lý danh sách khách hàng | Chưa có | Chưa có tab danh sách khách hàng riêng (mới xem theo từng đơn) |
| Theo dõi doanh thu và hiệu quả kinh doanh | Có | Đầy đủ |
| Xem báo cáo vận hành | Có | Đầy đủ |

### 3. Chuyên gia nhiếp ảnh (Photography Expert)

| Chức năng | Trạng thái | Ghi chú |
|---|---|---|
| Đăng bài viết hướng dẫn, đào tạo nhiếp ảnh | Có | Đầy đủ |
| Chia sẻ kỹ thuật chụp và xử lý phim | Có | Đầy đủ |
| Viết bài review loại film, máy ảnh, ống kính và Film Lab | Có | Đầy đủ |
| Tổ chức sự kiện Workshop và Photowalk | Có | Có tạo sự kiện, xem danh sách đăng ký và chặn Host tự đăng ký |
| Trả lời câu hỏi của cộng đồng | Có | Qua bình luận bài viết |
| Đóng góp tri thức chuyên môn vào kho dữ liệu cho AI | Có | Tự động nạp làm nguồn RAG cho Gemini |

### 4. Đối tác vận chuyển (Delivery Partner)

| Chức năng | Trạng thái | Ghi chú |
|---|---|---|
| Nhận yêu cầu lấy phim (pickup) | Có | Tích hợp AhaMove API v3 Staging |
| Đến lấy cuộn phim từ khách hàng | Có | Tích hợp AhaMove API v3 Staging |
| Giao cuộn phim tới Film Lab | Có | Tích hợp AhaMove API v3 Staging |
| Giao trả phim đã xử lý về cho khách hàng | Chưa có | Chưa có luồng gọi giao hàng chiều trả phim về khách |
| Cập nhật trạng thái vận chuyển (tích hợp AhaMove / Lalamove) | Có | Đồng bộ trạng thái AhaMove |

### 5. Quản trị hệ thống (System Administrator)

| Chức năng | Trạng thái | Ghi chú |
|---|---|---|
| Quản lý người dùng và phân quyền | Có | Đầy đủ |
| Phê duyệt hồ sơ Film Lab | Có | Đầy đủ |
| Quản lý hoạt động sàn Marketplace | Có | Tiền kiểm duyệt và từ chối tin đăng |
| Quản lý danh mục dịch vụ | Có | Quản lý quy trình chuẩn và dịch vụ Lab |
| Cấu hình phí giao dịch nền tảng | Chưa có | Đã có bảng cấu hình trong CSDL và module tính phí, chưa có giao diện chỉnh trên Web Admin |
| Giám sát thanh toán | Chưa có | Chưa có tab lịch sử và đối soát giao dịch thanh toán riêng |
| Kiểm duyệt đánh giá và nội dung cộng đồng | Có | Đã có kiểm duyệt bài viết cộng đồng; chưa có giao diện kiểm duyệt riêng từng bài đánh giá |
| Giải quyết khiếu nại và tranh chấp | Có | Đầy đủ |
| Giám sát hiệu năng tổng thể của nền tảng | Có | Bảng tổng quan KPI và Nhật ký Audit Log |

### 6. Trợ lý AI (AI Assistant)

| Chức năng | Trạng thái | Ghi chú |
|---|---|---|
| Gợi ý Film Lab phù hợp cho người dùng | Có | Gợi ý qua Chatbot Gemini RAG; chưa có mục AI Recommendation Engine ngoài Trang chủ/Tìm Lab |
| Gợi ý loại film phù hợp với nhu cầu chụp | Có | Tư vấn qua Chatbot Gemini |
| Trả lời câu hỏi kỹ thuật nhiếp ảnh từ kho tri thức cộng đồng | Có | Chatbot Gemini RAG kết nối dữ liệu MiniLab |

## Luồng nghiệp vụ chính

<p align="center">
  <img src="images/flow.svg" alt="Vòng đời một đơn hàng film" width="100%">
</p>

**1. Tìm kiếm & so sánh Film Lab.** Người dùng tìm lab theo vị trí, định dạng film hỗ trợ, dịch vụ, giá, thời gian xử lý, đánh giá hoặc kỹ thuật xử lý đặc biệt và so sánh trực tiếp giữa các lab.

**2. Đặt dịch vụ & thu nhận film.** Sau khi chọn lab, khách tạo đơn với loại film, tùy chọn xử lý, chất lượng scan và ghi chú thêm. Khách có thể tự mang film đến hoặc yêu cầu pickup qua đối tác AhaMove API v3, thanh toán qua VNPAY Sandbox hoặc QR chuyển khoản.

**3. Quản lý vòng đời xử lý film.** Lab quản lý từng công đoạn: nhận film, tráng, rửa, sấy, scan và kiểm tra chất lượng. Mỗi bước được ghi nhận và đồng bộ lên ứng dụng của khách để theo dõi thời gian thực.

**4. Giao file số & quản lý Kho ảnh.** Khi hoàn tất, lab chọn ảnh scan và tải thẳng lên **Google Drive API v3** (tạo thư mục riêng cho từng đơn hàng). Hệ thống lưu link Google Drive vào CSDL SQL Server (`Order_Drive_Link`) để đồng bộ ngay sang **Kho ảnh** của khách hàng trên Mobile App và Web, cho phép mở xem hoặc tải file ảnh gốc trực tiếp.

**5. Marketplace & trao đổi thiết bị.** Thành viên đăng bài mua, bán, trao đổi máy ảnh analog, film, ống kính, phụ kiện. Tin đăng được Admin tiền kiểm trước khi hiển thị; người đăng bán không thể tự mua sản phẩm của mình; khi có người mua, thông tin người mua được gửi cho người bán để cả hai bên trao đổi trực tiếp qua Zalo.

**6. Chia sẻ kiến thức, cộng đồng & Trợ lý AI.** Chuyên gia và thành viên đăng bài hướng dẫn, review thiết bị, tổ chức Photowalk/Workshop ngay trong mục Cộng đồng (hiện số lượng đăng ký trực tiếp, Host xem được danh sách người đăng ký và không thể tự đăng ký). Dữ liệu bài viết, Lab và sự kiện được kết nối trực tiếp vào **Trợ lý AI Gemini (RAG)** để tư vấn người dùng.

## Kiến trúc hệ thống

Hệ thống được tách module rõ ràng giữa App, Web, Backend, AI Service và Storage để dễ bảo trì và mở rộng.

<p align="center">
  <img src="images/architecture.svg" alt="Kiến trúc hệ thống" width="100%">
</p>

## Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Mobile App | Flutter (Android APK) |
| Web Portal & Admin | Flutter Web |
| Backend | Node.js (Express) |
| Database | Microsoft SQL Server 2022 (`SQLEXPRESS` Local hoặc Docker Container) |
| Trợ lý AI | Google Gemini API (`gemini-3.5-flash-lite` + fallback chain) kết hợp RAG trên dữ liệu SQL Server |
| Kho ảnh / Lưu trữ (Archive) | Google Drive API v3 (OAuth2) & Local Uploads (Multer) |
| Authentication | JWT & RBAC |
| Thanh toán & Giao nhận | VNPAY Sandbox, QR Chuyển khoản Lab & AhaMove API v3 (Staging) |
| Đóng gói & Triển khai | **Docker Compose** (`SQL Server + Backend + Tailscale Funnel`) · **Netlify** (Web) · **GitHub Actions** (Build APK) |
| Quản lý mã nguồn | GitHub |

## Yêu cầu phi chức năng

- Xác thực bằng **JWT** kết hợp **phân quyền theo vai trò (RBAC)**.
- **Lưu trữ tệp số trên Google Drive (Archive):** Ảnh scan của từng đơn hàng được đẩy trực tiếp qua **Google Drive API v3** vào thư mục chia sẻ riêng và lưu đường dẫn (`Order_Drive_Link`) trong SQL Server.
- **Kiến trúc module** tách biệt Mobile, Web, Backend, AI Services và Storage.
- **RESTful API** hỗ trợ tích hợp cổng thanh toán (VNPAY), đối tác vận chuyển (AhaMove) và mở rộng dịch vụ AI.
- **Sẵn sàng cao, nhất quán dữ liệu** cho mô hình multi-tenant phục vụ nhiều Film Lab song song, có Stored Procedures và Triggers ràng buộc toàn vẹn trong SQL Server.

## Sản phẩm đầu ra

- [x] Ứng dụng mobile (Flutter APK) cho nhiếp ảnh gia
- [x] Web portal (Flutter Web) quản lý cho Film Lab
- [x] Hệ thống web quản trị (Admin)
- [x] Module Marketplace mua bán thiết bị & trao đổi Zalo
- [x] Nền tảng cộng đồng, chia sẻ kiến thức & Photowalk/Workshop
- [x] Hệ thống quản lý Digital Film Archive (Google Drive API v3)
- [x] Trợ lý AI nhiếp ảnh (Google Gemini + RAG)
- [x] Backend services (Node.js), cơ sở dữ liệu SQL Server & Docker Compose + Tailscale
- [ ] Bộ máy gợi ý AI độc lập (AI Recommendation Engine), Computer Vision chấm ảnh scan và Semantic Search (định hướng mở rộng)

## Bắt đầu

### Cách 1: Chạy trọn gói bằng Docker (Khuyên dùng cho giảng viên / kiểm thử nhanh)

Chỉ cần cài đặt **Docker Desktop**, sau đó chạy 1 lệnh tại thư mục gốc của dự án:

```bash
docker compose up -d --build
```

- Tự động khởi chạy **SQL Server 2022** (`localhost,14330`), tự động chạy `database/init_database.sql` để tạo toàn bộ bảng & dữ liệu mẫu, khởi động **Backend API** (`http://localhost:5000/api/health`) và container **Tailscale Funnel**.
- Xem hướng dẫn chi tiết cấu hình `.env.docker` và lấy link HTTPS Tailscale tại [DOCKER_DEPLOY.md](DOCKER_DEPLOY.md).

### Cách 2: Chạy thủ công trên máy cá nhân

- **Backend & SQL Server:** Xem [backend/README.md](backend/README.md) và [database/README_HUONG_DAN.txt](database/README_HUONG_DAN.txt).
- **Flutter Web & Android APK:** Xem [flutter_app/README.md](flutter_app/README.md).

### Tài khoản mẫu (Seed Data)

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Quản trị viên (Admin) | `admin@minilab.vn` | `password123` |
| Chủ Film Lab (CropLab Hà Nội) | `croplab@minilab.vn` | `password123` |
| Khách hàng | `khachhang@minilab.vn` | `password123` |
| Chuyên gia (Host Photowalk) | `chuyengia@film.vn` | `password123` |

## Thành viên nhóm

| STT | Họ và tên | MSSV | Vai trò |
|---|---|---|---|
| 1 | _(điền tên)_ | _(điền MSSV)_ | _(vai trò)_ |
| 2 | _(điền tên)_ | _(điền MSSV)_ | _(vai trò)_ |
| 3 | _(điền tên)_ | _(điền MSSV)_ | _(vai trò)_ |
| 4 | _(điền tên)_ | _(điền MSSV)_ | _(vai trò)_ |
| 5 | _(điền tên)_ | _(điền MSSV)_ | _(vai trò)_ |

---

<p align="center"><i>Nhóm 8 · Capstone / Term Project</i></p>

# Hướng dẫn chạy MiniLab Backend + SQL Server + Tailscale bằng Docker

Tài liệu này dành cho giảng viên hoặc người chấm đồ án tải mã nguồn về và khởi chạy nhanh toàn bộ **SQL Server + Backend Node.js + Tailscale Funnel** bằng Docker Desktop mà không cần cài đặt SQL Server, SSMS hay Node.js thủ công.

---

## 1. Yêu cầu duy nhất
- Cài đặt **Docker Desktop** (Windows / macOS / Linux) và mở sẵn Docker Desktop.

---

## 2. Chạy nhanh chỉ với 1 lệnh (Local + Tự động khởi tạo CSDL)

Mở Terminal / PowerShell ngay tại thư mục gốc của dự án và chạy:

```bash
docker compose up -d --build
```

Sau khoảng **20–40 giây** ở lần chạy đầu tiên:
- Container **`minilab-sqlserver`** tự động khởi động **SQL Server 2022 Express** (`localhost,14330` để tránh đụng cổng `1433` của SQL Server cài sẵn trên máy).
- Container **`minilab-backend`** tự động chạy script `database/init_database.sql` để tạo toàn bộ bảng, Stored Procedures, Triggers và dữ liệu mẫu vào CSDL `FilmLabPlatform`, sau đó mở API tại **`http://localhost:5000`**.

Kiểm tra nhanh trạng thái Backend & CSDL:
```bash
curl http://localhost:5000/api/health
```
Hoặc mở trình duyệt vào `http://localhost:5000/api/health` — thấy `"status": "ONLINE"` và `"connected": true` là thành công!

---

## 3. Kích hoạt Tailscale Funnel (Lấy link HTTPS công khai cho Netlify / App APK)

Container **`minilab-tailscale`** đã được cấu hình sẵn trong `docker-compose.yml` và `docker/tailscale-serve.json` để mở cổng HTTPS `443` trỏ thẳng về `http://backend:5000`.

### Cách A — Dùng Auth Key tự động (Khuyên dùng)
1. Sao chép file cấu hình mẫu:
   ```bash
   cp .env.docker.example .env.docker
   ```
   *(Trên Windows PowerShell: `Copy-Item .env.docker.example .env.docker`)*
2. Mở `.env.docker`, dán **`TS_AUTHKEY=tskey-auth-...`** (tạo tại https://login.tailscale.com/admin/settings/keys) và điền thêm `GEMINI_API_KEY` nếu muốn bật Trợ lý AI.
3. Khởi động lại stack:
   ```bash
   docker compose up -d --build
   ```

### Cách B — Đăng nhập nhanh không cần tạo Auth Key
1. Chạy `docker compose up -d --build`.
2. Xem link đăng nhập Tailscale của container:
   ```bash
   docker compose logs -f tailscale
   ```
3. Bấm vào đường dẫn `https://login.tailscale.com/a/...` hiện trong log để xác nhận đăng nhập.

### Kiểm tra URL HTTPS công khai của Tailscale Funnel
```bash
docker exec minilab-tailscale tailscale funnel status
```
Địa chỉ trả về sẽ có dạng:
`https://minilab-backend.<tailnet-cua-ban>.ts.net` → API Base là `https://minilab-backend.<tailnet-cua-ban>.ts.net/api`.

---

## 4. Các lệnh quản trị hữu ích

| Mục đích | Lệnh |
|---|---|
| Xem log khởi tạo CSDL & Backend | `docker compose logs -f backend` |
| Xem log & trạng thái Tailscale | `docker compose logs -f tailscale` |
| Tạm dừng toàn bộ hệ thống | `docker compose down` |
| Xóa sạch dữ liệu SQL để reset từ đầu | `docker compose down -v` |

---

## 5. Tài khoản demo có sẵn sau khi khởi tạo CSDL
- **Admin:** `admin@minilab.vn` / `password123`
- **Chủ Film Lab (CropLab Hà Nội):** `croplab@minilab.vn` / `password123`
- **Khách hàng:** `khachhang@minilab.vn` / `password123`
- **Chuyên gia (Host Photowalk):** `chuyengia@film.vn` / `password123`

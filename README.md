# 🥢 Bún Đậu Gia Lai — Hệ Thống Gọi Món QR Tại Bàn (CDIO4)

Hệ thống quản lý nhà hàng và gọi món qua mã QR tại bàn được xây dựng bằng **ASP.NET WebForms (.NET Framework 4.7.2)** và **SQL Server**, tối ưu vận hành thực tế cho mô hình quán Bún Đậu Mắm Tôm từ lúc khách quét QR, đặt món, chế biến theo mẻ tại bếp, phục vụ tại bàn, đến thanh toán VietQR/Tiền mặt và quản trị kho nguyên liệu.

- 🌐 **Demo trực tuyến:** [https://bundauqr.somee.com](https://bundauqr.somee.com)
- 📦 **Repository:** [https://github.com/Vydeptrai125/CDIO4](https://github.com/Vydeptrai125/CDIO4)

---

## ✨ Tính Năng Nổi Bật

### 1. Giao diện Khách hàng (`KH/`)
- **Gọi món qua mã QR từng bàn:** Quét mã QR định danh duy nhất cho từng bàn (`?qr=<GUID>`), hỗ trợ nhiều thành viên cùng bàn gọi món đồng thời trên điện thoại cá nhân.
- **Đa ngôn ngữ Việt / Anh (`VI | EN`):** Chuyển đổi ngôn ngữ mượt mà toàn bộ thực đơn, giỏ hàng, thanh toán, gợi ý món và đánh giá (hỗ trợ cả PC và Mobile).
- **AI Gợi ý Combo thông minh:** Đề xuất 3 gói combo so sánh (*Tiết kiệm / Quán khuyên dùng / No nê + Topping*) dựa trên số người, ngân sách, khẩu vị (không mắm tôm, không lòng, ít cay, kèm nước) và dữ liệu món bán chạy 30 ngày gần nhất.
- **Thanh toán linh hoạt (VietQR & Tiền mặt):**
  - Tự động sinh mã **VietQR** đúng số tiền đơn hàng + nội dung chuyển khoản tự động + nút tải mã QR & sao chép nhanh số tài khoản.
  - Xác nhận thanh toán online cập nhật ngay sang màn hình hóa đơn của nhân viên.
- **Theo dõi món real-time & Hủy món linh hoạt:**
  - Tự động cập nhật trạng thái từng món (*Chờ chế biến → Đang chế biến → Sẵn sàng phục vụ → Đã phục vụ*) mỗi 5 giây không cần tải lại trang.
  - Cho phép khách **hủy món khi bếp chưa chế biến**, hỗ trợ **chọn số lượng cần hủy** (ví dụ đặt 4 phần chỉ hủy 1 phần) và tự tính lại hóa đơn / khoản cần hoàn.
- **Tự động nhận diện Dời bàn:** Hỗ trợ dời bàn từ nhân viên lẫn tự đề xuất chuyển đơn khi khách quét mã QR bàn trống mới.
- **Đánh giá trải nghiệm:** Cho phép khách chấm sao và gửi nhận xét sau khi thanh toán.

### 2. Giao diện Bộ phận Bếp (`boPhanBep/`)
- **Cập nhật đơn mới real-time** kèm âm báo khi có đơn khách vừa gửi.
- **Chế độ Nấu theo mẻ giờ cao điểm (`Gom theo món` ↔ `Danh sách từng bàn`):**
  - **Thanh tổng hợp nhanh (All-Day Summary):** Cộng tổng số phần của từng món đang chờ/đang nấu trên toàn quán.
  - **Chốt theo mẻ FIFO:** Hỗ trợ nhập số phần làm xong trước (ưu tiên bàn đặt sớm nhất) hoặc chốt tất cả trong 1 cú bấm.
  - Tô nổi bật các dòng có **topping hoặc ghi chú đặc biệt** của khách để tránh làm nhầm.
- **Bộ lọc trạm (`Tất cả | Bếp | Bar`)** và **đồng hồ cảnh báo thời gian chờ** (Xanh `< 5 phút`, Cam `5–8 phút`, Đỏ `> 8 phút`).
- **Hủy món theo số lượng** (khi chưa làm hoặc đang làm kèm lý do), **Báo hết món** (tự ẩn khỏi menu khách) và nút **Báo Admin nhập gấp** khi nguyên liệu sắp hết.

### 3. Giao diện Nhân viên phục vụ (`nhanVienPhucVu/`)
- **Thông báo real-time toàn cục:** Nhận âm chuông + thông báo nổi ngay lập tức khi bếp hoàn thành món dù đang đứng ở trang Hóa đơn hay Sơ đồ bàn.
- **Món chờ phục vụ gom theo bàn (tách riêng `Nước uống` & `Đồ ăn`):** Lọc nhanh theo nhóm món/khu vực; hỗ trợ chốt nhanh `Bưng nước`, `Bưng đồ ăn`, chốt lẻ từng món hoặc `Phục vụ cả bàn`.
- **Quản lý Bàn & Dọn bàn thông minh:**
  - Theo dõi trạng thái bàn, **Dời bàn**, **Dọn nhanh tất cả bàn đã xong** trong 1 lần bấm.
  - Tự động đóng phiên cũ khi bàn đã hoàn tất thanh toán & phục vụ mà khách mới quét QR; chống gộp nhầm hóa đơn giữa 2 lượt khách giờ cao điểm.
- **Quản lý Hóa đơn & Hoàn tiền:**
  - Cảnh báo nổi bật **`Cần hoàn ... đ`** ngay trên danh sách hóa đơn khi khách đã chuyển khoản nhưng hủy món + nút **`Xác nhận đã hoàn tiền`**.
  - Nút **`Thu tiền & Dọn bàn luôn`**, **`Gộp đơn chờ thành 1`**, và **`In hóa đơn gộp cả bàn`** (gom nhiều lượt thanh toán Online + Tiền mặt của cùng phiên bàn thành 1 biên lai duy nhất).

### 4. Giao diện Quản trị viên (`Admin/`)
- **Quản lý Danh mục, Thực đơn, Bàn & Mã QR:** Thêm/sửa/xóa món, quản lý ảnh món, sinh & in mã QR cho từng bàn.
- **Quản lý Kho & Định mức nguyên liệu (AJAX không tải lại trang):**
  - Thiết lập định mức nhiều nguyên liệu cùng lúc cho từng món, tự động trừ kho khi bếp hoàn thành món và ước tính số phần phục vụ.
  - **Cảnh báo tồn kho đa kênh:** Chuông thông báo + badge menu trái + tự động polling real-time + **gửi Email cảnh báo (Gmail SMTP)** đến địa chỉ email tùy chỉnh.
- **Quản lý Thanh toán & Báo cáo thống kê:** Thống kê doanh thu, món bán chạy, lịch sử giao dịch và xuất/in biên lai.
- **Quản lý Đánh giá:** Xem, ẩn/hiện và phản hồi đánh giá của khách hàng.

---

## 🛠️ Công Nghệ Sử Dụng

| Thành phần | Công nghệ |
| :--- | :--- |
| **Backend** | C# · ASP.NET WebForms (.NET Framework 4.7.2) · ADO.NET |
| **Cơ sở dữ liệu** | Microsoft SQL Server (T-SQL, Transaction, `UPDLOCK/HOLDLOCK`) |
| **Frontend** | HTML5 · CSS3 · Tailwind CSS · JavaScript (Fetch API / WebMethod AJAX) |
| **Thanh toán** | VietQR Image API (Techcombank) |
| **Thông báo** | Web Audio API (âm báo) · SMTP Gmail (`System.Net.Mail`) |
| **Triển khai** | IIS / Somee.com |

---

## 📁 Cấu Trúc Thư Mục

```text
BunDauQR/
├── Admin/                 # Trang quản trị: Danh mục, Menu, Bàn & QR, Kho, Thanh toán, Đánh giá, Báo cáo
├── App_Data/              # Script dữ liệu mẫu (Seed_DinhMuc_DanhGia.sql) & cấu hình cục bộ
├── boPhanBep/             # Màn hình Bếp: Đơn mới, Chờ chế biến, Đang chế biến, BepService
├── KH/                    # Màn hình Khách hàng: Menu, Giỏ hàng, Thanh toán, AI Gợi ý, Đánh giá, Song ngữ
├── NhanVien/              # Đăng nhập hệ thống nội bộ (Admin / Nhân viên / Bếp)
├── nhanVienPhucVu/        # Màn hình Phục vụ: Món chờ phục vụ, Bàn & dọn bàn, PhucVuService
├── Images/ & img/         # Hình ảnh món ăn và tài nguyên giao diện
├── Styles/                # Stylesheet dùng chung (bao gồm tương thích hosting Somee)
├── XuLy.cs                # Xử lý nghiệp vụ lõi: Phiên bàn, Giỏ hàng, Đơn hàng, Hủy món, Tồn kho
├── CanhBaoKhoService.cs   # Dịch vụ gửi email cảnh báo tồn kho tự động qua SMTP
├── PhanQuyen.cs           # Kiểm soát phân quyền theo vai trò (Admin / NhanVien / Bep)
├── Global.asax.cs         # Middleware kiểm tra HTTPS và phân quyền request
├── SQLNEW.txt             # Script khởi tạo toàn bộ cấu trúc CSDL SQL Server
└── DEPLOYMENT.md          # Hướng dẫn cấu hình và triển khai lên môi trường hosting
```

---

## 🚀 Hướng Dẫn Cài Đặt & Chạy Cục Bộ

### Yêu cầu môi trường
- Windows + **Visual Studio 2022** (có workload *ASP.NET and web development* & *.NET Framework 4.7.2 targeting pack*).
- **Microsoft SQL Server** (Express / Developer / LocalDB) + **SSMS**.

### Bước 1: Khởi tạo Cơ sở dữ liệu
1. Tạo database mới tên `BunDauQR` trên SQL Server.
2. Mở và chạy file [`SQLNEW.txt`](SQLNEW.txt) để tạo toàn bộ bảng, ràng buộc và dữ liệu danh mục/món ăn cơ bản.
3. *(Tùy chọn)* Chạy tiếp file [`App_Data/Seed_DinhMuc_DanhGia.sql`](App_Data/Seed_DinhMuc_DanhGia.sql) để nạp sẵn định mức nguyên liệu cho toàn bộ 27 món và dữ liệu đánh giá mẫu.

### Bước 2: Cấu hình chuỗi kết nối
Mở file `Web.config` và cập nhật chuỗi kết nối `BunDauQR` phù hợp với máy chủ SQL Server của bạn:
```xml
<connectionStrings>
  <add name="BunDauQR"
       connectionString="Data Source=.;Initial Catalog=BunDauQR;Integrated Security=True;TrustServerCertificate=True"
       providerName="System.Data.SqlClient" />
</connectionStrings>
```

### Bước 3: Chạy dự án
1. Mở file `BunDauQR.sln` bằng Visual Studio 2022.
2. Nhấn **`F5`** (hoặc `Ctrl + F5`) để biên dịch và chạy ứng dụng trên IIS Express.
3. Truy cập trang đăng nhập nội bộ tại `/NhanVien/DangNhap.aspx` (tài khoản mặc định: `admin`, `nhanvien`, `bep` — vui lòng đổi mật khẩu trong CSDL khi triển khai thực tế).

---

## ☁️ Triển Khai Lên Hosting (Somee)
Xem hướng dẫn chi tiết về biến cấu hình `Web.Release.config`, HTTPS và bảo mật tại [`DEPLOYMENT.md`](DEPLOYMENT.md).

---

## 👨‍💻 Tác Giả
- Dự án đồ án **CDIO4 — Hệ thống Bún Đậu QR**
- GitHub: [@Vydeptrai125](https://github.com/Vydeptrai125)

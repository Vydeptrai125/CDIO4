# Triển khai BunDauQR

## Somee Free cho BunDauQR

Bản **Release** của dự án này dành cho Somee. Visual Studio vẫn chạy Debug bằng kết nối local trong `Web.config`. Bản Release sau publish đặt `PublicBaseUrl` thành `https://bundauqr.somee.com`, dùng database `BunDauQR` trên Somee, giới hạn đăng nhập và chỉ chấp nhận mật khẩu BCrypt. Không chỉnh tệp cấu hình phát triển để triển khai. Trong Visual Studio, dùng **Restore NuGet Packages**, rồi **Publish** → **Folder** → cấu hình **Release**.

### Chuẩn bị database đích

#### Chọn script sau khi kiểm tra Somee

Mở SSMS, kết nối server `BunDauQR.mssql.somee.com`, chọn database **BunDauQR** trong danh sách của cửa sổ query và chạy truy vấn dưới đây. Hai file SQL kiểm tra chính xác tên database, tự quản lý giao dịch và hoàn tác khi gặp lỗi. Dừng website nhận đơn trong lúc nâng cấp và lưu bản sao lưu hoặc bản xuất cấu trúc lẫn dữ liệu của **database hosting** trước khi bắt đầu.

```sql
SELECT DB_NAME() AS DatabaseHienTai, SERVERPROPERTY('ProductVersion') AS SQLVersion;
SELECT s.name AS [Schema], t.name AS [Table]
FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE t.is_ms_shipped = 0
ORDER BY s.name, t.name;
SELECT type_desc AS Loai,
    SUM(CONVERT(bigint,size)) / 128.0 AS DungLuongCapPhatMiB,
    SUM(CONVERT(bigint,FILEPROPERTY(name,'SpaceUsed'))) / 128.0 AS DungLuongDaDungMiB
FROM sys.database_files WHERE type IN (0,1) GROUP BY type_desc;
```

- Nếu đã nhập 13 bảng như mô tả, dùng **`D:\BunDauQR_Somee_Migration.sql`**. Trong SSMS chọn **File → Open → File**, mở đúng file rồi chạy toàn bộ bằng **Execute**. Script kiểm tra cột nền, khóa ngoại và index phiên mở. Nếu báo import thiếu, dừng lại và đối chiếu phần import còn thiếu trước khi chạy lại. Script bảo toàn mã QR, ID và dữ liệu giao dịch. Cột `Topping.MaMon` được đổi tên thành `MaMonCu`, cho phép NULL để tương thích dữ liệu mới và giữ quan hệ cũ. Cột `ChiTietDonHang.ThoiDiemBatDauCheBien` cùng các constraint dư của bản xuất cũ được giữ lại.
- Chỉ khi truy vấn trên trả **không có bảng người dùng**, dùng **`D:\BunDauQR_Somee_Full.sql`**. Script tạo 14 bảng và dữ liệu demo danh mục, món, topping, nguyên liệu và bàn. Bàn demo nhận mã QR mới. Ba tài khoản theo vai trò ở trạng thái chưa cấp mật khẩu, và dữ liệu demo bắt đầu với kho giao dịch, hóa đơn, đánh giá trống.
- Kết quả thành công của script là `BunDauQR / OK`. Nếu gặp lỗi, giữ lại mã lỗi SSMS và kiểm tra nguyên nhân trước khi chạy lại. Migration có thể chạy lại sau khi đã thành công. Hai script chặn khi dung lượng đã dùng gần hạn mức và vẫn chịu giới hạn cấp phát thực tế của Somee.

#### Kiểm tra sau khi chạy

```sql
SELECT DB_NAME() AS DatabaseHienTai,
    OBJECT_ID(N'dbo.DanhGia',N'U') AS BangDanhGia,
    COL_LENGTH(N'dbo.MonAn',N'MaTopping') AS CotMaTopping,
    COL_LENGTH(N'dbo.Topping',N'HinhAnh') AS CotAnhTopping,
    COL_LENGTH(N'dbo.Topping',N'MaMon') AS CotCuPhaiNull;
SELECT COUNT_BIG(*) AS Ban, COUNT(DISTINCT MaQR) AS MaQRDuyNhat FROM dbo.Ban;
SELECT COUNT_BIG(*) AS SoMonBanRieng FROM dbo.MonAn WHERE MaTopping IS NOT NULL;
SELECT COUNT_BIG(*) AS ToppingChuaCoMon
FROM dbo.Topping t WHERE NOT EXISTS (SELECT 1 FROM dbo.MonAn m WHERE m.MaTopping=t.MaTopping);
SELECT t.name AS Bang, i.name AS ChiMuc, i.is_unique, i.is_disabled, i.filter_definition
FROM sys.indexes i JOIN sys.tables t ON t.object_id=i.object_id
WHERE i.name IN (N'UX_PhienBan_MotPhienMo',N'UX_MonAn_ToppingBanRieng',N'IX_DanhGia_TrangThai_ThoiGian');
SELECT name FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1;
SELECT VaiTro, COUNT(*) AS SoTaiKhoan,
    SUM(CASE WHEN TenDangNhap LIKE N'demo[_]codex[_]%' THEN 1 ELSE 0 END) AS Demo,
    SUM(CASE WHEN LEN(MatKhauHash)=60 AND LEFT(MatKhauHash,4) IN ('$2a$','$2b$','$2y$') THEN 1 ELSE 0 END) AS BCrypt
FROM dbo.TaiKhoan GROUP BY VaiTro;
```

Kiểm tra `BangDanhGia` có giá trị, `CotMaTopping` là 4, `CotAnhTopping` là 510, `CotCuPhaiNull` là NULL và `ToppingChuaCoMon` là 0. Đối với Migration, đối chiếu số dòng và mã QR của từng bàn với bản sao lưu. Bản xuất 13 bảng đã rà soát và Full đều có 12 topping trong dữ liệu mẫu. Kiểm tra ba index hoạt động và truy vấn khóa ngoại không trả dòng.

Migration chỉ báo số tài khoản `demo_codex_` và số tài khoản có tham chiếu. Sau khi xác nhận các tài khoản thử không cần đăng nhập, có thể đổi `DECLARE @VoHieuHoaDemo bit = 0` thành `1` trong bản copy của Migration và chạy lại. Tài khoản giữ nguyên ID và vai trò để lưu lịch sử. Khi dùng Full, tạo ba hash BCrypt riêng qua thư viện BCrypt.Net-Next rồi cập nhật `MatKhauHash` cho đúng từng tài khoản trong SSMS. Dùng mỗi mật khẩu riêng đủ mạnh, lưu riêng, rồi thử đăng nhập với từng vai trò qua HTTPS. Giữ hash và mật khẩu ngoài file SQL chia sẻ.

#### Tham chiếu về bản xuất cũ

1. Script xuất từ `qrmenudb` có 13 bảng, lệnh tạo database, đường dẫn tệp local, lệnh `ALTER DATABASE [qrmenudb]` và thiết lập full-text. Với database `BunDauQR` đã tạo sẵn, nên xuất lại từ SSMS bằng **Tasks** → **Generate Scripts** → chọn các bảng ứng dụng → **Advanced** → **Types of data to script** → **Schema and data**. Chọn SQL Server 2022, bật tạo khóa ngoại và chỉ mục, tắt **Script USE DATABASE** nếu tùy chọn hiện sẵn. Kiểm tra file kết quả để loại lệnh cấp máy chủ, đường dẫn tệp local và script xóa dữ liệu, đồng thời giữ khóa và giá trị `MaQR` khi nhập bảng `Ban`.
2. Bản xuất 13 bảng thiếu `dbo.DanhGia` và dùng cấu trúc topping cũ. Source hiện tại cần `dbo.MonAn.MaTopping` và `dbo.Topping.HinhAnh`; bản xuất cũ có `dbo.Topping.MaMon` thay cho quan hệ hiện tại. Nếu database nguồn đang chạy đã có cấu trúc mới, xuất từ đúng database đó, bao gồm bảng `DanhGia`, quan hệ topping và dữ liệu ảnh. Nếu nguồn vẫn dùng cấu trúc cũ, rà soát các khối cập nhật đánh giá, `CapNhatCauTrucTopping` và `CapNhatAnhTopping` sẵn có trong `App_Data/SQLQuery1.sql` trên bản sao riêng trước khi quyết định nhập. Bản Release chỉ kiểm tra cấu trúc và không tự chạy DDL hay tự cập nhật dữ liệu topping khi mở thực đơn. Rà soát đủ bảng và backup trước khi nhập. Website cần cả các file ảnh upload tương ứng với đường dẫn trong dữ liệu.
3. Trong SSMS chọn đích `BunDauQR` trước khi chạy bản script đã rà soát và kiểm tra `SELECT DB_NAME();` trả về `BunDauQR`. Nếu đích đã có dữ liệu, đối chiếu trước và chọn phương án nhập phù hợp để tránh trùng hoặc ghi đè. Sau khi nhập, dùng truy vấn chỉ đọc để so số dòng, kiểm tra các bảng, khóa ngoại và mã QR với nguồn. Đối chiếu cả dung lượng data và log trong control panel. Giữ script và backup ở nơi riêng, ngoài thư mục web.
4. Bản xuất có sáu tài khoản mang hash BCrypt, gồm các biến thể `$2a$` và `$2b$`. Ba tài khoản có tiền tố `demo_codex_` là nhóm cần loại khỏi bản công khai hoặc thu hồi quyền đăng nhập. Rà soát tên, vai trò và chủ sở hữu bằng `SELECT MaTaiKhoan, TenDangNhap, VaiTro FROM dbo.TaiKhoan;`. Giữ tài khoản cần thiết, đổi mật khẩu dùng thử sang giá trị riêng bằng quy trình tạo hash BCrypt đáng tin cậy và đăng nhập xác nhận từng vai trò trước khi phát QR. Với tài khoản thử không còn dùng, ưu tiên thay bằng hash của mật khẩu ngẫu nhiên không chia sẻ nếu tài khoản đã được tham chiếu từ hóa đơn, kho hoặc đánh giá. Chỉ cân nhắc xóa sau khi xác minh khóa ngoại và có backup. Bộ đếm giới hạn đăng nhập dùng bộ nhớ ứng dụng, theo địa chỉ IP và tổ hợp IP–tên đăng nhập. Nếu IIS recycle, bộ đếm và phiên đang mở được tạo lại.

### Điền mật khẩu và upload

1. Mở **`D:\BunDauQR_Somee_Publish\Web.config`**. Trong `<connectionStrings>`, tìm `<add name="ChuoiKetNoi" ...>` và thay duy nhất `__SOMEE_SQL_PASSWORD__` bằng mật khẩu SQL của hosting. Kiểm tra đích là server và database Somee. Giữ cấu hình chứa mật khẩu ngoài source, Git và nội dung chia sẻ. Nếu mật khẩu có ký tự phân cách như dấu chấm phẩy, đặt giá trị Password trong dấu nháy theo cú pháp SQL connection string rồi escape XML. Ví dụ, mã hóa dấu `&` thành `&amp;` và dấu nháy kép trong thuộc tính thành `&quot;`. Nếu báo lỗi chứng chỉ SQL, đối chiếu tên máy chủ và cấu hình TLS với mục **Connection details** hoặc hỗ trợ Somee trước khi đăng nhập.
2. Trong **Somee User Panel** → **Websites** → **bundauqr.somee.com**, chọn ASP.NET **CLR v4.x / .NET Framework 4.8** trên IIS nếu panel cho chọn. Gói nhắm .NET Framework 4.7.2 và chạy trên runtime .NET Framework 4.8. Mở **File Manager**, chọn thư mục gốc của website, rồi tải nội dung trong `D:\BunDauQR_Somee_Publish` với nguyên cấu trúc thư mục. `Web.config`, `Global.asax`, `bin`, `KH`, `Admin`, `img` và các thư mục khác cần nằm ngay tại web root. Khi cập nhật, sao lưu ảnh người dùng đã tải lên và tránh ghi đè ảnh khác nội dung hoặc xóa thư mục đích.
3. Trong User Panel vào **SSL Certificates** → **Free certificate orders** → **Create order**, chọn `bundauqr.somee.com` và chờ Let’s Encrypt xác minh, cấp và gắn chứng chỉ. Bản Release chuyển yêu cầu đọc trang HTTP sang địa chỉ HTTPS đã cấu hình và từ chối POST qua HTTP. Xác nhận chứng chỉ hợp lệ, đường dẫn và query string còn nguyên sau khi chuyển hướng. Nếu HTTPS bị lặp chuyển hướng, đề nghị Somee kiểm tra IIS có nhận kết nối bảo mật trực tiếp cho website. Đặt lịch kiểm tra hết hạn và bấm **Renew** thủ công trước khi chứng chỉ hết hạn.
4. Gói Free giới hạn **150 MB** lưu trữ web, **5 GB/tháng** truyền tải và **30 MB data + 30 MB log** SQL. Theo dõi cả ảnh tải lên, tần suất polling của bếp/phục vụ và tốc độ tăng bảng đơn/hóa đơn. Somee có chèn banner trên gói Free và có quy định về kích thước tệp tải xuống trung bình. Kiểm tra cả giao diện di động với banner sau khi upload.

[Somee Free](https://somee.com/FreeAspNetHosting.aspx) · [Kích hoạt và gia hạn SSL](https://somee.com/Faq) · [Kết nối SQL Server Somee](https://somee.com/DOKA/Help/Article/78/Connecting_to_Your_MS_SQL_Database)

### Xuất lại QR và nghiệm thu từ 4G/5G

1. Mở `https://bundauqr.somee.com/NhanVien/DangNhap.aspx`, đăng nhập quản trị, vào **Quản lý bàn** và dùng **Tải mã QR** hoặc **In mã QR**. QR mới phải trỏ đúng `https://bundauqr.somee.com/KH/Menu.aspx?qr=...`. Có thể giữ nguyên GUID `MaQR` và thay ảnh QR cũ chứa tên miền khác.
2. Trên điện thoại tắt Wi-Fi, bật 4G/5G và dùng camera quét QR của hai bàn. Kiểm tra HTTPS, bàn hiển thị, ảnh món, giỏ hàng và mã QR sai. Lặp lại trên Wi-Fi khác để xác nhận truy cập từ bên ngoài.
3. Dùng dữ liệu nghiệm thu với quyền phù hợp để kiểm tra đăng nhập theo vai trò, giỏ hàng, luồng bếp/phục vụ, hóa đơn, báo cáo và đánh giá. Mở DevTools để kiểm tra WebMethod cùng tên miền, tài nguyên HTTPS, cờ `Secure` / `HttpOnly` và lỗi ứng dụng. Mô phỏng thanh toán theo quy trình đã thống nhất, không chuyển tiền thật. Kiểm tra ngày báo cáo và thời gian hết hạn lượt đối soát trên IIS/SQL của Somee.
4. Bản xuất tham chiếu `bun_dau_thit.jpg` nhưng workspace chưa có tệp mang tên này. Nếu bản dữ liệu cuối vẫn dùng đường dẫn đó, bổ sung ảnh gốc vào `img` hoặc tải ảnh đúng món qua trang quản trị sau khi triển khai.

### Cách nhân viên và khách vào hệ thống

Nếu đang cập nhật bản giao diện mới, dùng nội dung thư mục `D:\BunDauQR_Somee_Publish_UX`. Điền mật khẩu SQL trong `Web.config` của thư mục mới trước khi thay cấu hình trên hosting.

- Lưu `/NhanVien/DangNhap.aspx` trên thiết bị bếp, phục vụ và quản trị. Sau khi đăng nhập, hệ thống mở đúng khu làm việc theo vai trò. Hết phiên hoặc đăng xuất sẽ quay lại trang đăng nhập này.
- QR bàn mở `/KH/Menu.aspx?qr=...`. Link thực đơn không có QR chỉ dùng để xem và chọn món trước. Khách đã quét QR có thể đi giữa thực đơn, giỏ và màn hình gửi món trong cùng phiên trình duyệt. Qua bàn khác hoặc quét lại cho một phiên bàn mới sẽ tạo lại giỏ theo bàn.
- Muốn hạn chế người dùng ảnh QR gửi món từ xa, đặt `RequireTableVisitCode` thành `true` trong `Web.config` trên bản triển khai. Phục vụ vào **Bàn & dọn bàn** → **Mở phiên gọi món** và đưa mã xác nhận trên thẻ bàn cho khách. Khách nhập mã một lần trên mỗi trình duyệt. Dọn bàn sẽ hết hiệu lực mã cũ. Để `false` nếu quán chọn quy trình QR tự phục vụ. QR tĩnh có thể được chụp và chia sẻ khi không yêu cầu mã phiên.
- Thử hai điện thoại tại cùng một bàn. Giỏ và danh sách lượt đã gửi là riêng từng phiên trình duyệt. Các lượt cùng cách trả có thể vào chung hóa đơn đang mở, còn tiền mặt và chuyển khoản theo hóa đơn riêng. Sau khi gửi, mở lại biên nhận để kiểm tra **tiền lượt này**, **tổng hóa đơn** và **còn phải thu**.

## Hướng dẫn cho các phương án khác

Các mục bên dưới áp dụng khi chuyển sang một nhà cung cấp khác. Bản Release hiện mặc định trỏ tới Somee. Nếu dùng nhà cung cấp khác, thay `PublicBaseUrl` và `ChuoiKetNoi` trong cấu hình publish tương ứng trước khi chạy. Với tunnel kết thúc HTTPS ở bên ngoài rồi gửi HTTP vào IIS, xử lý chuyển hướng HTTPS tại tunnel để tránh vòng lặp. Kiểm tra lại cookie và HTTPS trước khi chuyển lưu lượng.

BunDauQR là ứng dụng ASP.NET Web Forms trên .NET Framework 4.7.2, chạy bằng IIS hoặc IIS Express trên Windows. URL trỏ trực tiếp tới các trang `.aspx`. Các trang của nhân viên và bếp gọi WebMethod cùng tên miền để theo dõi trạng thái đơn. Ứng dụng dùng SQL Server qua connection string `ChuoiKetNoi`. Cấu hình phát triển dùng SQL Server LocalDB và tệp trong `App_Data`.

Các tham chiếu `localhost` trong solution và project là binding của Visual Studio. Sau khi đặt `PublicBaseUrl`, mã QR mới dùng địa chỉ HTTPS cấu hình. Link điều hướng, tài nguyên nội bộ và AJAX tiếp tục theo đường dẫn ứng dụng. Google Fonts, Tailwind CDN, ảnh QR và VietQR dùng các dịch vụ HTTPS bên ngoài. Kiểm tra riêng URL ảnh món do người dùng nhập, vì dữ liệu cũ có thể trỏ tới HTTP hoặc địa chỉ LAN.

## Cấu hình URL và chuẩn bị bản publish

1. Trong Visual Studio, mở solution, chọn **Release**, rồi chọn **Build Solution**. Nếu máy thiếu bộ tham chiếu .NET Framework 4.7.2, cài **.NET Framework 4.7.2 targeting pack** qua Visual Studio Installer.
2. Nhấp phải dự án, chọn **Publish** → **Folder**. Chọn một thư mục staging bên ngoài source. Trong **Settings**, chọn **Release** và kiểm tra **Configuration** trước khi publish. Mở `Web.config` trong thư mục publish để xác nhận `customErrors` là `On` và `httpCookies requireSSL` là `true`. Thư mục kết quả có `bin`, các trang, `img`, `Images/MonAn` và tài nguyên tĩnh. Kiểm tra gói upload không chứa `.mdf`, `.ldf` hay bản sao lưu dữ liệu.
3. Khi đã có địa chỉ bên ngoài, đặt khóa sau trong `appSettings` của **Web.config đã publish**. Nếu website được cài dưới thư mục con, ghi cả đường dẫn của thư mục đó.

   ```xml
   <add key="PublicBaseUrl" value="https://ten-mien.example" />
   ```

4. Mở trang quản lý bàn qua HTTPS và tạo, tải hoặc in QR. Liên kết có dạng `https://ten-mien.example/KH/Menu.aspx?qr=...`. Mỗi bàn tiếp tục dùng mã `MaQR` đã lưu. Khi đổi tên miền, in lại các QR cũ để đổi địa chỉ đích. Để trống khóa khi lập trình trên máy cá nhân, khi đó ứng dụng tạo URL theo địa chỉ đang mở. Website khởi động lại khi sửa `Web.config` và các phiên đang nằm trong bộ nhớ sẽ hết hiệu lực. Thực hiện trước khi khách bắt đầu gọi món.
5. Thử mở thực đơn bằng cửa sổ ẩn danh với URL không có QR. Khách xem và chọn món được, còn thao tác gửi món cần QR bàn hợp lệ.

Để demo bằng bản Release đã publish, restore hoặc attach **bản sao thử** vào LocalDB bằng SSMS. Sửa `ChuoiKetNoi` của thư mục publish để trỏ tới tên database thử đã gắn và dùng Windows Authentication. Bản publish không có MDF gắn sẵn. Chạy IIS Express dưới cùng tài khoản Windows đã gắn database, ví dụ từ PowerShell với một thư mục staging riêng.

```powershell
& "${env:ProgramFiles}\IIS Express\iisexpress.exe" /path:"C:\BunDauQR-Staging" /port:52996
```

Mở `/KH/Menu.aspx` để kiểm tra trang khách và đăng nhập. QR bàn luôn trỏ thẳng vào trang này. Nếu cần người dùng mở được URL gốc, có thể cấu hình redirect tại hosting theo đường dẫn đến menu sau khi đã quyết định cách xử lý bàn mặc định.

## Cloudflare Quick Tunnel cho demo

1. Tải `cloudflared` cho Windows. Chạy IIS Express hoặc IIS với bản web có dữ liệu thử. Trong Visual Studio, kiểm tra cổng thực tế ở thuộc tính dự án → **Web**. Cấu hình IIS Express hiện có URL phát triển HTTPS và cổng HTTP 52996. Dùng đúng cổng đang lắng nghe. Nếu cấu hình bản Release, mở trình duyệt qua tunnel để thử đăng nhập với cookie Secure.
2. Mở PowerShell và chạy, thay cổng bằng cổng HTTP nội bộ đang dùng.

   ```powershell
   cloudflared tunnel --url http://localhost:52996
   ```

3. Sao chép địa chỉ HTTPS `trycloudflare.com` được in ra vào `PublicBaseUrl`. Mở quản lý bàn qua địa chỉ đó và lấy QR. Nếu gặp lỗi 502 hoặc 400, kiểm tra origin đang chạy và binding IIS Express. Nếu IIS Express chỉ nhận host `localhost`, thử thêm `--http-host-header localhost` vào lệnh tunnel với cổng tương ứng.
4. Giữ IIS Express hoặc IIS, SQL Server và cửa sổ tunnel chạy suốt buổi demo. Quick Tunnel cấp URL ngẫu nhiên theo phiên chạy. Dùng dữ liệu và tài khoản demo riêng, rồi dừng tunnel sau khi hoàn tất. Với tên miền ổn định trên Cloudflare, dùng named tunnel kèm tên miền quản lý trên Cloudflare.

[Cloudflare Quick Tunnels](https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/) · [Tải cloudflared](https://developers.cloudflare.com/tunnel/downloads/) · [Tham số origin](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/configure-tunnels/origin-parameters/)

## ngrok Free cho demo có QR ổn định

1. Tạo tài khoản Free, cài agent Windows và cấu hình authtoken theo Dashboard trên máy demo. Giữ authtoken ngoài source và gói publish.
2. Chạy website trên Windows. Mở PowerShell và chuyển tiếp cổng origin.

   ```powershell
   ngrok http 52996
   ```

   Nếu IIS Express chỉ nhận host `localhost`, dùng Traffic Policy theo trang **HTTP/S Agent Endpoints** để đổi header Host trước khi ngrok gửi request tới IIS Express.

3. Kiểm tra agent hiển thị HTTPS trên dev domain được cấp. Dùng địa chỉ đó cho `PublicBaseUrl`. Giữ máy demo, SQL Server và agent chạy trong thời gian sử dụng.
4. Thử bằng trình duyệt mới trên điện thoại. Gói Free có trang xác nhận truy cập cho lưu lượng trình duyệt. Gói cũng giới hạn 20.000 HTTP request mỗi tháng tại thời điểm rà soát. Một tab bếp hoặc phục vụ gọi API mỗi 3–4 giây có thể tạo khoảng 900–1.200 request mỗi giờ. Chủ động đóng các tab demo khi xong.

[Cài ngrok trên Windows](https://ngrok.com/download/windows) · [Dev domain](https://ngrok.com/docs/gateway/domains/) · [Giới hạn gói Free](https://ngrok.com/docs/pricing-limits/) · [HTTP/S Agent Endpoints](https://ngrok.com/docs/gateway/endpoints/http)

## MonsterASP.NET Free cho website chạy độc lập

1. Trong control panel, tạo website và SQL Server database trên gói Free. Trong phần **Scripting**, chọn **.NET Framework 4.x** cho website. Đây là phương án có thể phục vụ khi PC cá nhân tắt. Gói Free có hạn mức tài nguyên, có thể dừng ứng dụng khi nhàn rỗi và cần tự sao lưu dữ liệu.
2. Restore bản sao database theo quy trình bên dưới. Lấy **local connection string** từ control panel và cài cho tên `ChuoiKetNoi` trên bản publish. Giữ cấu hình bí mật trong nơi lưu riêng có kiểm soát truy cập. Xác nhận bản publish trỏ tới tên database đích thay vì `AttachDbFilename` hoặc `(LocalDB)`. Xác nhận mã hóa kết nối SQL theo cấu hình của nhà cung cấp và giữ **Remote access** của database ở trạng thái tắt. Website trên hosting kết nối SQL qua mạng nội bộ của nhà cung cấp.
3. Upload bản staging bằng chức năng triển khai trong control panel. Với Visual Studio, có thể dùng **Publish** → **Import Profile** nếu panel cấp profile phù hợp. Nếu đã chỉnh `Web.config` ở bước staging, triển khai chính thư mục đó theo phương thức upload của panel. Nếu publish trực tiếp bằng profile, xác nhận profile không ghi đè URL hoặc kết nối SQL với giá trị phát triển. Giữ tùy chọn xóa tệp đích tắt khi cập nhật để bảo toàn ảnh đã tải lên hosting. Profile có thông tin đăng nhập cần được giữ ngoài source.
4. Sau khi upload, liên hệ hỗ trợ MonsterASP.NET để kích hoạt HTTPS cho subdomain Free theo hướng dẫn gói. Kiểm tra chứng chỉ, cấu hình chuyển hướng HTTP sang HTTPS, đặt `PublicBaseUrl` thành địa chỉ HTTPS vừa xác nhận và thử lại cả hai địa chỉ trước khi in QR.
5. Kiểm tra thư mục `Images/MonAn` có quyền đọc và quyền ghi cho ứng dụng nếu dùng chức năng tải ảnh món. Dùng URL HTTPS cho dữ liệu ảnh lấy từ nguồn bên ngoài. Kiểm tra thời gian mở lại sau khi hosting nhàn rỗi và đối chiếu múi giờ của IIS/SQL khi kiểm thử báo cáo gần nửa đêm.

[Công nghệ hỗ trợ](https://help.monsterasp.net/getting-started/first-steps/supported-technologies) · [Gói Free và Premium](https://help.monsterasp.net/getting-started/first-steps/free-vs-premium) · [Triển khai website](https://help.monsterasp.net/websites/deploy) · [Địa chỉ kết nối SQL nội bộ](https://help.monsterasp.net/databases/mssql/remote-access)

### Chuyển database bằng SQL Server Management Studio

1. Mở SSMS trên Windows. Kết nối đúng SQL instance và xác nhận chính xác database đang được ứng dụng hiện tại dùng. Với LocalDB, chạy SSMS bằng tài khoản Windows đã dùng để chạy ứng dụng. Kiểm tra file trên đĩa và tên database theo kết nối hiện có trước khi sao lưu.
2. Trong **Object Explorer**, nhấp phải database → **Tasks** → **Back Up**. Chọn **Full** và **Copy-only backup** nếu tùy chọn hiện sẵn, rồi ghi ra `.bak` ở thư mục riêng an toàn. Kiểm tra quyền đọc file, dung lượng, khả năng restore và phiên bản máy chủ đích. SQL Server đích cần tương thích với phiên bản đã tạo bản sao.
3. Nếu dữ liệu hiện tại là dữ liệu thật, dùng bản sao thử đã loại bỏ thông tin nhạy cảm để nghiệm thu trước. Giữ `.bak` gốc ngoài web root và ngoài source. Trong control panel vào **Databases** → **database đích trống dành riêng cho lần triển khai** → **Backups** → **Upload BAK file**. Chọn **Restore** ở dòng bản sao vừa tải, giữ tùy chọn **Create a safety backup** bật và theo dõi **Backup jobs**. Restore thay thế dữ liệu đích. Quy trình này giữ bảng, dữ liệu và `MaQR` trong bản sao. Các script khởi tạo/reset của dự án chỉ dành cho cơ sở dữ liệu thử riêng.
4. Đối chiếu số dòng và một số bản ghi mẫu giữa nguồn và đích cho bàn, mã QR, thực đơn, đơn, hóa đơn. Dùng truy vấn chỉ đọc để xác nhận các khóa ngoại và các mã bàn. Xác minh ảnh upload được chuyển cùng dữ liệu đường dẫn. Trước khi chuyển chính thức, chốt thời điểm dừng ghi ở bản cũ, tạo bản sao lưu cuối và kiểm tra lại bản mới trước khi phát QR. Nếu rollback sau khi khách đã đặt món trên bản mới, cần đối soát đơn và hóa đơn phát sinh trước khi đổi lại để bảo toàn dữ liệu.

[Xuất SQL Server database](https://help.monsterasp.net/databases/mssql/export-local-database) · [Restore từ bản sao lưu](https://help.monsterasp.net/databases/mssql/restore)

## Nghiệm thu từ Internet

Thực hiện trên bản demo có dữ liệu riêng trước. Bản Release yêu cầu hash BCrypt và có giới hạn số lần thử đăng nhập. Rà soát lại tài khoản và quyền của nhân viên, bếp và quản trị trên database đích. Quản lý bàn tải ảnh QR qua dịch vụ HTTPS bên ngoài, có nhận URL đích chứa mã QR bàn để sinh ảnh. Giữ các cổng SQL Server và LocalDB nội bộ. Các điểm kiểm tra dưới đây dùng dữ liệu thử và giao dịch mô phỏng.

| Hạng mục | Cách xác nhận |
| --- | --- |
| QR và bàn | Dùng camera trên điện thoại qua 4G/5G và Wi-Fi khác, quét QR của hai bàn. Kiểm tra thanh địa chỉ là HTTPS, mã bàn hiển thị đúng, mã sai được xử lý như hiện tại và mỗi giỏ hàng đi đúng bàn. |
| Tài nguyên | Mở DevTools → Network, kiểm tra CSS, JavaScript, ảnh món, QR, font và URL AJAX. Kiểm tra không có failed request hoặc mixed content trên các trang sử dụng chúng. Kiểm tra cả ảnh món do quản trị tải lên. |
| Phiên và phân quyền | Kiểm tra `ASP.NET_SessionId` và cookie xác thực có `HttpOnly` và `Secure` trên HTTPS. Đăng nhập, tải lại và đăng xuất trên điện thoại. Xác nhận khách, bếp, phục vụ và quản trị chỉ mở được trang/API đúng vai trò. Thử ở cửa sổ ẩn danh để tách phiên. |
| Gọi món | Thêm món, ghi chú, đổi số lượng và gửi. Xác nhận đơn tới bếp đúng bàn, bếp chuyển trạng thái, phục vụ xác nhận món và các trang tự cập nhật. |
| Thanh toán và báo cáo | Thử tạo hóa đơn tiền mặt và xác nhận thu tiền. Thử mở QR chuyển khoản trong môi trường demo và mô phỏng xác nhận theo thao tác hiện có. Kiểm tra hóa đơn, trạng thái bàn, thao tác dọn bàn và số liệu báo cáo theo ngày. |
| Khởi động lại và liên kết cũ | Kiểm tra QR vẫn tới đúng bàn sau khi đổi máy mạng hoặc restart dịch vụ với tên miền ổn định, rồi mở lại phiên trên điện thoại nếu ứng dụng đã restart. Kiểm tra ngrok và Cloudflare sau khi đóng/mở agent. |

Chỉ phát QR cho khách sau khi kiểm tra đường dẫn thực tế từ mạng ngoài. Tên miền tunnel có thể dùng cho demo. Với vận hành khi tắt máy cá nhân, dùng bản hosting và SQL Server của nhà cung cấp sau khi hoàn tất nghiệm thu và rà soát đăng nhập.

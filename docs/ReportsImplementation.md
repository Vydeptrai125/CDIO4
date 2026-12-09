# Báo cáo thống kê Bún Đậu Gia Lai

## Truy cập và sử dụng

Đăng nhập từ **Menu khách** bằng tài khoản có vai trò `Admin`, sau đó chọn **Báo cáo thống kê** trong sidebar quản trị. Đường dẫn là `/Admin/BaoCaoThongKe.aspx`. Trang mặc định hiển thị 7 ngày qua. Chọn kỳ và bấm **Áp dụng** để tính lại doanh thu, số đơn và bảng món bán chạy. Tỷ lệ phủ bàn phản ánh trạng thái hiện tại. Hoạt động gần đây có bộ lọc riêng và lấy 15 ngày lịch gần nhất, tính cả hôm nay.

Bấm vào một mục thanh toán để xem biên lai. Có thể đóng bằng nút đóng, phím Escape hoặc bấm bên ngoài hộp thoại. **In biên lai** mở hộp thoại in của trình duyệt từ trang biên lai.

## Kiến trúc và luồng xử lý

`BunDauQR.sln` chứa một dự án ASP.NET Web Forms chạy .NET Framework 4.7.2. Trang dùng `Admin.Master` cùng sidebar, breadcrumb, header, Tailwind, Be Vietnam Pro, Plus Jakarta Sans và Material Symbols hiện có. Module truy cập SQL Server LocalDB qua ADO.NET bằng `XuLy.MoKetNoi()` và cấu hình `ChuoiKetNoi`.

Hai endpoint kiểm tra phiên đăng nhập và vai trò `Admin` trước khi lấy dữ liệu. Khách được chuyển về Menu, vai trò khác nhận HTTP 403. Bộ lọc gửi biểu mẫu, chuyển về URL GET rồi xác thực phạm vi trước khi truy vấn. Truy vấn dùng tham số có kiểu, tổng hợp tại SQL Server và trả nhiều tập kết quả trên một kết nối. Chi tiết hóa đơn chỉ được lấy khi người dùng mở. Các trang chỉ đọc dữ liệu.

Các khóa liên kết chính là `DonHang.MaPhien → PhienBan.MaPhien → Ban.MaBan`, `ChiTietDonHang.MaDonHang → DonHang.MaDonHang`, `ChiTietDonHang.MaMon → MonAn.MaMon`, `ChiTietDonHangTopping.MaChiTiet → ChiTietDonHang.MaChiTiet` và `GiaoDichThanhToan.MaDonHang → DonHang.MaDonHang`. Nhật ký kho liên kết theo mã nguyên liệu và, nếu có, mã tài khoản. Các nguồn đã được đối chiếu với schema trong `App_Data/SQLQuery1.sql` và bảng trong bản sao MDF.

## Nguồn dữ liệu và công thức

| Chỉ số | Cách tính |
| --- | --- |
| Doanh thu và số đơn đã trả | Lấy `DonHang` ở trạng thái `DaThanhToan` theo `ThoiGianThanhToan`. Cộng `TongTien` và đếm theo mã đơn. Một đơn có thể có nhiều dòng giao dịch nên doanh thu lấy trực tiếp từ đơn. Đơn tạo trong kỳ đã đánh dấu thanh toán nhưng thiếu thời điểm thanh toán được ghi chú riêng. |
| So sánh kỳ trước | Kỳ ngay trước kỳ chọn có cùng số ngày lịch. Tỷ lệ = (doanh thu kỳ này − doanh thu kỳ trước) / doanh thu kỳ trước × 100. Nếu kỳ trước bằng 0, thẻ hiển thị thông tin này. |
| Tổng số đơn và giá trị trung bình | Tổng số đơn đếm theo `ThoiGianTao`, loại trạng thái `DaHuy`. Giá trị trung bình bằng doanh thu chia số đơn đã trả trong kỳ thanh toán. Mẫu số bằng 0 cho kết quả 0 đ. Đơn tạo trước kỳ và trả trong kỳ thuộc tập doanh thu của kỳ. |
| Tỷ lệ phủ bàn | Số bàn `DangDung` chia tổng bàn có `DaXoa = 0`. Tổng bàn bằng 0 cho kết quả 0%. Giá trị chưa thu cộng `TongTien` của các đơn `Nhap` hoặc `ChoThanhToan` thuộc phiên `Mo` của bàn hợp lệ. |
| Số khách trung bình | Cơ sở dữ liệu chưa lưu số khách theo đơn hoặc phiên. Thẻ hiển thị trạng thái thiếu dữ liệu và số lượt khách chưa xác định được. |
| Biểu đồ | Tổng hợp cùng tập đơn đã trả theo thời gian và phương thức `TienMat`, `ChuyenKhoan`. Dữ liệu thiếu mã phương thức được thể hiện riêng khi có doanh thu tương ứng. Tổng trên biểu đồ và thẻ lấy từ cùng kết quả tổng hợp. |
| Top 10 món | Từ đơn đã trả trong kỳ, bỏ dòng món hủy. Nhóm theo mã món và cộng số lượng. Doanh thu trước thuế của món bằng tổng `SoLuong × (DonGia + giá topping lưu theo dòng)`. Sắp xếp theo số lượng giảm dần rồi mã món tăng dần. Nếu chưa có món bán trong kỳ, hiển thị số phần đã gọi của đơn `ChoThanhToan`, lọc theo ngày tạo đơn và bỏ món hủy. Bảng chờ thanh toán chỉ hiển thị số lượng. |
| Hoạt động gần đây | Gộp đơn đã trả và dòng `LichSuKho` loại `NhapKho`. Sắp xếp mới nhất trước, 20 mục mỗi trang. Tiền nhập bằng số lượng thay đổi nhân đơn giá đã ghi. Trường hợp thiếu đơn giá được ghi rõ. |
| Biên lai | Mã hiển thị `HD-<MaDonHang>`. Tổng thanh toán lấy từ `DonHang.TongTien`. Tổng tiền hàng cộng thành tiền của món hợp lệ và topping theo đơn giá giao dịch. Mã giao dịch lấy từ các bản ghi `ThanhCong` khi có. Schema chưa lưu thuế và giảm giá riêng tại thời điểm giao dịch, nên phần chênh lệch được trình bày riêng để đối chiếu. |

Các bộ lọc gồm Hôm nay, Hôm qua, 7 ngày qua, 30 ngày qua, Tháng này và tùy chỉnh. Tháng này tính từ ngày đầu tháng đến hôm nay. Tùy chỉnh yêu cầu đủ hai ngày theo định dạng `yyyy-MM-dd`, ngày bắt đầu không sau ngày kết thúc và kỳ trước nằm trong phạm vi SQL `DATETIME`. Mốc truy vấn bắt đầu lúc 00:00 ngày đầu và kết thúc ngay trước 00:00 ngày kế tiếp ngày cuối. Đồng hồ `CURRENT_TIMESTAMP` của SQL Server phù hợp với cách ứng dụng ghi thời điểm tạo đơn và nhật ký kho. Biểu đồ dùng mốc giờ khi kỳ dài tối đa hai ngày, mốc ngày đến 90 ngày và nhóm nhiều ngày cho kỳ dài hơn.

## Đối chiếu tài liệu tham chiếu

| Tài liệu Word và sơ đồ | Reports.html | Hệ thống hiện tại | Quyết định và lý do |
| --- | --- | --- | --- |
| Lọc hợp lệ, tính lại dữ liệu, đổi trục giờ hoặc ngày | Sáu lựa chọn, hai trường ngày, nút Áp dụng | Thời gian lưu dạng giờ địa phương của SQL Server | Kiểm tra phía máy chủ và tính lại toàn bộ chỉ số theo kỳ. Bàn và hoạt động có phạm vi ghi riêng. |
| Cộng các hóa đơn thanh toán thành công | Thẻ doanh thu, so sánh, biểu đồ phân loại | `DonHang` có tổng, trạng thái, thời điểm và phương thức. Giao dịch chuyển khoản có thể có nhiều dòng mỗi đơn. | Lấy doanh thu theo đơn đã xác nhận, tiền mặt và chuyển khoản theo giá trị lưu. |
| Tổng số đơn, trung bình mỗi đơn | Tổng đơn, giá trị trung bình và số khách | Có thời điểm tạo, thời điểm trả và trạng thái hủy. Schema thiếu số khách. | Đếm theo thời điểm tạo và dùng tập đơn đã trả cho trung bình. Giữ thẻ số khách ở trạng thái thiếu dữ liệu. |
| Tỷ lệ phủ bàn, giá trị đang phục vụ | Số bàn, thanh tiến trình, giá trị phục vụ | `Ban`, `PhienBan`, `DonHang` có trạng thái hiện tại. | Dùng trạng thái bàn và đơn thật. Ghi rõ giá trị đang phục vụ là số tiền chưa thu. |
| Top 10 món theo lượng, có ảnh và doanh thu | Bảng xếp hạng với ảnh món mẫu | Menu có ảnh, chi tiết đơn và topping có giá thời điểm đặt. | Nhóm theo mã món để giữ thứ hạng ổn định. Lấy ảnh Menu hoặc biểu tượng thay thế. Khi chưa có món từ đơn đã trả và có đơn chờ thanh toán, khu vực này hiển thị **Top 10 món được gọi**. |
| Xem thanh toán online và nhập kho 15 ngày, cập nhật theo thời gian thực | Danh sách, ba bộ lọc, bấm xem hóa đơn | Có thanh toán tiền mặt, chuyển khoản và `LichSuKho`. Chưa có luồng đẩy sự kiện báo cáo. | Hiển thị cả hai phương thức đã xác nhận, cập nhật khi tải và phân trang theo thời gian. |
| Xem và in hóa đơn, nghiệp vụ cập nhật trạng thái thuộc quản lý hóa đơn | Popup biên lai, VAT và mã giao dịch minh họa | Đơn lưu tổng đã tính, chưa có ảnh chụp mức thuế hay thiết bị POS tích hợp. Quản lý thanh toán đã có trang riêng để ghi nhận khoản thu. | Trang biên lai có kiểm tra quyền riêng, hỗ trợ in qua trình duyệt và được dùng chung với Quản lý thanh toán. Báo cáo chỉ đọc giao dịch đã xác nhận. |
| Trả về thông tin khi kỳ trống | Nút chuyển sang dữ liệu trống giả lập | Kỳ có thể thực sự không phát sinh bản ghi hoặc truy vấn có thể thất bại. | Hiển thị số 0, trạng thái thiếu dữ liệu và lỗi HTTP 503 riêng. Để thử giao diện trống, đặt `BUNDAUQR_REPORT_TEST_MODE=1` trong tiến trình chạy IIS Express cục bộ. Chế độ này vẫn yêu cầu Admin. |

## Giao diện và phạm vi tệp

Banner dùng cùng gradient, khoảng cách và kiểu tiêu đề của trang kho. Chỉ số, bảng và bộ lọc dùng màu, bo góc và font Admin. Biểu đồ Canvas hỗ trợ rê chuột, chạm và phím mũi tên, dùng dữ liệu từ máy chủ và chạy bằng JavaScript của module. Trên màn hình hẹp, các nhóm chuyển sang một cột và vùng bảng có cuộn riêng.

| Tệp | Thay đổi |
| --- | --- |
| `Admin/BaoCaoThongKe.aspx` | Trang báo cáo dùng Admin Master, gồm CSS và JavaScript của trang. |
| `Admin/BaoCaoThongKe.aspx.cs` | Xác thực quyền, chuẩn hóa bộ lọc và xử lý trang báo cáo. |
| `Admin/BaoCaoThongKe.DuLieu.cs` | Kiểu dữ liệu, quy tắc kỳ và truy vấn ADO.NET. Visual Studio nhóm tệp dưới trang báo cáo. |
| `Admin/ChiTietHoaDonBaoCao.aspx`, `Admin/ChiTietHoaDonBaoCao.aspx.cs` | Web Form biên lai, code-behind riêng và phần in trong trang. |
| `Admin/Admin.Master` | Thêm liên kết sidebar và dùng cơ chế nhận diện mục đang mở. |
| `BunDauQR.csproj` | Khai báo Web Forms và nhóm các tệp mã nguồn liên quan. |
| `App_Data/SQLQuery1.sql`, `SQLNEW.txt` | Khai báo các tùy chọn phiên SQL Server cần cho chỉ mục lọc. |
| `docs/ReportsImplementation.md` | Tài liệu tích hợp và nghiệm thu. |

## Build và nghiệm thu

- Build solution bằng MSBuild Visual Studio 2022. Kiểm tra cú pháp JavaScript bằng `node --check`.
- Chạy IIS Express với bản sao riêng của MDF. Bản sao lúc đầu có 4 bàn hợp lệ, 27 món và 0 đơn đã thanh toán. Dữ liệu bổ sung để kiểm thử chỉ được ghi vào bản sao này.
- Đối chiếu truy vấn SQL với kết quả Chromium. Kỳ Hôm nay có 162.000 đ từ 2 đơn đã trả, trung bình 81.000 đ, 5 đơn tạo trong kỳ và 2/5 bàn đang dùng. Tổng kỳ 7 ngày là 216.000 đ. Kết quả còn kiểm tra giao dịch lúc 23:59:59.997 ở ngày cuối, giao dịch bắt đầu ngày kế tiếp, đơn hủy, dòng món hủy, đơn chờ trả, đơn thiếu thời điểm thanh toán và kỳ trước bằng 0.
- Kiểm tra truy cập sidebar, chuyển hướng khi chưa đăng nhập, quyền Admin, HTTP 403 cho nhân viên, cả sáu bộ lọc, ngày tùy chỉnh sai, biểu đồ theo ngày và giờ, dữ liệu trống, lọc hoạt động và xem hóa đơn. Kiểm tra nút in gọi chức năng in từ biên lai, rồi tạo bản in Chromium để xác nhận nội dung chỉ có biên lai. Chưa thử với máy in vật lý.
- Tắt kết nối của database bản sao để xác nhận cả báo cáo và biên lai trả HTTP 503 với thông báo phù hợp. Khi đưa database trở lại trạng thái trực tuyến, báo cáo tải lại được sau khi nhóm kết nối ADO.NET thiết lập lại kết nối.
- Chạy một tiến trình IIS Express với chế độ kiểm thử tắt. Tham số `empty=1` vẫn trả số liệu thật của bản sao và trang ẩn nút thử. Kỳ tùy chỉnh dài xác nhận số nhóm không quá 90 và tổng biểu đồ bằng tổng doanh thu.
- Kiểm tra trình duyệt ở 1920 × 1080, 1440 × 900, 1366 × 768, 768 × 1024 và 390 × 844. Đối chiếu trực quan banner, sidebar và header với trang kho, kiểm tra cuộn ngang của trang và phần hiển thị số tiền.
- Kiểm tra hồi quy chỉ đọc cho đăng nhập, đăng xuất, danh mục, Menu, bàn/QR, kho, đánh giá và trang thanh toán khách. Ở lần nghiệm thu báo cáo ban đầu, trang đích của liên kết `/Admin/QuanLyThanhToan.aspx` còn thiếu. Module Quản lý thanh toán được bổ sung sau đó, dùng chung biên lai và cập nhật trạng thái đơn mà báo cáo đọc.
- Workspace không chứa metadata Git nên không lấy được `git diff`. Phạm vi chỉnh sửa được đối chiếu theo các tệp liệt kê ở trên.

### Kiểm tra sau khi chỉnh cấu trúc

- Truy vấn chỉ đọc trên MDF đang dùng xác nhận kỳ mặc định có một đơn `ChoThanhToan`, hai dòng món hợp lệ với tổng ba phần và chưa phát sinh đơn đã thanh toán.
- Tái hiện lỗi SQL Server 1934 khi chạy script bằng `sqlcmd` với tùy chọn phiên mặc định. Sau khi bổ sung tùy chọn phiên, `SQLQuery1.sql` và phần tạo bảng, dữ liệu của `SQLNEW.txt` chạy thành công trên hai database trống. Cả hai có hai chỉ mục lọc và đủ 27 món. Phần reset database của `SQLNEW.txt` nằm ngoài phép thử.
- Kiểm tra MSBuild và cú pháp JavaScript sau khi đưa CSS, JavaScript vào từng Web Form. Chromium xác nhận bảng chờ hiển thị 3 phần, bỏ dòng món hủy và kỳ trống không có dòng. Khi đơn trong database thử nghiệm được xác nhận thanh toán, bảng chuyển sang số đã bán và biểu đồ có tổng 143.000 đ, đúng số tiền của đơn. Mở biên lai, bấm in và đóng bằng Escape đều hoạt động.

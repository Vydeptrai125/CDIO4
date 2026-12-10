using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace BunDauQR.Admin
{
    public sealed class DongThanhToan
    {
        public long Ma;
        public string Ban, PhuongThuc, TrangThai;
        public DateTime NgayTao;
        public decimal Tong;
        public decimal DaDoiSoat;
        public bool PhienMo;
        public decimal TienCanHoan => DaDoiSoat > Tong ? DaDoiSoat - Tong : 0;
    }

    public sealed class KhoanChuyen
    {
        public string Ma, TrangThai;
        public decimal SoTien;
        public DateTime HetHan;
        public bool QuaHan;
    }

    public sealed class TrangThaiThanhToan
    {
        public const int SoDongMoiTrang = 20;
        public long SoCho, SoDaTra, SoCanHoan;
        public bool ConTrang;
        public DongThanhToan HoaDon;
        public decimal DaDoiSoat;
        public bool ConDonMo;
        public bool ConMonChuaPhucVu;
        public readonly List<DongThanhToan> DanhSach = new List<DongThanhToan>();
        public readonly List<KhoanChuyen> CacKhoan = new List<KhoanChuyen>();
    }

    internal static class QuanLyThanhToanDuLieu
    {
        internal static TrangThaiThanhToan Doc(string loc, string tim, long maTim, int trang, long maDon)
        {
            var data = new TrangThaiThanhToan();
            using (var cn = XuLy.MoKetNoi())
            using (var cmd = new SqlCommand(@"
SELECT COUNT_BIG(CASE WHEN d.TrangThai = N'ChoThanhToan' THEN 1 END),
       COUNT_BIG(CASE WHEN d.TrangThai = N'DaThanhToan' THEN 1 END),
       COUNT_BIG(CASE WHEN COALESCE(gt.DaThu, 0) > d.TongTien THEN 1 END)
FROM dbo.DonHang d
OUTER APPLY (
    SELECT SUM(g.SoTien) AS DaThu
    FROM dbo.GiaoDichThanhToan g
    WHERE g.MaDonHang = d.MaDonHang AND g.TrangThai = N'ThanhCong'
) gt
WHERE d.TrangThai IN (N'ChoThanhToan', N'DaThanhToan');

SELECT d.MaDonHang, b.TenBan, d.PhuongThuc, d.TrangThai, d.ThoiGianTao, d.TongTien,
       CONVERT(bit, CASE WHEN p.TrangThai = N'Mo' AND b.DaXoa = 0 THEN 1 ELSE 0 END),
       COALESCE(gt.DaThu, 0)
FROM dbo.DonHang d
JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
JOIN dbo.Ban b ON b.MaBan = p.MaBan
OUTER APPLY (
    SELECT SUM(g.SoTien) AS DaThu
    FROM dbo.GiaoDichThanhToan g
    WHERE g.MaDonHang = d.MaDonHang AND g.TrangThai = N'ThanhCong'
) gt
WHERE d.TrangThai IN (N'ChoThanhToan', N'DaThanhToan')
  AND (@loc = N'all'
       OR (@loc = N'CanHoanTien' AND COALESCE(gt.DaThu, 0) > d.TongTien)
       OR d.TrangThai = @loc)
  AND (@tim = N'' OR d.MaDonHang = @maTim OR CHARINDEX(@tim, b.TenBan) > 0)
ORDER BY d.ThoiGianTao DESC, d.MaDonHang DESC
OFFSET @boQua ROWS FETCH NEXT @soDong ROWS ONLY;

SELECT d.MaDonHang, b.TenBan, d.PhuongThuc, d.TrangThai, d.ThoiGianTao, d.TongTien,
       CONVERT(bit, CASE WHEN p.TrangThai = N'Mo' AND b.DaXoa = 0 THEN 1 ELSE 0 END),
       COALESCE((SELECT SUM(g.SoTien) FROM dbo.GiaoDichThanhToan g
                 WHERE g.MaDonHang = d.MaDonHang AND g.TrangThai = N'ThanhCong'), 0),
       CONVERT(bit, CASE WHEN EXISTS (SELECT 1 FROM dbo.DonHang x WHERE x.MaPhien = d.MaPhien
                    AND x.TrangThai IN (N'Nhap', N'ChoThanhToan')) THEN 1 ELSE 0 END),
       CONVERT(bit, CASE WHEN EXISTS (
           SELECT 1 FROM dbo.DonHang x JOIN dbo.ChiTietDonHang c ON c.MaDonHang = x.MaDonHang
           WHERE x.MaPhien = d.MaPhien AND x.TrangThai = N'DaThanhToan'
             AND c.TrangThai IN (N'ChoCheBien', N'DangCheBien', N'SanSangPhucVu')) THEN 1 ELSE 0 END)
FROM dbo.DonHang d
JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
JOIN dbo.Ban b ON b.MaBan = p.MaBan
WHERE d.MaDonHang = @ma AND d.TrangThai IN (N'ChoThanhToan', N'DaThanhToan');

SELECT MaGiaoDich, TrangThai, SoTien, HetHanLuc,
       CONVERT(bit, CASE WHEN HetHanLuc <= CURRENT_TIMESTAMP THEN 1 ELSE 0 END)
FROM dbo.GiaoDichThanhToan
WHERE MaDonHang = @ma
ORDER BY ThoiGianTao DESC, MaGiaoDich DESC;", cn))
            {
                cmd.Parameters.Add("@loc", SqlDbType.NVarChar, 20).Value = loc;
                cmd.Parameters.Add("@tim", SqlDbType.NVarChar, 50).Value = tim;
                cmd.Parameters.Add("@maTim", SqlDbType.BigInt).Value = maTim;
                cmd.Parameters.Add("@boQua", SqlDbType.BigInt).Value = (long)(trang - 1) * TrangThaiThanhToan.SoDongMoiTrang;
                cmd.Parameters.Add("@soDong", SqlDbType.Int).Value = TrangThaiThanhToan.SoDongMoiTrang + 1;
                cmd.Parameters.Add("@ma", SqlDbType.BigInt).Value = maDon;
                using (var rd = cmd.ExecuteReader())
                {
                    rd.Read();
                    data.SoCho = rd.GetInt64(0);
                    data.SoDaTra = rd.GetInt64(1);
                    data.SoCanHoan = rd.GetInt64(2);
                    rd.NextResult();
                    while (rd.Read())
                    {
                        if (data.DanhSach.Count == TrangThaiThanhToan.SoDongMoiTrang)
                        {
                            data.ConTrang = true;
                            break;
                        }
                        data.DanhSach.Add(DocDong(rd));
                    }
                    rd.NextResult();
                    if (rd.Read())
                    {
                        data.HoaDon = DocDong(rd);
                        data.ConDonMo = rd.GetBoolean(8);
                        data.ConMonChuaPhucVu = rd.GetBoolean(9);
                    }
                    rd.NextResult();
                    while (data.HoaDon != null && rd.Read())
                    {
                        var khoan = new KhoanChuyen
                        {
                            Ma = rd.GetString(0), TrangThai = rd.GetString(1), SoTien = rd.GetDecimal(2),
                            HetHan = rd.GetDateTime(3), QuaHan = rd.GetBoolean(4)
                        };
                        data.CacKhoan.Add(khoan);
                        if (khoan.TrangThai == "ThanhCong") data.DaDoiSoat += khoan.SoTien;
                    }
                }
            }
            return data;
        }

        private static DongThanhToan DocDong(SqlDataReader rd)
        {
            return new DongThanhToan
            {
                Ma = rd.GetInt64(0), Ban = rd.GetString(1), PhuongThuc = rd.IsDBNull(2) ? null : rd.GetString(2),
                TrangThai = rd.GetString(3), NgayTao = rd.GetDateTime(4), Tong = rd.GetDecimal(5),
                PhienMo = rd.GetBoolean(6), DaDoiSoat = rd.GetDecimal(7)
            };
        }

        internal static string XuLyHoaDon(long ma, int nhanVien, string thaoTac, decimal tongHienThi,
            string maGiaoDich, decimal tienNhan)
        {
            using (var cn = XuLy.MoKetNoi())
            using (var tx = cn.BeginTransaction())
            using (var cmd = new SqlCommand(@"
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE MaTaiKhoan = @nhanVien AND VaiTro IN (N'Admin', N'NhanVien'))
    THROW 51001, N'Tài khoản không còn quyền xử lý thanh toán.', 1;

DECLARE @ban int, @phien uniqueidentifier, @tt nvarchar(20), @pt nvarchar(20),
        @tong decimal(18,0), @daNhan decimal(38,0), @luc datetime;
SELECT @phien = d.MaPhien, @ban = p.MaBan
FROM dbo.DonHang d JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
WHERE d.MaDonHang = @ma;

-- Cùng thứ tự khóa với GuiDonChoBep: khóa bàn trước khi đọc lại đơn.
IF NOT EXISTS (SELECT 1 FROM dbo.Ban WITH (UPDLOCK, HOLDLOCK) WHERE MaBan = @ban AND DaXoa = 0)
    THROW 51002, N'Không tìm thấy bàn của hóa đơn.', 1;

SELECT @tt = TrangThai, @pt = PhuongThuc, @tong = TongTien
FROM dbo.DonHang WITH (UPDLOCK) WHERE MaDonHang = @ma AND MaPhien = @phien;
IF @tt IS NULL
    THROW 51003, N'Hóa đơn đã thay đổi. Vui lòng tải lại.', 1;

SET @luc = CURRENT_TIMESTAMP;
IF @thaoTac = N'refund'
BEGIN
    SELECT @daNhan = COALESCE(SUM(SoTien), 0)
    FROM dbo.GiaoDichThanhToan WHERE MaDonHang = @ma AND TrangThai = N'ThanhCong';
    IF @daNhan <= @tong
        THROW 51010, N'Hóa đơn này không có khoản tiền dư cần hoàn lại.', 1;

    DECLARE @tienHoan decimal(18,0) = @daNhan - @tong;
    INSERT dbo.GiaoDichThanhToan (MaGiaoDich, MaDonHang, SoTien, TrangThai, HetHanLuc, ThoiGianThanhToan)
    VALUES (N'RF-' + CONVERT(nvarchar(36), NEWID()), @ma, -@tienHoan, N'ThanhCong', @luc, @luc);
    SELECT N'Đã xác nhận hoàn lại ' + FORMAT(@tienHoan, N'#,0') + N' đ cho khách.';
    RETURN;
END;

IF @thaoTac = N'close'
BEGIN
    IF @tt <> N'DaThanhToan'
        THROW 51004, N'Cần xác nhận thanh toán trước khi làm trống bàn.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.PhienBan WHERE MaPhien = @phien AND MaBan = @ban AND TrangThai = N'Mo')
        THROW 51005, N'Phiên bàn này đã đóng. Vui lòng tải lại.', 1;

    IF EXISTS (SELECT 1 FROM dbo.DonHang WHERE MaPhien = @phien AND TrangThai IN (N'Nhap', N'ChoThanhToan'))
        THROW 51006, N'Phiên bàn vẫn còn đơn chưa thanh toán.', 1;

    IF EXISTS (
        SELECT 1 FROM dbo.DonHang x JOIN dbo.ChiTietDonHang c ON c.MaDonHang = x.MaDonHang
        WHERE x.MaPhien = @phien AND x.TrangThai = N'DaThanhToan'
          AND c.TrangThai IN (N'ChoCheBien', N'DangCheBien', N'SanSangPhucVu'))
        THROW 51011, N'Phiên bàn còn món chưa phục vụ.', 1;

    UPDATE dbo.PhienBan SET TrangThai = N'Dong', ThoiGianDong = @luc WHERE MaPhien = @phien;
    UPDATE dbo.Ban SET TrangThai = N'Trong' WHERE MaBan = @ban;
    SELECT N'Đã đóng phiên và làm trống bàn.';
    RETURN;
END;

IF @tt <> N'ChoThanhToan'
    THROW 51007, N'Hóa đơn hiện không ở trạng thái chờ thanh toán.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.PhienBan WHERE MaPhien = @phien AND MaBan = @ban AND TrangThai = N'Mo')
    THROW 51005, N'Phiên bàn này đã đóng. Vui lòng tải lại.', 1;
IF @tong <> @tongHienThi OR @tong < 0
    THROW 51008, N'Tổng tiền đã thay đổi hoặc không hợp lệ. Vui lòng đối chiếu lại hóa đơn.', 1;

IF @thaoTac = N'retry'
BEGIN
    IF @pt IS NOT NULL AND @pt <> N'ChuyenKhoan'
        THROW 51009, N'Phương thức thanh toán không hợp lệ.', 1;
    IF EXISTS (SELECT 1 FROM dbo.GiaoDichThanhToan WHERE MaDonHang = @ma
               AND TrangThai = N'ChoThanhToan' AND HetHanLuc > @luc)
    BEGIN
        IF @pt IS NOT NULL
            THROW 51010, N'Hóa đơn còn yêu cầu thanh toán đang chờ.', 1;
        UPDATE dbo.DonHang SET PhuongThuc = N'ChuyenKhoan' WHERE MaDonHang = @ma;
        SELECT N'Đã ghi nhận phương thức thanh toán online. Kiểm tra yêu cầu đang chờ.';
        RETURN;
    END;

    SELECT @daNhan = COALESCE(SUM(SoTien), 0)
    FROM dbo.GiaoDichThanhToan WHERE MaDonHang = @ma AND TrangThai = N'ThanhCong';
    IF @daNhan >= @tong
        THROW 51010, N'Hóa đơn đã nhận đủ tiền. Vui lòng kiểm tra lại trạng thái.', 1;

    UPDATE dbo.GiaoDichThanhToan SET TrangThai = N'HetHan'
    WHERE MaDonHang = @ma AND TrangThai = N'ChoThanhToan' AND HetHanLuc <= @luc;
    UPDATE dbo.DonHang SET PhuongThuc = N'ChuyenKhoan' WHERE MaDonHang = @ma;
    INSERT dbo.GiaoDichThanhToan (MaGiaoDich, MaDonHang, SoTien, TrangThai, HetHanLuc)
    VALUES (N'ON-' + CONVERT(nvarchar(36), NEWID()), @ma, @tong - @daNhan, N'ChoThanhToan', DATEADD(minute, 5, @luc));
    SELECT N'Đã tạo yêu cầu thanh toán online cho số tiền còn thiếu.';
    RETURN;
END;

IF @thaoTac = N'zero'
BEGIN
    IF @tong <> 0
        THROW 51009, N'Hóa đơn không đủ điều kiện xác nhận 0 đ.', 1;
END
ELSE IF @thaoTac IN (N'transfer', N'full')
BEGIN
    DECLARE @soTienXacNhan decimal(18,0) = @tienNhan;
    IF @thaoTac = N'full'
    BEGIN
        SET @soTienXacNhan = NULL;
        SELECT @soTienXacNhan = SoTien FROM dbo.GiaoDichThanhToan WITH (UPDLOCK)
        WHERE MaDonHang = @ma AND MaGiaoDich = @giaoDich AND MaGiaoDich LIKE N'ON-%'
          AND TrangThai = N'ChoThanhToan' AND HetHanLuc > @luc;
        IF @soTienXacNhan IS NULL
            THROW 51010, N'Yêu cầu đã hết hạn hoặc đã được xác nhận. Vui lòng tải lại.', 1;
    END;
    IF ISNULL(@pt, N'') <> N'ChuyenKhoan' OR @soTienXacNhan <= 0 OR @tong = 0
        THROW 51009, N'Phương thức hoặc số tiền chuyển khoản không hợp lệ.', 1;

    SELECT @daNhan = COALESCE(SUM(SoTien), 0) FROM dbo.GiaoDichThanhToan
    WHERE MaDonHang = @ma AND TrangThai = N'ThanhCong';
    IF @giaoDich LIKE N'ON-%' AND @soTienXacNhan > @tong - @daNhan
        THROW 51010, N'Số tiền vượt số còn phải thu của hóa đơn. Vui lòng nhập lại.', 1;

    UPDATE dbo.GiaoDichThanhToan
    SET TrangThai = N'ThanhCong', SoTien = @soTienXacNhan, ThoiGianThanhToan = @luc
    WHERE MaGiaoDich = @giaoDich AND MaDonHang = @ma
      AND TrangThai IN (N'ChoThanhToan', N'HetHan')
      AND (MaGiaoDich NOT LIKE N'ON-%' OR (TrangThai = N'ChoThanhToan' AND HetHanLuc > @luc AND @soTienXacNhan <= SoTien));
    IF @@ROWCOUNT <> 1
        THROW 51010, N'Yêu cầu đã hết hạn, đã được xử lý hoặc số tiền vượt yêu cầu.', 1;

    SELECT @daNhan = SUM(SoTien) FROM dbo.GiaoDichThanhToan WHERE MaDonHang = @ma AND TrangThai = N'ThanhCong';
    IF @daNhan < @tong
    BEGIN
        SELECT N'Đã ghi nhận khoản chuyển. Hóa đơn vẫn còn tiền phải thu.';
        RETURN;
    END;
END
ELSE IF @thaoTac IN (N'cash', N'cash_close')
BEGIN
    IF (@pt IS NOT NULL AND @pt <> N'TienMat') OR EXISTS (
        SELECT 1 FROM dbo.GiaoDichThanhToan WHERE MaDonHang = @ma AND TrangThai IN (N'ThanhCong', N'ChoThanhToan'))
        THROW 51009, N'Hóa đơn đã có yêu cầu online. Kiểm tra và xử lý yêu cầu trước khi thu tiền mặt.', 1;
    SET @pt = N'TienMat';
END
ELSE THROW 51009, N'Phương thức thanh toán không hợp lệ.', 1;

UPDATE dbo.DonHang
SET TrangThai = N'DaThanhToan', PhuongThuc = @pt, ThoiGianThanhToan = @luc, MaNhanVienThu = @nhanVien
WHERE MaDonHang = @ma;

IF @thaoTac = N'cash_close'
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.DonHang WHERE MaPhien = @phien AND TrangThai IN (N'Nhap', N'ChoThanhToan'))
       AND NOT EXISTS (
           SELECT 1 FROM dbo.DonHang x JOIN dbo.ChiTietDonHang c ON c.MaDonHang = x.MaDonHang
           WHERE x.MaPhien = @phien AND x.TrangThai = N'DaThanhToan'
             AND c.TrangThai IN (N'ChoCheBien', N'DangCheBien', N'SanSangPhucVu'))
    BEGIN
        UPDATE dbo.PhienBan SET TrangThai = N'Dong', ThoiGianDong = @luc WHERE MaPhien = @phien;
        UPDATE dbo.Ban SET TrangThai = N'Trong' WHERE MaBan = @ban;
        SELECT N'Đã xác nhận thu tiền mặt và dọn bàn trống.';
        RETURN;
    END;
    SELECT N'Đã xác nhận thu tiền mặt (chưa thể dọn bàn vì vẫn còn đơn hoặc món chưa phục vụ).';
    RETURN;
END;
SELECT N'Đã xác nhận thanh toán hóa đơn.';", cn, tx))
            {
                cmd.Parameters.Add("@ma", SqlDbType.BigInt).Value = ma;
                cmd.Parameters.Add("@nhanVien", SqlDbType.Int).Value = nhanVien;
                cmd.Parameters.Add("@thaoTac", SqlDbType.NVarChar, 20).Value = thaoTac;
                cmd.Parameters.Add("@tongHienThi", SqlDbType.Decimal).Value = tongHienThi;
                cmd.Parameters.Add("@giaoDich", SqlDbType.NVarChar, 50).Value = (object)maGiaoDich ?? DBNull.Value;
                var soTienNhan = cmd.Parameters.Add("@tienNhan", SqlDbType.Decimal);
                soTienNhan.Precision = 18;
                soTienNhan.Scale = 0;
                soTienNhan.Value = tienNhan;
                string thongBao = (string)cmd.ExecuteScalar();
                tx.Commit();
                return thongBao;
            }
        }
    }
}

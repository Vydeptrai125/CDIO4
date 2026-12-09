using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;

namespace BunDauQR.Admin
{
    public sealed class KhoangBaoCao
    {
        public DateTime TuNgay { get; private set; }
        public DateTime DenTruoc { get; private set; }
        public DateTime KyTruoc { get; private set; }
        public int SoNgay { get; private set; }
        public int NgayMoiNhom { get; private set; }

        public static bool ThuTao(string ky, string tu, string den, DateTime homNay, out KhoangBaoCao khoang)
        {
            khoang = null;
            homNay = homNay.Date;
            DateTime dau = homNay;
            DateTime cuoi = homNay;
            switch (ky)
            {
                case "today": break;
                case "yesterday": dau = cuoi = homNay.AddDays(-1); break;
                case "7days": dau = homNay.AddDays(-6); break;
                case "30days": dau = homNay.AddDays(-29); break;
                case "month": dau = new DateTime(homNay.Year, homNay.Month, 1); break;
                case "custom":
                    if (!DateTime.TryParseExact(tu, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out dau)
                        || !DateTime.TryParseExact(den, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out cuoi))
                        return false;
                    break;
                default: return false;
            }

            var ngaySqlNhoNhat = System.Data.SqlTypes.SqlDateTime.MinValue.Value.Date;
            if (dau < ngaySqlNhoNhat || dau > cuoi || cuoi == DateTime.MaxValue.Date)
                return false;
            int soNgay = (cuoi - dau).Days + 1;
            if ((dau - ngaySqlNhoNhat).Days < soNgay)
                return false;

            khoang = new KhoangBaoCao
            {
                TuNgay = dau,
                DenTruoc = cuoi.AddDays(1),
                KyTruoc = dau.AddDays(-soNgay),
                SoNgay = soNgay,
                NgayMoiNhom = Math.Max(1, (soNgay + 89) / 90)
            };
            return true;
        }

        public bool TheoGio { get { return SoNgay <= 2; } }
        public int SoNhom { get { return TheoGio ? SoNgay * 24 : (SoNgay + NgayMoiNhom - 1) / NgayMoiNhom; } }

        public string NhanNhom(int nhom)
        {
            if (TheoGio)
                return TuNgay.AddHours(nhom).ToString(SoNgay == 1 ? "HH:mm" : "dd/MM HH:mm", CultureInfo.InvariantCulture);
            DateTime dau = TuNgay.AddDays(nhom * NgayMoiNhom);
            if (NgayMoiNhom == 1)
                return dau.ToString("dd/MM", CultureInfo.InvariantCulture);
            DateTime cuoi = dau.AddDays(Math.Min(NgayMoiNhom - 1, (DenTruoc - dau).Days - 1));
            return dau.ToString("dd/MM/yy", CultureInfo.InvariantCulture) + " – " + cuoi.ToString("dd/MM/yy", CultureInfo.InvariantCulture);
        }
    }

    public sealed class BaoCaoKetQua
    {
        public long SoDon, SoDonDaTra, SoDonThieuNgayTra, TongBan, BanDangDung, DonDangPhucVu;
        public decimal DoanhThu, DoanhThuKyTruoc, TienDangPhucVu;
        public readonly List<MonBanChay> Mon = new List<MonBanChay>();
        public readonly List<HoatDongBaoCao> HoatDong = new List<HoatDongBaoCao>();
        public decimal[,] BieuDo;
        public bool ConHoatDong;
        public bool HienThiMonChoThanhToan;
    }

    public sealed class MonBanChay
    {
        public string Ten, Anh;
        public long SoLuong;
        public decimal Tien;
    }

    public sealed class HoatDongBaoCao
    {
        public bool LaThanhToan;
        public long Ma;
        public DateTime Luc;
        public string Ten, PhuongThuc, DonVi, NguoiNhap;
        public decimal? Tien, SoLuong;
    }

    public sealed class HoaDonBaoCao
    {
        public long Ma;
        public DateTime? Luc;
        public string Ban, PhuongThuc, TrangThai;
        public decimal Tong;
        public readonly List<MonHoaDon> Mon = new List<MonHoaDon>();
        public readonly List<string> MaGiaoDich = new List<string>();
    }

    public sealed class MonHoaDon
    {
        public string Ten;
        public int SoLuong;
        public decimal DonGia, TienThem;
        public decimal ThanhTien { get { return SoLuong * (DonGia + TienThem); } }
    }

    internal static class BaoCaoDuLieu
    {
        public const int KichThuocTrang = 20;

        public static DateTime LayHomNay(SqlConnection cn)
        {
            // Cùng đồng hồ với CURRENT_TIMESTAMP dùng để ghi đơn và nhật ký kho.
            using (var cmd = new SqlCommand("SELECT CONVERT(date, CURRENT_TIMESTAMP)", cn))
                return (DateTime)cmd.ExecuteScalar();
        }

        public static BaoCaoKetQua DocBaoCao(SqlConnection cn, KhoangBaoCao ky, DateTime homNay, string loai, int trang)
        {
            var ketQua = new BaoCaoKetQua { BieuDo = new decimal[3, ky.SoNhom] };
            using (var cmd = new SqlCommand(@"
SELECT COUNT_BIG(*), COUNT_BIG(CASE WHEN TrangThai = N'DaThanhToan' AND ThoiGianThanhToan IS NULL THEN 1 END)
FROM dbo.DonHang
WHERE ThoiGianTao >= @tu AND ThoiGianTao < @den AND TrangThai <> N'DaHuy';

SELECT SUM(TongTien) FROM dbo.DonHang
WHERE TrangThai = N'DaThanhToan' AND ThoiGianThanhToan >= @truoc AND ThoiGianThanhToan < @tu;

SELECT CASE WHEN @theoGio = 1 THEN DATEDIFF(hour, @tu, ThoiGianThanhToan)
            ELSE DATEDIFF(day, @tu, ThoiGianThanhToan) / @ngayMoiNhom END AS Nhom,
       CASE PhuongThuc WHEN N'TienMat' THEN 0 WHEN N'ChuyenKhoan' THEN 1 ELSE 2 END AS PhuongThucNhom,
       SUM(TongTien), COUNT_BIG(*)
FROM dbo.DonHang
WHERE TrangThai = N'DaThanhToan' AND ThoiGianThanhToan >= @tu AND ThoiGianThanhToan < @den
GROUP BY CASE WHEN @theoGio = 1 THEN DATEDIFF(hour, @tu, ThoiGianThanhToan)
              ELSE DATEDIFF(day, @tu, ThoiGianThanhToan) / @ngayMoiNhom END,
         CASE PhuongThuc WHEN N'TienMat' THEN 0 WHEN N'ChuyenKhoan' THEN 1 ELSE 2 END;

SELECT COUNT_BIG(*), COUNT_BIG(CASE WHEN TrangThai = N'DangDung' THEN 1 END)
FROM dbo.Ban WHERE DaXoa = 0;

SELECT COUNT_BIG(*), SUM(d.TongTien)
FROM dbo.DonHang d
JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien AND p.TrangThai = N'Mo'
JOIN dbo.Ban b ON b.MaBan = p.MaBan AND b.DaXoa = 0
WHERE d.TrangThai IN (N'Nhap', N'ChoThanhToan');

WITH BanChay AS
(
    SELECT TOP (10) c.MaMon, SUM(CONVERT(bigint, c.SoLuong)) AS SoLuong,
           SUM(c.SoLuong * (c.DonGia + COALESCE(tp.Gia, 0))) AS Tien
    FROM dbo.DonHang d
    JOIN dbo.ChiTietDonHang c ON c.MaDonHang = d.MaDonHang AND c.TrangThai <> N'DaHuy'
    OUTER APPLY (SELECT SUM(t.Gia) AS Gia FROM dbo.ChiTietDonHangTopping t WHERE t.MaChiTiet = c.MaChiTiet) tp
    WHERE d.TrangThai = N'DaThanhToan' AND d.ThoiGianThanhToan >= @tu AND d.ThoiGianThanhToan < @den
    GROUP BY c.MaMon
    ORDER BY SoLuong DESC, c.MaMon
)
SELECT m.TenMon, CASE WHEN m.MaTopping IS NULL THEN m.HinhAnh ELSE t.HinhAnh END,
       x.SoLuong, x.Tien
FROM BanChay x
JOIN dbo.MonAn m ON m.MaMon = x.MaMon
LEFT JOIN dbo.Topping t ON t.MaTopping = m.MaTopping
ORDER BY x.SoLuong DESC, x.MaMon;

WITH HoatDong AS
(
    SELECT 0 AS Loai, d.MaDonHang AS Ma, d.ThoiGianThanhToan AS Luc, b.TenBan AS Ten,
           d.PhuongThuc, d.TongTien AS Tien, CAST(NULL AS decimal(18,3)) AS SoLuong,
           CAST(NULL AS nvarchar(20)) AS DonVi, CAST(NULL AS nvarchar(100)) AS NguoiNhap
    FROM dbo.DonHang d
    JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
    JOIN dbo.Ban b ON b.MaBan = p.MaBan
    WHERE @loai <> N'stock' AND d.TrangThai = N'DaThanhToan'
          AND d.ThoiGianThanhToan >= @hoatDongTu AND d.ThoiGianThanhToan < @hoatDongDen
    UNION ALL
    SELECT 1, s.MaLichSu, s.ThoiGian, n.TenNguyenLieu,
           NULL, s.SoLuongThayDoi * s.DonGia, s.SoLuongThayDoi, n.DonViTinh, tk.HoTen
    FROM dbo.LichSuKho s
    JOIN dbo.NguyenLieu n ON n.MaNguyenLieu = s.MaNguyenLieu
    LEFT JOIN dbo.TaiKhoan tk ON tk.MaTaiKhoan = s.MaTaiKhoan
    WHERE @loai <> N'payment' AND s.LoaiDieuChinh = N'NhapKho'
          AND s.ThoiGian >= @hoatDongTu AND s.ThoiGian < @hoatDongDen
)
SELECT Loai, Ma, Luc, Ten, PhuongThuc, Tien, SoLuong, DonVi, NguoiNhap
FROM HoatDong
ORDER BY Luc DESC, Loai, Ma DESC
OFFSET @boQua ROWS FETCH NEXT @soDong ROWS ONLY;", cn))
            {
                cmd.Parameters.Add("@tu", SqlDbType.DateTime).Value = ky.TuNgay;
                cmd.Parameters.Add("@den", SqlDbType.DateTime).Value = ky.DenTruoc;
                cmd.Parameters.Add("@truoc", SqlDbType.DateTime).Value = ky.KyTruoc;
                cmd.Parameters.Add("@theoGio", SqlDbType.Bit).Value = ky.TheoGio;
                cmd.Parameters.Add("@ngayMoiNhom", SqlDbType.Int).Value = ky.NgayMoiNhom;
                cmd.Parameters.Add("@hoatDongTu", SqlDbType.DateTime).Value = homNay.AddDays(-14);
                cmd.Parameters.Add("@hoatDongDen", SqlDbType.DateTime).Value = homNay.AddDays(1);
                cmd.Parameters.Add("@loai", SqlDbType.NVarChar, 10).Value = loai;
                cmd.Parameters.Add("@boQua", SqlDbType.BigInt).Value = (long)(trang - 1) * KichThuocTrang;
                cmd.Parameters.Add("@soDong", SqlDbType.Int).Value = KichThuocTrang + 1;
                DocKetQua(cmd, ketQua);
            }
            if (ketQua.Mon.Count == 0)
                DocMonChoThanhToan(cn, ky, ketQua);
            return ketQua;
        }

        private static void DocMonChoThanhToan(SqlConnection cn, KhoangBaoCao ky, BaoCaoKetQua ketQua)
        {
            using (var cmd = new SqlCommand(@"
WITH MonDaDat AS
(
    SELECT TOP (10) c.MaMon, SUM(CONVERT(bigint, c.SoLuong)) AS SoLuong
    FROM dbo.DonHang d
    JOIN dbo.ChiTietDonHang c ON c.MaDonHang = d.MaDonHang AND c.TrangThai <> N'DaHuy'
    WHERE d.TrangThai = N'ChoThanhToan' AND d.ThoiGianTao >= @tu AND d.ThoiGianTao < @den
    GROUP BY c.MaMon
    ORDER BY SoLuong DESC, c.MaMon
)
SELECT m.TenMon, CASE WHEN m.MaTopping IS NULL THEN m.HinhAnh ELSE t.HinhAnh END, x.SoLuong
FROM MonDaDat x
JOIN dbo.MonAn m ON m.MaMon = x.MaMon
LEFT JOIN dbo.Topping t ON t.MaTopping = m.MaTopping
ORDER BY x.SoLuong DESC, x.MaMon;", cn))
            {
                cmd.Parameters.Add("@tu", SqlDbType.DateTime).Value = ky.TuNgay;
                cmd.Parameters.Add("@den", SqlDbType.DateTime).Value = ky.DenTruoc;
                using (var rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                        ketQua.Mon.Add(new MonBanChay { Ten = rd.GetString(0), Anh = Chuoi(rd, 1), SoLuong = rd.GetInt64(2) });
                }
            }
            ketQua.HienThiMonChoThanhToan = ketQua.Mon.Count > 0;
        }

        private static void DocKetQua(SqlCommand cmd, BaoCaoKetQua ketQua)
        {
            using (var rd = cmd.ExecuteReader())
            {
                rd.Read();
                ketQua.SoDon = rd.GetInt64(0);
                ketQua.SoDonThieuNgayTra = rd.GetInt64(1);
                rd.NextResult();
                rd.Read();
                ketQua.DoanhThuKyTruoc = SoTien(rd, 0) ?? 0;
                rd.NextResult();
                while (rd.Read())
                {
                    decimal tien = rd.GetDecimal(2);
                    ketQua.BieuDo[rd.GetInt32(1), rd.GetInt32(0)] = tien;
                    ketQua.DoanhThu += tien;
                    ketQua.SoDonDaTra += rd.GetInt64(3);
                }
                rd.NextResult();
                rd.Read();
                ketQua.TongBan = rd.GetInt64(0);
                ketQua.BanDangDung = rd.GetInt64(1);
                rd.NextResult();
                rd.Read();
                ketQua.DonDangPhucVu = rd.GetInt64(0);
                ketQua.TienDangPhucVu = SoTien(rd, 1) ?? 0;
                rd.NextResult();
                while (rd.Read())
                    ketQua.Mon.Add(new MonBanChay { Ten = rd.GetString(0), Anh = Chuoi(rd, 1), SoLuong = rd.GetInt64(2), Tien = rd.GetDecimal(3) });
                rd.NextResult();
                while (rd.Read())
                {
                    if (ketQua.HoatDong.Count == KichThuocTrang)
                    {
                        ketQua.ConHoatDong = true;
                        break;
                    }
                    ketQua.HoatDong.Add(new HoatDongBaoCao
                    {
                        LaThanhToan = rd.GetInt32(0) == 0, Ma = rd.GetInt64(1), Luc = rd.GetDateTime(2),
                        Ten = rd.GetString(3), PhuongThuc = Chuoi(rd, 4), Tien = SoTien(rd, 5),
                        SoLuong = SoTien(rd, 6), DonVi = Chuoi(rd, 7), NguoiNhap = Chuoi(rd, 8)
                    });
                }
            }
        }

        public static HoaDonBaoCao DocHoaDon(long ma, bool quanLyThanhToan)
        {
            using (var cn = XuLy.MoKetNoi())
            using (var cmd = new SqlCommand(@"
SELECT d.MaDonHang, b.TenBan, d.ThoiGianThanhToan, d.PhuongThuc, d.TongTien, d.TrangThai
FROM dbo.DonHang d
JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
JOIN dbo.Ban b ON b.MaBan = p.MaBan
WHERE d.MaDonHang = @ma AND (
      (d.TrangThai = N'DaThanhToan' AND (d.ThoiGianThanhToan IS NOT NULL OR @quanLy = 1))
      OR (@quanLy = 1 AND d.TrangThai = N'ChoThanhToan'));

SELECT m.TenMon, c.SoLuong, c.DonGia, COALESCE(tp.Gia, 0)
FROM dbo.ChiTietDonHang c
JOIN dbo.MonAn m ON m.MaMon = c.MaMon
OUTER APPLY (SELECT SUM(t.Gia) AS Gia FROM dbo.ChiTietDonHangTopping t WHERE t.MaChiTiet = c.MaChiTiet) tp
WHERE c.MaDonHang = @ma AND c.TrangThai <> N'DaHuy'
ORDER BY c.MaChiTiet;

SELECT MaGiaoDich FROM dbo.GiaoDichThanhToan
WHERE MaDonHang = @ma AND TrangThai = N'ThanhCong'
ORDER BY ThoiGianThanhToan DESC, ThoiGianTao DESC, MaGiaoDich;", cn))
            {
                cmd.Parameters.Add("@ma", SqlDbType.BigInt).Value = ma;
                cmd.Parameters.Add("@quanLy", SqlDbType.Bit).Value = quanLyThanhToan;
                using (var rd = cmd.ExecuteReader())
                {
                    if (!rd.Read()) return null;
                    var hoaDon = new HoaDonBaoCao
                    {
                        Ma = rd.GetInt64(0), Ban = rd.GetString(1),
                        Luc = rd.IsDBNull(2) ? (DateTime?)null : rd.GetDateTime(2),
                        PhuongThuc = Chuoi(rd, 3), Tong = rd.GetDecimal(4), TrangThai = rd.GetString(5)
                    };
                    rd.NextResult();
                    while (rd.Read())
                        hoaDon.Mon.Add(new MonHoaDon { Ten = rd.GetString(0), SoLuong = rd.GetInt32(1), DonGia = rd.GetDecimal(2), TienThem = rd.GetDecimal(3) });
                    rd.NextResult();
                    while (rd.Read())
                        hoaDon.MaGiaoDich.Add(rd.GetString(0));
                    return hoaDon;
                }
            }
        }

        private static string Chuoi(SqlDataReader rd, int i) { return rd.IsDBNull(i) ? null : rd.GetString(i); }
        private static decimal? SoTien(SqlDataReader rd, int i) { return rd.IsDBNull(i) ? (decimal?)null : rd.GetDecimal(i); }
    }
}

using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using BunDauQR.Admin;
using BunDauQR.boPhanBep;

namespace BunDauQR.nhanVienPhucVu
{
    public sealed class BanPhucVuDto
    {
        public int maBan { get; set; }
        public string maPhien { get; set; }
        public string maQr { get; set; }
        public string maXacNhan { get; set; }
        public bool coTheMoGoiMon { get; set; }
        public bool chuaCoDon { get; set; }
        public string tenBan { get; set; }
        public string khuVuc { get; set; }
        public string trangThai { get; set; }
        public bool dangCoKhach { get; set; }
        public bool chuaThanhToan { get; set; }
        public bool coTheDon { get; set; }
        public long maHoaDonCho { get; set; }
        public int soMonChoPhucVu { get; set; }
        public int soMonChoCheBien { get; set; }
        public int soMonDangCheBien { get; set; }
    }

    public sealed class DanhSachBanResponseDto
    {
        public bool ok { get; set; }
        public string thongBao { get; set; }
        public int soChoPhucVu { get; set; }
        public List<BanPhucVuDto> danhSachBan { get; set; }
        public List<string> khuVucs { get; set; }
    }

    public sealed class ChoPhucVuResponseDto
    {
        public bool ok { get; set; }
        public string thongBao { get; set; }
        public int soChoPhucVu { get; set; }
        public List<MonCheBienDto> danhSach { get; set; }
        public List<MonCheBienDto> danhSachDaHuy { get; set; }
        public List<string> khuVucs { get; set; }
    }

    public sealed class KetQuaThaoTacPhucVuDto
    {
        public bool ok { get; set; }
        public string thongBao { get; set; }
        public int soChoPhucVu { get; set; }
    }

    internal static class PhucVuService
    {
        private const string LoiDuLieu = "Không thể truy xuất dữ liệu phục vụ. Vui lòng thử lại.";
        private const string PhamViPhien = @"
FROM dbo.ChiTietDonHang c
JOIN dbo.DonHang d ON d.MaDonHang = c.MaDonHang
JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
JOIN dbo.Ban b ON b.MaBan = p.MaBan
WHERE p.TrangThai = N'Mo' AND b.DaXoa = 0
  AND d.TrangThai IN (N'ChoThanhToan', N'DaThanhToan')";

        internal static int LaySoMonChoPhucVu()
        {
            try
            {
                using (var cn = XuLy.MoKetNoi())
                    return DemMonCho(cn, null);
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Phục vụ: {0}", ex);
                return 0;
            }
        }

        private static int DemMonCho(SqlConnection cn, SqlTransaction tx)
        {
            using (var cmd = new SqlCommand("SELECT COUNT(*) " + PhamViPhien + " AND c.TrangThai = N'SanSangPhucVu'", cn, tx))
                return (int)cmd.ExecuteScalar();
        }

        internal static ChoPhucVuResponseDto LayDanhSachChoPhucVu()
        {
            try
            {
                using (var cn = XuLy.MoKetNoi())
                {
                    var mon = BepService.LayMonTheoTrangThaiInternal(cn, "SanSangPhucVu");
                    return new ChoPhucVuResponseDto
                    {
                        ok = true, soChoPhucVu = mon.Count,
                        danhSach = mon.OrderBy(x => x.tenBan).ThenBy(x => x.maChiTiet).ToList(),
                        danhSachDaHuy = BepService.LayMonTheoTrangThaiInternal(cn, "DaHuy"),
                        khuVucs = mon.Select(x => x.khuVuc).Distinct().OrderBy(x => x).ToList()
                    };
                }
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Phục vụ: {0}", ex);
                return new ChoPhucVuResponseDto { thongBao = LoiDuLieu };
            }
        }

        internal static DanhSachBanResponseDto LayDanhSachBan()
        {
            try
            {
                var ban = new List<BanPhucVuDto>();
                using (var cn = XuLy.MoKetNoi())
                using (var cmd = new SqlCommand(@"
SELECT b.MaBan, b.TenBan, b.KhuVuc, b.TrangThai, p.MaPhien,
       COALESCE(d.ConDonMo, 0), COALESCE(d.CoDonDaTra, 0), COALESCE(d.HoaDonCho, 0),
       COALESCE(c.ChoPhucVu, 0), COALESCE(c.ChuaPhucVu, 0), b.MaQR,
       COALESCE(c.ChoCheBien, 0), COALESCE(c.DangCheBien, 0)
FROM dbo.Ban b
LEFT JOIN dbo.PhienBan p ON p.MaBan = b.MaBan AND p.TrangThai = N'Mo'
OUTER APPLY (
    SELECT MAX(CASE WHEN x.TrangThai IN (N'Nhap', N'ChoThanhToan') THEN 1 ELSE 0 END) AS ConDonMo,
           MAX(CASE WHEN x.TrangThai = N'DaThanhToan' THEN 1 ELSE 0 END) AS CoDonDaTra,
           MAX(CASE WHEN x.TrangThai = N'ChoThanhToan' THEN x.MaDonHang END) AS HoaDonCho
    FROM dbo.DonHang x WHERE x.MaPhien = p.MaPhien
) d
OUTER APPLY (
    SELECT COUNT(CASE WHEN m.TrangThai = N'SanSangPhucVu' THEN 1 END) AS ChoPhucVu,
           COUNT(CASE WHEN m.TrangThai IN (N'ChoCheBien', N'DangCheBien', N'SanSangPhucVu') THEN 1 END) AS ChuaPhucVu,
           COUNT(CASE WHEN m.TrangThai = N'ChoCheBien' THEN 1 END) AS ChoCheBien,
           COUNT(CASE WHEN m.TrangThai = N'DangCheBien' THEN 1 END) AS DangCheBien
    FROM dbo.DonHang x JOIN dbo.ChiTietDonHang m ON m.MaDonHang = x.MaDonHang
    WHERE x.MaPhien = p.MaPhien AND x.TrangThai IN (N'ChoThanhToan', N'DaThanhToan')
) c
WHERE b.DaXoa = 0 ORDER BY b.KhuVuc, b.TenBan, b.MaBan;", cn))
                using (var rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        Guid? phien = rd.IsDBNull(4) ? (Guid?)null : rd.GetGuid(4);
                        bool coPhien = phien.HasValue;
                        bool donMo = rd.GetInt32(5) > 0;
                        bool daTra = rd.GetInt32(6) > 0;
                        bool dungMaXacNhan = XuLy.YeuCauMaPhienBan;
                        bool phienTrong = dungMaXacNhan && coPhien && !donMo && !daTra;
                        ban.Add(new BanPhucVuDto
                        {
                            maBan = rd.GetInt32(0), tenBan = rd.GetString(1), khuVuc = rd.GetString(2),
                            trangThai = rd.GetString(3), maPhien = phien?.ToString(),
                            maQr = rd.GetGuid(10).ToString(),
                            maXacNhan = dungMaXacNhan && coPhien ? XuLy.MaXacNhanBan(phien.Value) : null,
                            coTheMoGoiMon = dungMaXacNhan && !coPhien,
                            chuaCoDon = phienTrong,
                            dangCoKhach = coPhien || rd.GetString(3) == "DangDung",
                            chuaThanhToan = donMo || !daTra,
                            coTheDon = phienTrong || (coPhien && !donMo && daTra && rd.GetInt32(9) == 0),
                            maHoaDonCho = rd.GetInt64(7), soMonChoPhucVu = rd.GetInt32(8),
                            soMonChoCheBien = rd.GetInt32(11), soMonDangCheBien = rd.GetInt32(12)
                        });
                    }
                }
                return new DanhSachBanResponseDto
                {
                    ok = true, danhSachBan = ban, khuVucs = ban.Select(b => b.khuVuc).Distinct().ToList(),
                    soChoPhucVu = ban.Sum(b => b.soMonChoPhucVu)
                };
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Phục vụ: {0}", ex);
                return new DanhSachBanResponseDto { thongBao = LoiDuLieu };
            }
        }

        internal static KetQuaThaoTacPhucVuDto XacNhanPhucVu(long ma)
        {
            try
            {
                using (var cn = XuLy.MoKetNoi())
                using (var cmd = new SqlCommand("UPDATE c SET TrangThai = N'DaPhucVu' " + PhamViPhien
                    + " AND c.MaChiTiet = @ma AND c.TrangThai = N'SanSangPhucVu'", cn))
                {
                    cmd.Parameters.Add("@ma", SqlDbType.BigInt).Value = ma;
                    bool ok = cmd.ExecuteNonQuery() == 1;
                    return new KetQuaThaoTacPhucVuDto
                    {
                        ok = ok, soChoPhucVu = LaySoMonChoPhucVu(),
                        thongBao = ok ? "Đã xác nhận phục vụ." : "Món không còn chờ phục vụ."
                    };
                }
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Phục vụ: {0}", ex);
                return new KetQuaThaoTacPhucVuDto { thongBao = LoiDuLieu };
            }
        }

        internal static KetQuaThaoTacPhucVuDto XacNhanPhucVuNhieu(long[] maChiTiets)
        {
            if (maChiTiets == null || maChiTiets.Length == 0)
                return new KetQuaThaoTacPhucVuDto { thongBao = "Chưa chọn món cần xác nhận." };

            try
            {
                int daCapNhat = 0;
                using (var cn = XuLy.MoKetNoi())
                {
                    foreach (long ma in maChiTiets.Distinct().Where(x => x > 0))
                    {
                        using (var cmd = new SqlCommand("UPDATE c SET TrangThai = N'DaPhucVu' " + PhamViPhien
                            + " AND c.MaChiTiet = @ma AND c.TrangThai = N'SanSangPhucVu'", cn))
                        {
                            cmd.Parameters.Add("@ma", SqlDbType.BigInt).Value = ma;
                            daCapNhat += cmd.ExecuteNonQuery();
                        }
                    }
                    return new KetQuaThaoTacPhucVuDto
                    {
                        ok = daCapNhat > 0,
                        soChoPhucVu = DemMonCho(cn, null),
                        thongBao = daCapNhat > 0
                            ? ("Đã xác nhận phục vụ " + daCapNhat + " món.")
                            : "Các món đã được phục vụ trước đó."
                    };
                }
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Phục vụ (nhiều món): {0}", ex);
                return new KetQuaThaoTacPhucVuDto { thongBao = LoiDuLieu };
            }
        }

        internal static KetQuaThaoTacPhucVuDto DonBan(int maBan, Guid maPhien, int nhanVien)
        {
            try
            {
                long maDon;
                using (var cn = XuLy.MoKetNoi())
                using (var cmd = new SqlCommand(@"
SELECT MAX(d.MaDonHang)
FROM dbo.DonHang d JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
WHERE p.MaBan = @ban AND p.MaPhien = @phien AND p.TrangThai = N'Mo'
  AND d.TrangThai = N'DaThanhToan';", cn))
                {
                    cmd.Parameters.Add("@ban", SqlDbType.Int).Value = maBan;
                    cmd.Parameters.Add("@phien", SqlDbType.UniqueIdentifier).Value = maPhien;
                    object ketQua = cmd.ExecuteScalar();
                    if (ketQua == DBNull.Value)
                    {
                        if (XuLy.YeuCauMaPhienBan && CapNhatPhienTrong(maBan, maPhien))
                            return new KetQuaThaoTacPhucVuDto { ok = true, thongBao = "Đã đóng phiên chưa có đơn.", soChoPhucVu = DemMonCho(cn, null) };
                        return new KetQuaThaoTacPhucVuDto
                        {
                            soChoPhucVu = DemMonCho(cn, null),
                            thongBao = "Phiên bàn đã thay đổi hoặc chưa có hóa đơn đã thanh toán."
                        };
                    }
                    maDon = (long)ketQua;
                }

                string thongBao = QuanLyThanhToanDuLieu.XuLyHoaDon(maDon, nhanVien, "close", 0, null, 0);
                return new KetQuaThaoTacPhucVuDto { ok = true, soChoPhucVu = LaySoMonChoPhucVu(), thongBao = thongBao };
            }
            catch (SqlException ex) when (ex.Number >= 51001 && ex.Number <= 51011)
            {
                return new KetQuaThaoTacPhucVuDto { soChoPhucVu = LaySoMonChoPhucVu(), thongBao = ex.Message };
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Phục vụ: {0}", ex);
                return new KetQuaThaoTacPhucVuDto { thongBao = LoiDuLieu };
            }
        }

        internal static KetQuaThaoTacPhucVuDto DonTatCaBanDaXong(int nhanVien)
        {
            try
            {
                var ds = LayDanhSachBan();
                if (!ds.ok || ds.danhSachBan == null)
                    return new KetQuaThaoTacPhucVuDto { thongBao = LoiDuLieu };

                int daDon = 0;
                foreach (var b in ds.danhSachBan)
                {
                    Guid phien;
                    if (b.coTheDon && Guid.TryParse(b.maPhien, out phien))
                    {
                        var kq = DonBan(b.maBan, phien, nhanVien);
                        if (kq.ok) daDon++;
                    }
                }

                return new KetQuaThaoTacPhucVuDto
                {
                    ok = daDon > 0,
                    soChoPhucVu = LaySoMonChoPhucVu(),
                    thongBao = daDon > 0
                        ? ("Đã dọn nhanh " + daDon + " bàn hoàn tất thanh toán.")
                        : "Hiện không có bàn nào sẵn sàng dọn."
                };
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Phục vụ (dọn nhanh): {0}", ex);
                return new KetQuaThaoTacPhucVuDto { thongBao = LoiDuLieu };
            }
        }

        internal static KetQuaThaoTacPhucVuDto DoiBan(int maBanCu, Guid maPhien, int maBanMoi)
        {
            string thongBao;
            bool ok = XuLy.DoiBanPhien(maPhien, maBanCu, maBanMoi, out thongBao);
            return new KetQuaThaoTacPhucVuDto
            {
                ok = ok,
                thongBao = thongBao,
                soChoPhucVu = LaySoMonChoPhucVu()
            };
        }

        internal static KetQuaThaoTacPhucVuDto MoGoiMon(int maBan)
        {
            if (!XuLy.YeuCauMaPhienBan || maBan <= 0)
                return new KetQuaThaoTacPhucVuDto { thongBao = "Chức năng mở phiên bằng mã chưa được bật." };
            try
            {
                bool ok = CapNhatPhienTrong(maBan, null);
                return new KetQuaThaoTacPhucVuDto
                {
                    ok = ok,
                    thongBao = ok ? "Đã mở phiên. Gửi mã xác nhận trên thẻ bàn cho khách." : "Bàn không còn hoạt động hoặc đã có phiên mở.",
                    soChoPhucVu = LaySoMonChoPhucVu()
                };
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Mở phiên: {0}", ex);
                return new KetQuaThaoTacPhucVuDto { thongBao = LoiDuLieu };
            }
        }

        private static bool CapNhatPhienTrong(int maBan, Guid? dongPhien)
        {
            using (var cn = XuLy.MoKetNoi())
            using (var tx = cn.BeginTransaction())
            using (var cmd = new SqlCommand(@"
DECLARE @hienTai uniqueidentifier;
IF NOT EXISTS (SELECT 1 FROM dbo.Ban WITH (UPDLOCK, HOLDLOCK) WHERE MaBan=@ban AND DaXoa=0)
    SELECT CAST(0 AS bit);
ELSE
BEGIN
    SELECT @hienTai=MaPhien FROM dbo.PhienBan WHERE MaBan=@ban AND TrangThai=N'Mo';
    IF @dong IS NULL AND @hienTai IS NULL
    BEGIN
        INSERT dbo.PhienBan(MaBan) VALUES(@ban);
        UPDATE dbo.Ban SET TrangThai=N'DangDung' WHERE MaBan=@ban;
        SELECT CAST(1 AS bit);
    END
    ELSE IF @dong=@hienTai AND NOT EXISTS (
        SELECT 1 FROM dbo.DonHang WHERE MaPhien=@hienTai AND TrangThai<>N'DaHuy')
    BEGIN
        UPDATE dbo.PhienBan SET TrangThai=N'Dong', ThoiGianDong=CURRENT_TIMESTAMP WHERE MaPhien=@hienTai;
        UPDATE dbo.Ban SET TrangThai=N'Trong' WHERE MaBan=@ban;
        SELECT CAST(1 AS bit);
    END
    ELSE SELECT CAST(0 AS bit);
END;", cn, tx))
            {
                cmd.Parameters.Add("@ban", SqlDbType.Int).Value = maBan;
                cmd.Parameters.Add("@dong", SqlDbType.UniqueIdentifier).Value = (object)dongPhien ?? DBNull.Value;
                bool ok = (bool)cmd.ExecuteScalar();
                tx.Commit();
                return ok;
            }
        }
    }
}

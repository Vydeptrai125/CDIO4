using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

namespace BunDauQR.boPhanBep
{
    public class MonCheBienDto
    {
        public long maChiTiet { get; set; }
        public long maDonHang { get; set; }
        public int maMon { get; set; }
        public string tenMon { get; set; }
        public int soLuong { get; set; }
        public string ghiChu { get; set; }
        public string trangThai { get; set; }
        public int maBan { get; set; }
        public string tenBan { get; set; }
        public string khuVuc { get; set; }
        public string tram { get; set; }
        public int soGiayDaCho { get; set; }
        public string thoiGianDat { get; set; }
        public List<string> toppings { get; set; }
    }

    public class DonMoiDto
    {
        public long maDonHang { get; set; }
        public int maBan { get; set; }
        public string tenBan { get; set; }
        public string khuVuc { get; set; }
        public string thoiGianDat { get; set; }
        public int soGiayDaCho { get; set; }
        public int soMon { get; set; }
        public List<MonCheBienDto> danhSachMon { get; set; }
    }

    public class DonChoKeyDto
    {
        public long maDonHang { get; set; }
        public long maChiTiet { get; set; }
    }

    public class ThongKeMenuBepDto
    {
        public int soChoCheBien { get; set; }
        public int soDangCheBien { get; set; }
        public List<DonChoKeyDto> donChoItems { get; set; }
    }

    public class DonMoiResponseDto
    {
        public bool ok { get; set; }
        public string thongBao { get; set; }
        public int soChoCheBien { get; set; }
        public int soDangCheBien { get; set; }
        public List<DonChoKeyDto> donChoItems { get; set; }
        public List<DonMoiDto> danhSachDon { get; set; }
        public List<NguyenLieuCanhBaoDto> nguyenLieuSapHet { get; set; }
    }

    public class DanhSachMonTrangThaiResponseDto
    {
        public bool ok { get; set; }
        public string thongBao { get; set; }
        public int soChoCheBien { get; set; }
        public int soDangCheBien { get; set; }
        public List<DonChoKeyDto> donChoItems { get; set; }
        public List<MonCheBienDto> danhSach { get; set; }
        public List<NguyenLieuCanhBaoDto> nguyenLieuSapHet { get; set; }
    }

    public class NguyenLieuCanhBaoDto
    {
        public int maNguyenLieu { get; set; }
        public string tenNguyenLieu { get; set; }
        public string donViTinh { get; set; }
        public decimal soLuongTon { get; set; }
        public bool daHet { get; set; }
    }

    public class KetQuaThaoTacBepDto
    {
        public bool ok { get; set; }
        public string maLoi { get; set; }
        public string thongBao { get; set; }
        public long maChiTiet { get; set; }
        public int maMon { get; set; }
        public string tenMon { get; set; }
        public string tenBan { get; set; }
        public int soPhanHuy { get; set; }
        public int soChoCheBien { get; set; }
        public int soDangCheBien { get; set; }
        public List<DonChoKeyDto> donChoItems { get; set; }
    }

    public static class BepService
    {
        private static string ConnectionString => XuLy.ConnStr;

        private static ThongKeMenuBepDto LayThongKeMenuInternal(SqlConnection conn)
        {
            var stats = new ThongKeMenuBepDto
            {
                soChoCheBien = 0,
                soDangCheBien = 0,
                donChoItems = new List<DonChoKeyDto>()
            };

            const string sqlCounts = @"
                SELECT
                    SUM(CASE WHEN ct.TrangThai = N'ChoCheBien' THEN 1 ELSE 0 END) AS SoChoCheBien,
                    SUM(CASE WHEN ct.TrangThai = N'DangCheBien' THEN 1 ELSE 0 END) AS SoDangCheBien
                FROM ChiTietDonHang ct
                INNER JOIN DonHang dh ON dh.MaDonHang = ct.MaDonHang
                INNER JOIN PhienBan pb ON pb.MaPhien = dh.MaPhien AND pb.TrangThai = N'Mo'
                INNER JOIN Ban b ON b.MaBan = pb.MaBan AND b.DaXoa = 0
                WHERE ct.TrangThai IN (N'ChoCheBien', N'DangCheBien')
                  AND dh.TrangThai IN (N'ChoThanhToan', N'DaThanhToan')";

            using (var cmd = new SqlCommand(sqlCounts, conn))
            using (var rd = cmd.ExecuteReader())
            {
                if (rd.Read())
                {
                    stats.soChoCheBien = rd["SoChoCheBien"] == DBNull.Value ? 0 : Convert.ToInt32(rd["SoChoCheBien"]);
                    stats.soDangCheBien = rd["SoDangCheBien"] == DBNull.Value ? 0 : Convert.ToInt32(rd["SoDangCheBien"]);
                }
            }

            const string sqlKeys = @"
                SELECT ct.MaDonHang, ct.MaChiTiet
                FROM ChiTietDonHang ct
                INNER JOIN DonHang dh ON dh.MaDonHang = ct.MaDonHang
                INNER JOIN PhienBan pb ON pb.MaPhien = dh.MaPhien AND pb.TrangThai = N'Mo'
                INNER JOIN Ban b ON b.MaBan = pb.MaBan AND b.DaXoa = 0
                WHERE ct.TrangThai = N'ChoCheBien'
                  AND dh.TrangThai IN (N'ChoThanhToan', N'DaThanhToan')
                ORDER BY ct.MaDonHang DESC, ct.MaChiTiet ASC";

            using (var cmdKeys = new SqlCommand(sqlKeys, conn))
            using (var rdKeys = cmdKeys.ExecuteReader())
            {
                while (rdKeys.Read())
                {
                    stats.donChoItems.Add(new DonChoKeyDto
                    {
                        maDonHang = Convert.ToInt64(rdKeys["MaDonHang"]),
                        maChiTiet = Convert.ToInt64(rdKeys["MaChiTiet"])
                    });
                }
            }

            return stats;
        }

        public static ThongKeMenuBepDto LayThongKeMenu()
        {
            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    return LayThongKeMenuInternal(conn);
                }
            }
            catch
            {
                return new ThongKeMenuBepDto
                {
                    soChoCheBien = 0,
                    soDangCheBien = 0,
                    donChoItems = new List<DonChoKeyDto>()
                };
            }
        }

        internal static List<MonCheBienDto> LayMonTheoTrangThaiInternal(SqlConnection conn, string trangThai)
        {
            var result = new List<MonCheBienDto>();
            var itemMap = new Dictionary<long, MonCheBienDto>();

            const string sqlItems = @"
                SELECT
                    ct.MaChiTiet,
                    ct.MaDonHang,
                    ct.MaMon,
                    m.TenMon,
                    ct.SoLuong,
                    ct.GhiChu,
                    ct.TrangThai,
                    b.MaBan,
                    b.TenBan,
                    b.KhuVuc,
                    CASE WHEN dm.TenDanhMuc COLLATE Vietnamese_CI_AI IN (N'Nước uống', N'Đồ uống', N'Thức uống')
                         THEN N'Bar' ELSE N'Bếp' END AS Tram,
                    dh.ThoiGianTao,
                    CASE
                        WHEN DATEDIFF(SECOND, dh.ThoiGianTao, CURRENT_TIMESTAMP) < 0 THEN 0
                        ELSE DATEDIFF(SECOND, dh.ThoiGianTao, CURRENT_TIMESTAMP)
                    END AS SoGiayDaCho
                FROM ChiTietDonHang ct
                INNER JOIN DonHang dh ON dh.MaDonHang = ct.MaDonHang
                INNER JOIN PhienBan pb ON pb.MaPhien = dh.MaPhien AND pb.TrangThai = N'Mo'
                INNER JOIN Ban b ON b.MaBan = pb.MaBan AND b.DaXoa = 0
                INNER JOIN MonAn m ON m.MaMon = ct.MaMon
                INNER JOIN DanhMuc dm ON dm.MaDanhMuc = m.MaDanhMuc
                WHERE ct.TrangThai = @TrangThai
                  AND dh.TrangThai IN (N'ChoThanhToan', N'DaThanhToan')
                ORDER BY ct.MaChiTiet ASC;";

            using (var cmd = new SqlCommand(sqlItems, conn))
            {
                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 20).Value = trangThai;
                using (var rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        DateTime thoiGianTao = Convert.ToDateTime(rd["ThoiGianTao"]);
                        var dto = new MonCheBienDto
                        {
                            maChiTiet = Convert.ToInt64(rd["MaChiTiet"]),
                            maDonHang = Convert.ToInt64(rd["MaDonHang"]),
                            maMon = Convert.ToInt32(rd["MaMon"]),
                            tenMon = Convert.ToString(rd["TenMon"]),
                            soLuong = Convert.ToInt32(rd["SoLuong"]),
                            ghiChu = rd["GhiChu"] == DBNull.Value ? "" : Convert.ToString(rd["GhiChu"]).Trim(),
                            trangThai = Convert.ToString(rd["TrangThai"]),
                            maBan = Convert.ToInt32(rd["MaBan"]),
                            tenBan = Convert.ToString(rd["TenBan"]),
                            khuVuc = Convert.ToString(rd["KhuVuc"]),
                            tram = rd.GetString(rd.GetOrdinal("Tram")),
                            soGiayDaCho = Convert.ToInt32(rd["SoGiayDaCho"]),
                            thoiGianDat = thoiGianTao.ToString("HH:mm · dd/MM"),
                            toppings = new List<string>()
                        };
                        result.Add(dto);
                        itemMap[dto.maChiTiet] = dto;
                    }
                }
            }

            if (result.Count > 0)
            {
                const string sqlToppings = @"
                    SELECT ctt.MaChiTiet, t.TenTopping
                    FROM ChiTietDonHangTopping ctt
                    INNER JOIN Topping t ON t.MaTopping = ctt.MaTopping
                    INNER JOIN ChiTietDonHang ct ON ct.MaChiTiet = ctt.MaChiTiet
                    INNER JOIN DonHang dh ON dh.MaDonHang = ct.MaDonHang
                    WHERE ct.TrangThai = @TrangThai
                      AND dh.TrangThai IN (N'ChoThanhToan', N'DaThanhToan')
                    ORDER BY ctt.MaChiTiet ASC, t.MaTopping ASC";

                using (var cmdTop = new SqlCommand(sqlToppings, conn))
                {
                    cmdTop.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 20).Value = trangThai;
                    using (var rdTop = cmdTop.ExecuteReader())
                    {
                        while (rdTop.Read())
                        {
                            long maChiTiet = Convert.ToInt64(rdTop["MaChiTiet"]);
                            MonCheBienDto target;
                            if (itemMap.TryGetValue(maChiTiet, out target))
                            {
                                string tenTopping = Convert.ToString(rdTop["TenTopping"]).Trim();
                                if (!string.IsNullOrEmpty(tenTopping))
                                    target.toppings.Add(tenTopping);
                            }
                        }
                    }
                }
            }

            return result;
        }

        public static DonMoiResponseDto LayDanhSachDonMoi()
        {
            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    var items = LayMonTheoTrangThaiInternal(conn, "ChoCheBien");
                    var stats = LayThongKeMenuInternal(conn);

                    var orderMap = new Dictionary<long, DonMoiDto>();
                    var orderList = new List<DonMoiDto>();

                    foreach (var it in items)
                    {
                        DonMoiDto order;
                        if (!orderMap.TryGetValue(it.maDonHang, out order))
                        {
                            order = new DonMoiDto
                            {
                                maDonHang = it.maDonHang,
                                maBan = it.maBan,
                                tenBan = it.tenBan,
                                khuVuc = it.khuVuc,
                                thoiGianDat = it.thoiGianDat,
                                soGiayDaCho = it.soGiayDaCho,
                                soMon = 0,
                                danhSachMon = new List<MonCheBienDto>()
                            };
                            orderMap[it.maDonHang] = order;
                            orderList.Add(order);
                        }
                        order.danhSachMon.Add(it);
                        order.soMon = order.danhSachMon.Count;
                    }

                    return new DonMoiResponseDto
                    {
                        ok = true,
                        soChoCheBien = stats.soChoCheBien,
                        soDangCheBien = stats.soDangCheBien,
                        donChoItems = stats.donChoItems,
                        danhSachDon = orderList,
                        nguyenLieuSapHet = LayCanhBaoKhoDto()
                    };
                }
            }
            catch
            {
                return new DonMoiResponseDto
                {
                    ok = false,
                    thongBao = "Không thể tải danh sách đơn mới từ máy chủ.",
                    donChoItems = new List<DonChoKeyDto>(),
                    danhSachDon = new List<DonMoiDto>()
                };
            }
        }

        public static DanhSachMonTrangThaiResponseDto LayDanhSachMonTheoTrangThai(string trangThai)
        {
            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    var items = LayMonTheoTrangThaiInternal(conn, trangThai);
                    var stats = LayThongKeMenuInternal(conn);

                    return new DanhSachMonTrangThaiResponseDto
                    {
                        ok = true,
                        soChoCheBien = stats.soChoCheBien,
                        soDangCheBien = stats.soDangCheBien,
                        donChoItems = stats.donChoItems,
                        danhSach = items,
                        nguyenLieuSapHet = LayCanhBaoKhoDto()
                    };
                }
            }
            catch
            {
                return new DanhSachMonTrangThaiResponseDto
                {
                    ok = false,
                    thongBao = "Không thể tải danh sách món từ máy chủ.",
                    donChoItems = new List<DonChoKeyDto>(),
                    danhSach = new List<MonCheBienDto>()
                };
            }
        }

        public static KetQuaThaoTacBepDto BatDauCheBien(long maChiTiet)
        {
            if (maChiTiet <= 0)
            {
                return new KetQuaThaoTacBepDto
                {
                    ok = false,
                    maLoi = "KHONG_CON_CHO",
                    thongBao = "Món không còn ở trạng thái chờ chế biến."
                };
            }

            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();

                    const string sqlUpdate = @"
                        UPDATE ct
                        SET ct.TrangThai = N'DangCheBien'
                        FROM ChiTietDonHang ct
                        INNER JOIN DonHang dh ON dh.MaDonHang = ct.MaDonHang
                        INNER JOIN PhienBan pb ON pb.MaPhien = dh.MaPhien AND pb.TrangThai = N'Mo'
                        INNER JOIN Ban b ON b.MaBan = pb.MaBan AND b.DaXoa = 0
                        WHERE ct.MaChiTiet = @MaChiTiet
                          AND ct.TrangThai = N'ChoCheBien'
                          AND dh.TrangThai IN (N'ChoThanhToan', N'DaThanhToan')";

                    int affected;
                    using (var cmd = new SqlCommand(sqlUpdate, conn))
                    {
                        cmd.Parameters.Add("@MaChiTiet", SqlDbType.BigInt).Value = maChiTiet;
                        affected = cmd.ExecuteNonQuery();
                    }
                    if (affected == 0)
                    {
                        var statsFail = LayThongKeMenuInternal(conn);
                        return new KetQuaThaoTacBepDto
                        {
                            ok = false,
                            maLoi = "KHONG_CON_CHO",
                            maChiTiet = maChiTiet,
                            thongBao = "Món không còn ở trạng thái chờ chế biến.",
                            soChoCheBien = statsFail.soChoCheBien,
                            soDangCheBien = statsFail.soDangCheBien,
                            donChoItems = statsFail.donChoItems
                        };
                    }
                    string tenMon = "";
                    const string sqlInfo = @"
                        SELECT m.TenMon
                        FROM ChiTietDonHang ct
                        INNER JOIN MonAn m ON m.MaMon = ct.MaMon
                        WHERE ct.MaChiTiet = @MaChiTiet";

                    using (var cmdInfo = new SqlCommand(sqlInfo, conn))
                    {
                        cmdInfo.Parameters.Add("@MaChiTiet", SqlDbType.BigInt).Value = maChiTiet;
                        object val = cmdInfo.ExecuteScalar();
                        if (val != null && val != DBNull.Value)
                            tenMon = Convert.ToString(val);
                    }

                    var statsOk = LayThongKeMenuInternal(conn);
                    System.Threading.Tasks.Task.Run(() => CanhBaoKhoService.KiemTraVaGuiEmailTuDong());
                    return new KetQuaThaoTacBepDto
                    {
                        ok = true,
                        maChiTiet = maChiTiet,
                        tenMon = tenMon,
                        thongBao = "Đã nhận làm: " + tenMon,
                        soChoCheBien = statsOk.soChoCheBien,
                        soDangCheBien = statsOk.soDangCheBien,
                        donChoItems = statsOk.donChoItems
                    };
                }
            }
            catch
            {
                return new KetQuaThaoTacBepDto
                {
                    ok = false,
                    maLoi = "LOI_HE_THONG",
                    maChiTiet = maChiTiet,
                    thongBao = "Không thể cập nhật, vui lòng thử lại."
                };
            }
        }

        public static KetQuaThaoTacBepDto BatDauCheBienNhieu(long[] maChiTiets)
        {
            if (maChiTiets == null || maChiTiets.Length == 0)
                return new KetQuaThaoTacBepDto { ok = false, thongBao = "Chưa có món cần nhận chế biến." };

            int thanhCong = 0;
            KetQuaThaoTacBepDto last = null;
            foreach (long ma in maChiTiets.Distinct().Where(x => x > 0))
            {
                var kq = BatDauCheBien(ma);
                if (kq != null && kq.ok)
                {
                    thanhCong++;
                    last = kq;
                }
            }

            var stats = LayThongKeMenu();
            return new KetQuaThaoTacBepDto
            {
                ok = thanhCong > 0,
                thongBao = thanhCong > 0
                    ? ("Đã nhận chế biến " + thanhCong + " mục món theo mẻ.")
                    : "Các món đã được xử lý trước đó.",
                tenMon = last != null ? last.tenMon : "",
                soChoCheBien = stats.soChoCheBien,
                soDangCheBien = stats.soDangCheBien,
                donChoItems = stats.donChoItems
            };
        }

        public static KetQuaThaoTacBepDto BaoHoanThanhNhieu(long[] maChiTiets, int maTaiKhoan)
        {
            if (maChiTiets == null || maChiTiets.Length == 0)
                return new KetQuaThaoTacBepDto { ok = false, thongBao = "Chưa có món cần hoàn thành." };

            int thanhCong = 0;
            KetQuaThaoTacBepDto last = null;
            foreach (long ma in maChiTiets.Distinct().Where(x => x > 0))
            {
                var kq = BaoHoanThanh(ma, maTaiKhoan);
                if (kq != null && kq.ok)
                {
                    thanhCong++;
                    last = kq;
                }
            }

            var stats = LayThongKeMenu();
            return new KetQuaThaoTacBepDto
            {
                ok = thanhCong > 0,
                thongBao = thanhCong > 0
                    ? ("Đã hoàn thành " + thanhCong + " mục món và chuyển sang phục vụ.")
                    : "Các món đã được hoàn thành trước đó.",
                tenMon = last != null ? last.tenMon : "",
                soChoCheBien = stats.soChoCheBien,
                soDangCheBien = stats.soDangCheBien,
                donChoItems = stats.donChoItems
            };
        }

        private static List<NguyenLieuCanhBaoDto> LayCanhBaoKhoDto()
        {
            return XuLy.LayNguyenLieuSapHet().Select(x => new NguyenLieuCanhBaoDto
            {
                maNguyenLieu = x.MaNguyenLieu,
                tenNguyenLieu = x.TenNguyenLieu,
                donViTinh = x.DonViTinh,
                soLuongTon = x.SoLuongTon,
                daHet = x.DaHet
            }).ToList();
        }

        public static KetQuaThaoTacBepDto HuyChiTietMon(long maChiTiet, string lyDo, bool choPhepDangLam)
        {
            if (maChiTiet <= 0)
                return new KetQuaThaoTacBepDto { ok = false, maLoi = "MA_KHONG_HOP_LE", thongBao = "Mã món không hợp lệ." };

            string reason = (lyDo ?? "").Trim();
            if (string.IsNullOrEmpty(reason)) reason = "Bếp hủy món";
            if (reason.Length > 100) reason = reason.Substring(0, 100);

            try
            {
                using (var conn = XuLy.MoKetNoi())
                using (var tx = conn.BeginTransaction())
                {
                    long maDon = 0;
                    string trangThaiMon = null, trangThaiDon = null, ghiChuCu = "", tenMon = "", tenBan = "";

                    using (var cmd = new SqlCommand(@"
                        SELECT ct.MaDonHang, ct.TrangThai, dh.TrangThai, COALESCE(ct.GhiChu, N''), m.TenMon, b.TenBan
                        FROM dbo.ChiTietDonHang ct WITH (UPDLOCK)
                        INNER JOIN dbo.DonHang dh WITH (UPDLOCK) ON dh.MaDonHang = ct.MaDonHang
                        INNER JOIN dbo.PhienBan pb ON pb.MaPhien = dh.MaPhien AND pb.TrangThai = N'Mo'
                        INNER JOIN dbo.Ban b ON b.MaBan = pb.MaBan AND b.DaXoa = 0
                        INNER JOIN dbo.MonAn m ON m.MaMon = ct.MaMon
                        WHERE ct.MaChiTiet = @MaChiTiet", conn, tx))
                    {
                        cmd.Parameters.Add("@MaChiTiet", SqlDbType.BigInt).Value = maChiTiet;
                        using (var rd = cmd.ExecuteReader())
                        {
                            if (rd.Read())
                            {
                                maDon = rd.GetInt64(0);
                                trangThaiMon = rd.GetString(1);
                                trangThaiDon = rd.GetString(2);
                                ghiChuCu = rd.GetString(3);
                                tenMon = rd.GetString(4);
                                tenBan = rd.GetString(5);
                            }
                        }
                    }

                    bool hopLe = trangThaiMon == "ChoCheBien" || (choPhepDangLam && trangThaiMon == "DangCheBien");
                    if (maDon == 0 || !hopLe)
                    {
                        tx.Rollback();
                        return new KetQuaThaoTacBepDto
                        {
                            ok = false, maLoi = "KHONG_THE_HUY", maChiTiet = maChiTiet,
                            thongBao = "Món không còn ở trạng thái cho phép hủy."
                        };
                    }

                    string gcMoi = string.IsNullOrWhiteSpace(ghiChuCu) ? ("Hủy: " + reason) : (ghiChuCu + " | Hủy: " + reason);
                    if (gcMoi.Length > 200) gcMoi = gcMoi.Substring(0, 200);

                    using (var cmdUpd = new SqlCommand("UPDATE dbo.ChiTietDonHang SET TrangThai = N'DaHuy', GhiChu = @gc WHERE MaChiTiet = @id", conn, tx))
                    {
                        cmdUpd.Parameters.Add("@gc", SqlDbType.NVarChar, 200).Value = gcMoi;
                        cmdUpd.Parameters.Add("@id", SqlDbType.BigInt).Value = maChiTiet;
                        cmdUpd.ExecuteNonQuery();
                    }

                    XuLy.TinhLaiTongTienDon(conn, tx, maDon, trangThaiDon);
                    tx.Commit();

                    var statsOk = LayThongKeMenuInternal(conn);
                    System.Threading.Tasks.Task.Run(() => CanhBaoKhoService.KiemTraVaGuiEmailTuDong());
                    return new KetQuaThaoTacBepDto
                    {
                        ok = true,
                        maChiTiet = maChiTiet,
                        tenBan = tenBan,
                        tenMon = tenMon,
                        thongBao = string.Format("Đã hủy món {0} ({1}) — Lý do: {2}", tenMon, tenBan, reason),
                        soChoCheBien = statsOk.soChoCheBien,
                        soDangCheBien = statsOk.soDangCheBien,
                        donChoItems = statsOk.donChoItems
                    };
                }
            }
            catch
            {
                return new KetQuaThaoTacBepDto
                {
                    ok = false, maLoi = "HUY_THAT_BAI", maChiTiet = maChiTiet,
                    thongBao = "Không thể hủy món lúc này. Vui lòng thử lại."
                };
            }
        }

        public static KetQuaThaoTacBepDto BaoHetMon(int maMon)
        {
            if (maMon <= 0)
            {
                return new KetQuaThaoTacBepDto
                {
                    ok = false,
                    maLoi = "DA_BAO_HET",
                    thongBao = "Món đã được báo hết trước đó."
                };
            }

            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    using (var tx = conn.BeginTransaction())
                    {
                        try
                        {
                            string tenMon = "";
                            bool daHet = false;
                            bool tonTai = false;

                            const string sqlCheck = @"
                                SELECT TenMon, HetMon
                                FROM MonAn WITH (UPDLOCK, HOLDLOCK)
                                WHERE MaMon = @MaMon AND DaXoa = 0";

                            using (var cmdCheck = new SqlCommand(sqlCheck, conn, tx))
                            {
                                cmdCheck.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                                using (var rd = cmdCheck.ExecuteReader())
                                {
                                    if (rd.Read())
                                    {
                                        tonTai = true;
                                        tenMon = Convert.ToString(rd["TenMon"]);
                                        daHet = Convert.ToBoolean(rd["HetMon"]);
                                    }
                                }
                            }

                            if (!tonTai || daHet)
                            {
                                tx.Rollback();
                                var statsFail = LayThongKeMenuInternal(conn);
                                return new KetQuaThaoTacBepDto
                                {
                                    ok = false,
                                    maLoi = "DA_BAO_HET",
                                    maMon = maMon,
                                    tenMon = tenMon,
                                    thongBao = "Món đã được báo hết trước đó.",
                                    soChoCheBien = statsFail.soChoCheBien,
                                    soDangCheBien = statsFail.soDangCheBien,
                                    donChoItems = statsFail.donChoItems
                                };
                            }

                            const string sqlMarkOut = @"
                                UPDATE MonAn
                                SET HetMon = 1
                                WHERE MaMon = @MaMon AND HetMon = 0 AND DaXoa = 0";

                            using (var cmdMark = new SqlCommand(sqlMarkOut, conn, tx))
                            {
                                cmdMark.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                                if (cmdMark.ExecuteNonQuery() == 0)
                                {
                                    tx.Rollback();
                                    var statsFail2 = LayThongKeMenuInternal(conn);
                                    return new KetQuaThaoTacBepDto
                                    {
                                        ok = false,
                                        maLoi = "DA_BAO_HET",
                                        maMon = maMon,
                                        tenMon = tenMon,
                                        thongBao = "Món đã được báo hết trước đó.",
                                        soChoCheBien = statsFail2.soChoCheBien,
                                        soDangCheBien = statsFail2.soDangCheBien,
                                        donChoItems = statsFail2.donChoItems
                                    };
                                }
                            }

                            var affectedOrders = new HashSet<long>();
                            int soPhanHuy = 0;

                            const string sqlCancelPending = @"
                                UPDATE ct
                                SET ct.TrangThai = N'DaHuy'
                                OUTPUT INSERTED.MaDonHang, INSERTED.SoLuong
                                FROM ChiTietDonHang ct
                                INNER JOIN DonHang dh WITH (UPDLOCK) ON dh.MaDonHang = ct.MaDonHang
                                INNER JOIN PhienBan pb ON pb.MaPhien = dh.MaPhien AND pb.TrangThai = N'Mo'
                                INNER JOIN Ban b ON b.MaBan = pb.MaBan AND b.DaXoa = 0
                                WHERE ct.MaMon = @MaMon
                                  AND ct.TrangThai = N'ChoCheBien'
                                  AND dh.TrangThai IN (N'Nhap', N'ChoThanhToan')
                                  AND NOT EXISTS (SELECT 1 FROM GiaoDichThanhToan g
                                      WHERE g.MaDonHang = dh.MaDonHang AND g.TrangThai = N'ThanhCong')";

                            using (var cmdCancel = new SqlCommand(sqlCancelPending, conn, tx))
                            {
                                cmdCancel.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                                using (var rd = cmdCancel.ExecuteReader())
                                {
                                    while (rd.Read())
                                    {
                                        soPhanHuy += rd.GetInt32(1);
                                        affectedOrders.Add(Convert.ToInt64(rd[0]));
                                    }
                                }
                            }

                            if (affectedOrders.Count > 0)
                            {
                                decimal vatPercent = XuLy.VatPercent;
                                const string sqlRecalc = @"
                                    UPDATE DonHang
                                    SET TongTien = (
                                        SELECT ROUND(COALESCE(SUM(c.SoLuong * (c.DonGia + COALESCE(t.TongGia, 0))), 0) * (1 + @vat / 100.0), 0)
                                        FROM ChiTietDonHang c
                                        OUTER APPLY (
                                            SELECT SUM(tp.Gia) AS TongGia
                                            FROM ChiTietDonHangTopping tp
                                            WHERE tp.MaChiTiet = c.MaChiTiet
                                        ) t
                                        WHERE c.MaDonHang = @dh AND c.TrangThai <> N'DaHuy'
                                    )
                                    WHERE MaDonHang = @dh";

                                foreach (long maDonHang in affectedOrders)
                                {
                                    using (var cmdRecalc = new SqlCommand(sqlRecalc, conn, tx))
                                    {
                                        cmdRecalc.Parameters.Add("@dh", SqlDbType.BigInt).Value = maDonHang;
                                        cmdRecalc.Parameters.Add("@vat", SqlDbType.Decimal).Value = vatPercent;
                                        cmdRecalc.ExecuteNonQuery();
                                    }
                                }
                            }

                            tx.Commit();

                            var statsOk = LayThongKeMenuInternal(conn);
                            return new KetQuaThaoTacBepDto
                            {
                                ok = true,
                                maMon = maMon,
                                tenMon = tenMon,
                                soPhanHuy = soPhanHuy,
                                thongBao = string.Format("Đã báo hết món “{0}”.", tenMon),
                                soChoCheBien = statsOk.soChoCheBien,
                                soDangCheBien = statsOk.soDangCheBien,
                                donChoItems = statsOk.donChoItems
                            };
                        }
                        catch
                        {
                            tx.Rollback();
                            throw;
                        }
                    }
                }
            }
            catch
            {
                return new KetQuaThaoTacBepDto
                {
                    ok = false,
                    maLoi = "LOI_HE_THONG",
                    maMon = maMon,
                    thongBao = "Không thể cập nhật, vui lòng thử lại."
                };
            }
        }

        internal static KetQuaThaoTacBepDto BaoHoanThanh(long maChiTiet, int maNhanVien)
        {
            if (maChiTiet <= 0)
            {
                return new KetQuaThaoTacBepDto
                {
                    ok = false,
                    maLoi = "CAP_NHAT_THAT_BAI",
                    thongBao = "Không thể cập nhật, vui lòng thử lại."
                };
            }

            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();

                    string tenBan = "";
                    string tenMon = "";

                    const string sqlInfo = @"
                        SELECT b.TenBan, m.TenMon
                        FROM ChiTietDonHang ct
                        INNER JOIN DonHang dh ON dh.MaDonHang = ct.MaDonHang
                        INNER JOIN PhienBan pb ON pb.MaPhien = dh.MaPhien
                        INNER JOIN Ban b ON b.MaBan = pb.MaBan
                        INNER JOIN MonAn m ON m.MaMon = ct.MaMon
                        WHERE ct.MaChiTiet = @MaChiTiet";

                    using (var cmdInfo = new SqlCommand(sqlInfo, conn))
                    {
                        cmdInfo.Parameters.Add("@MaChiTiet", SqlDbType.BigInt).Value = maChiTiet;
                        using (var rd = cmdInfo.ExecuteReader())
                        {
                            if (rd.Read())
                            {
                                tenBan = Convert.ToString(rd["TenBan"]);
                                tenMon = Convert.ToString(rd["TenMon"]);
                            }
                        }
                    }

                    const string sqlUpdate = @"
                        SET NOCOUNT ON;
                        SET XACT_ABORT ON;
                        UPDATE ct
                        SET ct.TrangThai = N'SanSangPhucVu'
                        FROM ChiTietDonHang ct
                        INNER JOIN DonHang dh ON dh.MaDonHang = ct.MaDonHang
                        INNER JOIN PhienBan pb ON pb.MaPhien = dh.MaPhien AND pb.TrangThai = N'Mo'
                        INNER JOIN Ban b ON b.MaBan = pb.MaBan AND b.DaXoa = 0
                        WHERE ct.MaChiTiet = @MaChiTiet
                          AND ct.TrangThai = N'DangCheBien'
                          AND dh.TrangThai IN (N'ChoThanhToan', N'DaThanhToan');

                        IF @@ROWCOUNT=0
                        BEGIN
                            SELECT 0;
                            RETURN;
                        END;

                        DECLARE @yeuCau TABLE (MaNguyenLieu int PRIMARY KEY, SoLuong decimal(28,3));
                        ;WITH MonVaTopping AS (
                            SELECT ct.MaMon, ct.SoLuong FROM dbo.ChiTietDonHang ct WHERE ct.MaChiTiet=@MaChiTiet
                            UNION ALL
                            SELECT m.MaMon,ct.SoLuong
                            FROM dbo.ChiTietDonHang ct
                            JOIN dbo.ChiTietDonHangTopping t ON t.MaChiTiet=ct.MaChiTiet
                            JOIN dbo.MonAn m ON m.MaTopping=t.MaTopping
                            WHERE ct.MaChiTiet=@MaChiTiet
                        )
                        INSERT @yeuCau(MaNguyenLieu,SoLuong)
                        SELECT dk.MaNguyenLieu, SUM(dk.SoLuong * m.SoLuong)
                        FROM MonVaTopping m JOIN dbo.DinhMucKho dk ON dk.MaMon=m.MaMon
                        WHERE dk.SoLuong>0
                        GROUP BY dk.MaNguyenLieu;

                        DECLARE @xuat TABLE (MaNguyenLieu int, ThayDoi decimal(18,3), TonSau decimal(18,3));
                        UPDATE nl
                        SET SoLuongTon=nl.SoLuongTon-y.SoLuong
                        OUTPUT inserted.MaNguyenLieu, inserted.SoLuongTon-deleted.SoLuongTon, inserted.SoLuongTon
                            INTO @xuat(MaNguyenLieu,ThayDoi,TonSau)
                        FROM dbo.NguyenLieu nl JOIN @yeuCau y ON y.MaNguyenLieu=nl.MaNguyenLieu
                        WHERE nl.SoLuongTon>=y.SoLuong;

                        IF @@ROWCOUNT<>(SELECT COUNT(*) FROM @yeuCau)
                            THROW 51030, N'Không đủ nguyên liệu để chế biến món. Kiểm tra kho rồi thử lại.', 1;

                        INSERT dbo.LichSuKho(MaNguyenLieu,LoaiDieuChinh,SoLuongThayDoi,TonSau,LyDo,MaTaiKhoan)
                        SELECT MaNguyenLieu,N'TruTheoDon',ThayDoi,TonSau,
                            N'Hoàn thành chế biến chi tiết #' + CONVERT(nvarchar(20),@MaChiTiet),@NhanVien
                        FROM @xuat;
                        SELECT 1;";

                    int affected;
                    using (var tx = conn.BeginTransaction())
                    using (var cmd = new SqlCommand(sqlUpdate, conn, tx))
                    {
                        XuLy.KhoaCapNhatKho(conn, tx);
                        cmd.Parameters.Add("@MaChiTiet", SqlDbType.BigInt).Value = maChiTiet;
                        cmd.Parameters.Add("@NhanVien", SqlDbType.Int).Value = maNhanVien;
                        affected = (int)cmd.ExecuteScalar();
                        tx.Commit();
                    }
                    if (affected == 0)
                        return new KetQuaThaoTacBepDto
                        {
                            ok = false, maLoi = "CAP_NHAT_THAT_BAI", maChiTiet = maChiTiet,
                            thongBao = "Món không còn ở trạng thái đang chế biến."
                        };

                    var statsOk = LayThongKeMenuInternal(conn);
                    System.Threading.Tasks.Task.Run(() => CanhBaoKhoService.KiemTraVaGuiEmailTuDong());
                    return new KetQuaThaoTacBepDto
                    {
                        ok = true,
                        maChiTiet = maChiTiet,
                        tenBan = tenBan,
                        tenMon = tenMon,
                        thongBao = string.Format("Đã báo nhân viên phục vụ: {0} – {1}", tenBan, tenMon),
                        soChoCheBien = statsOk.soChoCheBien,
                        soDangCheBien = statsOk.soDangCheBien,
                        donChoItems = statsOk.donChoItems
                    };
                }
            }
            catch (SqlException ex) when (ex.Number == 51030)
            {
                return new KetQuaThaoTacBepDto { ok = false, maLoi = "KHONG_DU_KHO", maChiTiet = maChiTiet, thongBao = ex.Message };
            }
            catch
            {
                return new KetQuaThaoTacBepDto
                {
                    ok = false,
                    maLoi = "CAP_NHAT_THAT_BAI",
                    maChiTiet = maChiTiet,
                    thongBao = "Không thể cập nhật, vui lòng thử lại."
                };
            }
        }
    }
}

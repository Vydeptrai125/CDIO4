using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Linq;
using System.Web;

namespace BunDauQR
{
    // ===================== MODELS =====================
    [Serializable]
    public class BanInfo
    {
        public int MaBan { get; set; }
        public string TenBan { get; set; }
        public string KhuVuc { get; set; }
        public Guid MaQR { get; set; }
        public bool DaQuetQR { get; set; }
        public Guid? MaPhien { get; set; }
        public Guid? PhienDaXacNhan { get; set; }
    }

    public class DanhMucInfo
    {
        public int MaDanhMuc { get; set; }
        public string TenDanhMuc { get; set; }
        public int SoMon { get; set; }
        public string Icon { get; set; }
    }

    [Serializable]
    public class ToppingInfo
    {
        public int MaTopping { get; set; }
        public string TenTopping { get; set; }
        public decimal Gia { get; set; }
    }

    public class MonAnInfo
    {
        public int MaMon { get; set; }
        public int MaDanhMuc { get; set; }
        public string TenDanhMuc { get; set; }
        public string TenMon { get; set; }
        public decimal Gia { get; set; }
        public string HinhAnh { get; set; }
        public bool HetMon { get; set; }
        public bool LaTopping { get; set; }
    }

    [Serializable]
    public class CartItem
    {
        public int MaMon { get; set; }
        public string TenMon { get; set; }
        public decimal DonGia { get; set; }
        public int SoLuong { get; set; }
        public string GhiChu { get; set; }
        public string HinhAnh { get; set; }
        public string TenDanhMuc { get; set; }
        public bool LaTopping { get; set; }
        public List<ToppingInfo> Toppings { get; set; }

        public string ToppingText
        {
            get
            {
                return (Toppings == null || Toppings.Count == 0)
                    ? ""
                    : "+ " + string.Join(", ", Toppings.Select(t => t.TenTopping));
            }
        }

        public decimal ToppingTotal { get { return Toppings == null ? 0 : Toppings.Sum(t => t.Gia); } }
        public decimal DonGiaFull { get { return DonGia + ToppingTotal; } }
        public decimal LineTotal { get { return DonGiaFull * SoLuong; } }

        // Dòng mô tả nhỏ: x2 • Chả ốc, Bún thêm • Ít cay
        public string MoTa
        {
            get
            {
                var parts = new List<string>();
                parts.Add("x" + SoLuong);
                if (Toppings != null && Toppings.Count > 0)
                    parts.Add("+ " + string.Join(", ", Toppings.Select(t => t.TenTopping)));
                if (!string.IsNullOrEmpty(GhiChu)) parts.Add(GhiChu);
                return string.Join(" • ", parts);
            }
        }
    }

    public class DonInfo
    {
        public long MaDonHang { get; set; }
        public string PhuongThuc { get; set; }
        public string TrangThai { get; set; }
        public decimal TongTien { get; set; }
        public decimal DaDoiSoat { get; set; }
        public bool YeuCauOnlineHetHan { get; set; }
    }

    [Serializable]
    public sealed class LuotGoiMon
    {
        public Guid MaLuot { get; set; }
        public long MaDon { get; set; }
        public int MaBan { get; set; }
        public decimal TongLuot { get; set; }
        public string[] CacMon { get; set; }
        public string MaYeuCauOnline { get; set; }
    }

    public sealed class ChiTietMonDon
    {
        public long MaChiTiet { get; set; }
        public long MaDonHang { get; set; }
        public string TenMon { get; set; }
        public int SoLuong { get; set; }
        public decimal DonGia { get; set; }
        public string TrangThai { get; set; }
        public string GhiChu { get; set; }
    }

    public sealed class NguyenLieuSapHetInfo
    {
        public int MaNguyenLieu { get; set; }
        public string TenNguyenLieu { get; set; }
        public string DonViTinh { get; set; }
        public decimal SoLuongTon { get; set; }
        public decimal NguongCanhBao { get; set; }
        public int SoMonAnhHuong { get; set; }
        public string TenCacMonAnhHuong { get; set; }
        public bool DaHet => SoLuongTon <= 0;
    }

    // ===================== XỬ LÝ =====================
    public static class XuLy
    {
        static readonly CultureInfo Vi = new CultureInfo("vi-VN");
        static readonly string[] Icons = { "🍜", "🥩", "🥢", "🍵", "🍽️" };

        // Tên chuỗi kết nối khai báo trong Web.config
        const string TenChuoiKetNoi = "ChuoiKetNoi";

        /// <summary>Đọc chuỗi kết nối "ChuoiKetNoi" từ Web.config.</summary>
        public static string ConnStr
        {
            get
            {
                var cs = ConfigurationManager.ConnectionStrings[TenChuoiKetNoi];
                if (cs == null || string.IsNullOrWhiteSpace(cs.ConnectionString))
                    throw new ConfigurationErrorsException(
                        "Không tìm thấy chuỗi kết nối '" + TenChuoiKetNoi + "' trong Web.config.");
                var builder = new SqlConnectionStringBuilder(cs.ConnectionString);
                if (!builder.DataSource.StartsWith(@"(LocalDB)\", StringComparison.OrdinalIgnoreCase)
                    || string.IsNullOrEmpty(builder.AttachDBFilename) || !string.IsNullOrEmpty(builder.InitialCatalog))
                    return cs.ConnectionString;

                // LocalDB giữ đăng ký khi kết nối yêu cầu rõ tên database.
                // Dùng cùng tên theo đường dẫn mà Server Explorer tạo cho MDF này.
                const string thuMucDuLieu = "|DataDirectory|";
                string file = builder.AttachDBFilename;
                if (file.StartsWith(thuMucDuLieu, StringComparison.OrdinalIgnoreCase))
                {
                    string dataDirectory = AppDomain.CurrentDomain.GetData("DataDirectory") as string
                        ?? Path.Combine(HttpRuntime.AppDomainAppPath ?? AppDomain.CurrentDomain.BaseDirectory, "App_Data");
                    file = Path.Combine(dataDirectory, file.Substring(thuMucDuLieu.Length).TrimStart('\\', '/'));
                }

                string ten = Path.GetFullPath(file).ToUpperInvariant();
                if (ten.Length > 128)
                {
                    using (var sha = SHA256.Create())
                        ten = "BunDauQR_" + BitConverter.ToString(sha.ComputeHash(Encoding.UTF8.GetBytes(ten))).Replace("-", "");
                }
                builder.InitialCatalog = ten;
                return builder.ConnectionString;
            }
        }

        /// <summary>Tạo và mở sẵn một kết nối tới database (nhớ dùng trong using).</summary>
        public static SqlConnection MoKetNoi()
        {
            var cn = new SqlConnection(ConnStr);
            cn.Open();
            return cn;
        }

        /// <summary>Kiểm tra kết nối; trả về null nếu OK, ngược lại trả về thông báo lỗi.</summary>
        public static string KiemTraKetNoi()
        {
            try
            {
                using (var cn = MoKetNoi())
                using (var cmd = new SqlCommand("SELECT COUNT(*) FROM MonAn", cn))
                {
                    cmd.ExecuteScalar();
                }
                return null;
            }
            catch (Exception ex)
            {
                return ex.Message;
            }
        }

        public static decimal VatPercent
        {
            get
            {
                decimal v;
                return decimal.TryParse(ConfigurationManager.AppSettings["VatPercent"],
                    NumberStyles.Any, CultureInfo.InvariantCulture, out v) ? v : 0;
            }
        }

        // ---------- Định dạng ----------
        public static string Vnd(object v)
        {
            decimal d = (v == null || v == DBNull.Value) ? 0 : Convert.ToDecimal(v);
            return d.ToString("N0", Vi) + "đ";
        }

        const string AnhTrong =
            "data:image/svg+xml;charset=utf-8,%3Csvg xmlns='http://www.w3.org/2000/svg' width='400' height='300'%3E%3Crect width='100%25' height='100%25' fill='%23e7eeff'/%3E%3Ctext x='50%25' y='50%25' fill='%238c706f' font-family='sans-serif' font-size='18' text-anchor='middle'%3EChưa có ảnh%3C/text%3E%3C/svg%3E";

        static string ChuanHoa(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            string d = s.Normalize(NormalizationForm.FormD);
            var sb = new StringBuilder();
            foreach (char c in d)
            {
                if (CharUnicodeInfo.GetUnicodeCategory(c) == UnicodeCategory.NonSpacingMark) continue;
                if (c == 'đ' || c == 'Đ') { sb.Append('d'); continue; }
                if (char.IsLetterOrDigit(c)) sb.Append(char.ToLowerInvariant(c));
            }
            return sb.ToString();
        }

        /// <summary>Quét các thư mục ảnh (img, KH/img, Images...) và lập chỉ mục tên file -> URL (1 lần / request).</summary>
        static Dictionary<string, string> ChiMucAnh()
        {
            var ctx = HttpContext.Current;
            var cached = ctx.Items["ChiMucAnh"] as Dictionary<string, string>;
            if (cached != null) return cached;

            var map = new Dictionary<string, string>();
            string root = ctx.Server.MapPath("~/").TrimEnd('\\', '/');
            string baseUrl = VirtualPathUtility.ToAbsolute("~/");

            var folders = new List<string>();
            string cfg = ConfigurationManager.AppSettings["ImageFolder"];
            if (!string.IsNullOrEmpty(cfg)) folders.Add(cfg);
            folders.AddRange(new[] { "~/img/", "~/KH/img/", "~/Images/", "~/images/", "~/Content/img/" });

            var done = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (var f in folders)
            {
                string phys;
                try { phys = ctx.Server.MapPath(f); } catch { continue; }
                if (!Directory.Exists(phys) || !done.Add(phys)) continue;

                foreach (var file in Directory.GetFiles(phys, "*.*", SearchOption.AllDirectories))
                {
                    string ext = Path.GetExtension(file).ToLowerInvariant();
                    if (ext != ".jpg" && ext != ".jpeg" && ext != ".png" && ext != ".webp" && ext != ".gif" && ext != ".jfif") continue;

                    string rel = file.Substring(root.Length).Replace('\\', '/').TrimStart('/');
                    string url = baseUrl + string.Join("/", rel.Split('/').Select(x => Uri.EscapeDataString(x)));

                    string k1 = "f:" + Path.GetFileName(file).ToLowerInvariant();
                    string k2 = "n:" + ChuanHoa(Path.GetFileNameWithoutExtension(file));
                    if (!map.ContainsKey(k1)) map[k1] = url;
                    if (!map.ContainsKey(k2)) map[k2] = url;
                }
            }
            ctx.Items["ChiMucAnh"] = map;
            return map;
        }

        public static string UrlAnh(object file) { return UrlAnh(file, null); }

        /// <summary>
        /// Tìm ảnh món theo thứ tự: đúng tên file trong DB -> tên file không phân biệt hoa/thường/dấu/gạch dưới
        /// -> tên món. Không thấy thì trả về ảnh "Chưa có ảnh".
        /// </summary>
        public static string UrlAnh(object file, object tenMon)
        {
            string f = file == null || file == DBNull.Value ? "" : file.ToString().Trim();
            if (f.StartsWith("http", StringComparison.OrdinalIgnoreCase) || f.StartsWith("data:", StringComparison.OrdinalIgnoreCase))
                return f;
            if (f.StartsWith("~/")) return VirtualPathUtility.ToAbsolute(f);

            var map = ChiMucAnh();
            string v;
            if (f.Length > 0)
            {
                string name = Path.GetFileName(f.Replace('\\', '/'));
                if (map.TryGetValue("f:" + name.ToLowerInvariant(), out v)) return v;
                if (map.TryGetValue("n:" + ChuanHoa(Path.GetFileNameWithoutExtension(name)), out v)) return v;
            }
            string ten = tenMon == null ? "" : tenMon.ToString();
            if (ten.Length > 0 && map.TryGetValue("n:" + ChuanHoa(ten), out v)) return v;
            return AnhTrong;
        }

        // ---------- Helper SQL ----------
        static DataTable Query(string sql, params SqlParameter[] ps)
        {
            using (var cn = new SqlConnection(ConnStr))
            using (var da = new SqlDataAdapter(sql, cn))
            {
                if (ps != null) da.SelectCommand.Parameters.AddRange(ps);
                var dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        static SqlCommand Cmd(SqlConnection cn, SqlTransaction tx, string sql, params SqlParameter[] ps)
        {
            var c = new SqlCommand(sql, cn, tx);
            if (ps != null) c.Parameters.AddRange(ps);
            return c;
        }

        static SqlParameter P(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        // ---------- Thực đơn ----------
        static readonly object KhoaCauTrucTopping = new object();
        static volatile bool DaKiemTraCauTrucTopping;
        static bool ChanThayDoiCauTruc
        {
            get { return string.Equals(ConfigurationManager.AppSettings["DisableRuntimeSchemaChanges"], "true", StringComparison.OrdinalIgnoreCase); }
        }

        internal static void DamBaoCauTrucTopping()
        {
            if (DaKiemTraCauTrucTopping) return;

            lock (KhoaCauTrucTopping)
            {
                if (DaKiemTraCauTrucTopping) return;

                using (var cn = MoKetNoi())
                using (var cmd = new SqlCommand(@"SELECT CASE
                    WHEN COL_LENGTH(N'dbo.MonAn', N'MaTopping') IS NULL
                      OR COL_LENGTH(N'dbo.Topping', N'MaMon') IS NOT NULL
                      OR (@chiDoc = 1 AND COL_LENGTH(N'dbo.Topping', N'HinhAnh') IS NULL)
                    THEN 1 ELSE 0 END", cn))
                {
                    bool chiDoc = ChanThayDoiCauTruc;
                    cmd.Parameters.Add("@chiDoc", SqlDbType.Bit).Value = chiDoc;
                    bool canCapNhat = (int)cmd.ExecuteScalar() == 1;
                    if (chiDoc && canCapNhat)
                        throw new InvalidOperationException("Cơ sở dữ liệu thiếu cấu trúc topping của BunDauQR.");

                    if (!chiDoc && !canCapNhat)
                    {
                        cmd.CommandText = @"SELECT CASE
                            WHEN NOT EXISTS (SELECT 1 FROM dbo.MonAn WHERE MaTopping IS NOT NULL AND DaXoa = 0)
                              OR EXISTS (
                                  SELECT 1 FROM dbo.Topping t
                                  WHERE NOT EXISTS (SELECT 1 FROM dbo.MonAn m WHERE m.MaTopping = t.MaTopping)
                              )
                            THEN 1 ELSE 0 END";
                        canCapNhat = (int)cmd.ExecuteScalar() == 1;
                    }

                    if (!chiDoc)
                    {
                        if (canCapNhat)
                            ChayKhoiSqlTopping(cmd, "CapNhatCauTrucTopping");

                        ChayKhoiSqlTopping(cmd, "CapNhatAnhTopping");
                    }
                }

                DaKiemTraCauTrucTopping = true;
            }
        }

        static void ChayKhoiSqlTopping(SqlCommand cmd, string tenKhoi)
        {
            using (var script = typeof(XuLy).Assembly.GetManifestResourceStream("BunDauQR.SQLQuery1.sql"))
            using (var reader = new StreamReader(script))
            {
                string pattern = @"(?m)^-- BEGIN " + Regex.Escape(tenKhoi)
                    + @"\r?\n(?<sql>[\s\S]*?)^-- END " + Regex.Escape(tenKhoi) + @"\r?$";
                var batch = Regex.Match(reader.ReadToEnd(), pattern);
                if (!batch.Success)
                    throw new InvalidOperationException("Không tìm thấy đoạn SQL cập nhật " + tenKhoi + " trong SQLQuery1.sql.");

                cmd.CommandText = batch.Groups["sql"].Value;
                cmd.ExecuteNonQuery();
            }
        }

        public static List<DanhMucInfo> LayDanhMuc()
        {
            DamBaoCauTrucTopping();
            var dt = Query(@"SELECT d.MaDanhMuc, d.TenDanhMuc, COUNT(m.MaMon) AS SoMon
                             FROM DanhMuc d
                             INNER JOIN MonAn m ON m.MaDanhMuc = d.MaDanhMuc AND m.DaXoa = 0 AND m.MaTopping IS NULL
                             GROUP BY d.MaDanhMuc, d.TenDanhMuc
                             ORDER BY d.MaDanhMuc");
            var list = new List<DanhMucInfo>();
            int i = 0;
            foreach (DataRow r in dt.Rows)
            {
                list.Add(new DanhMucInfo
                {
                    MaDanhMuc = (int)r["MaDanhMuc"],
                    TenDanhMuc = (string)r["TenDanhMuc"],
                    SoMon = (int)r["SoMon"],
                    Icon = Icons[i % Icons.Length]
                });
                i++;
            }
            return list;
        }

        // Tồn giữ được tính từ món chờ hoặc đang chế biến của các phiên còn mở.
        private const string NhuCauKhoSql = @"
            ;WITH ChiTietCho AS (
                SELECT c.MaChiTiet, c.MaDonHang, c.MaMon, c.SoLuong
                FROM dbo.ChiTietDonHang c
                JOIN dbo.DonHang d ON d.MaDonHang=c.MaDonHang
                JOIN dbo.PhienBan p ON p.MaPhien=d.MaPhien AND p.TrangThai=N'Mo'
                WHERE c.TrangThai IN (N'ChoCheBien', N'DangCheBien')
                  AND d.TrangThai IN (N'Nhap', N'ChoThanhToan', N'DaThanhToan')
            ), MonVaTopping AS (
                SELECT c.MaDonHang, c.MaMon, c.SoLuong FROM ChiTietCho c
                UNION ALL
                SELECT c.MaDonHang, m.MaMon, c.SoLuong
                FROM ChiTietCho c
                JOIN dbo.ChiTietDonHangTopping t ON t.MaChiTiet=c.MaChiTiet
                JOIN dbo.MonAn m ON m.MaTopping=t.MaTopping
            ), NhuCauTheoDon AS (
                SELECT m.MaDonHang, dk.MaNguyenLieu, SUM(dk.SoLuong*m.SoLuong) AS SoLuong
                FROM MonVaTopping m
                JOIN dbo.DinhMucKho dk ON dk.MaMon=m.MaMon AND dk.SoLuong>0
                GROUP BY m.MaDonHang, dk.MaNguyenLieu
            ), TonGiu AS (
                SELECT MaNguyenLieu, CAST(SUM(SoLuong) AS decimal(28,3)) AS SoLuong
                FROM NhuCauTheoDon
                GROUP BY MaNguyenLieu
            )
        ";

        internal static void KhoaCapNhatKho(SqlConnection cn, SqlTransaction tx)
        {
            using (var cmd = Cmd(cn, tx, @"
                DECLARE @ketQua int;
                EXEC @ketQua=sys.sp_getapplock @Resource=N'BunDauQR.Kho', @LockMode=N'Exclusive',
                     @LockOwner=N'Transaction', @LockTimeout=5000;
                SELECT @ketQua;"))
            {
                if ((int)cmd.ExecuteScalar() < 0)
                    throw new InvalidOperationException("Kho đang được cập nhật. Vui lòng thử lại.");
            }
        }

        internal static void KiemTraTonGiuNguyenLieu(SqlConnection cn, SqlTransaction tx, int maNguyenLieu)
        {
            using (var cmd = Cmd(cn, tx, NhuCauKhoSql + @"
                SELECT TOP (1) 1
                FROM TonGiu g
                JOIN dbo.NguyenLieu nl ON nl.MaNguyenLieu=g.MaNguyenLieu
                WHERE g.MaNguyenLieu=@ma AND nl.SoLuongTon<g.SoLuong",
                P("@ma", maNguyenLieu)))
            {
                if (cmd.ExecuteScalar() != null)
                    throw new InvalidOperationException("Số lượng tồn sẽ thấp hơn lượng nguyên liệu đang dành cho các đơn đã nhận.");
            }
        }

        public static List<MonAnInfo> LayMonAn()
        {
            return LayMonAn(null);
        }

        private static List<MonAnInfo> LayMonAn(int? maMon)
        {
            DamBaoCauTrucTopping();
            var locMon = maMon.HasValue ? " AND m.MaMon=@maMon" : "";
            var thamSo = maMon.HasValue ? new[] { P("@maMon", maMon.Value) } : new SqlParameter[0];
            var dtMon = Query(NhuCauKhoSql + @"SELECT m.MaMon, m.MaDanhMuc, d.TenDanhMuc,
                                       CAST(CASE WHEN m.HetMon=1 OR EXISTS (
                                           SELECT 1 FROM dbo.DinhMucKho dk JOIN dbo.NguyenLieu nl ON nl.MaNguyenLieu=dk.MaNguyenLieu
                                           LEFT JOIN TonGiu g ON g.MaNguyenLieu=dk.MaNguyenLieu
                                           WHERE dk.MaMon=m.MaMon AND dk.SoLuong>0
                                             AND nl.SoLuongTon<dk.SoLuong+COALESCE(g.SoLuong,0)
                                       ) THEN 1 ELSE 0 END AS bit) AS HetMon, m.MaTopping,
                                       CASE WHEN m.MaTopping IS NULL THEN m.HinhAnh ELSE t.HinhAnh END AS HinhAnh,
                                       COALESCE(t.TenTopping, m.TenMon) AS TenMon,
                                       COALESCE(t.Gia, m.Gia) AS Gia
                                FROM MonAn m JOIN DanhMuc d ON d.MaDanhMuc = m.MaDanhMuc
                                LEFT JOIN Topping t ON t.MaTopping = m.MaTopping
                                WHERE m.DaXoa = 0" + locMon + " ORDER BY m.MaDanhMuc, m.MaMon", thamSo);
            var list = new List<MonAnInfo>();
            foreach (DataRow r in dtMon.Rows)
            {
                int ma = (int)r["MaMon"];
                list.Add(new MonAnInfo
                {
                    MaMon = ma,
                    MaDanhMuc = (int)r["MaDanhMuc"],
                    TenDanhMuc = (string)r["TenDanhMuc"],
                    TenMon = (string)r["TenMon"],
                    Gia = (decimal)r["Gia"],
                    HinhAnh = r["HinhAnh"] == DBNull.Value ? "" : (string)r["HinhAnh"],
                    HetMon = (bool)r["HetMon"],
                    LaTopping = r["MaTopping"] != DBNull.Value
                });
            }
            return list;
        }

        public static MonAnInfo LayMon(int maMon)
        {
            return LayMonAn(maMon).FirstOrDefault();
        }

        // ---------- Bàn (lưu trong Session) ----------
        static BanInfo ToBan(DataTable dt)
        {
            if (dt.Rows.Count == 0) return null;
            var r = dt.Rows[0];
            return new BanInfo
            {
                MaBan = (int)r["MaBan"],
                TenBan = (string)r["TenBan"],
                KhuVuc = (string)r["KhuVuc"],
                MaQR = (Guid)r["MaQR"],
                MaPhien = r.Field<Guid?>("MaPhien")
            };
        }

        /// <summary>
        /// Gọi khi vào trang khách:
        /// - Nếu URL có tham số ?qr=... (qr != null): chỉ chấp nhận GUID hợp lệ khớp Ban.MaQR (DaXoa = 0).
        ///   Nếu sai định dạng hoặc không tồn tại/đã xóa thì xóa Session["Ban"] và trả về thông báo lỗi (không fallback DefaultMaBan).
        /// - Nếu URL không có mã QR: chỉ tiếp tục dùng bàn đã quét trong phiên trình duyệt.
        /// Trả về null nếu hợp lệ, ngược lại trả về thông báo lỗi.
        /// </summary>
        public static string KhoiTaoBan(string qr)
        {
            const string sql = @"SELECT b.MaBan, b.TenBan, b.KhuVuc, b.MaQR, p.MaPhien
                                FROM dbo.Ban b
                                LEFT JOIN dbo.PhienBan p ON p.MaBan=b.MaBan AND p.TrangThai=N'Mo'
                                WHERE b.DaXoa=0";
            var banCu = BanHienTai;
            var session = HttpContext.Current?.Session;

            // Kiểm tra xem phiên hiện tại của khách có vừa được nhân viên dời sang bàn khác không
            bool daBiNhanVienDoiBan = false;
            Guid? maQrTruocKhiDoi = null;
            if (banCu != null && banCu.MaPhien.HasValue)
            {
                var banTheoPhien = ToBan(Query(@"SELECT b.MaBan, b.TenBan, b.KhuVuc, b.MaQR, p.MaPhien
                                                 FROM dbo.PhienBan p
                                                 INNER JOIN dbo.Ban b ON b.MaBan=p.MaBan AND b.DaXoa=0
                                                 WHERE p.MaPhien=@p AND p.TrangThai=N'Mo'", P("@p", banCu.MaPhien.Value)));
                if (banTheoPhien != null && banTheoPhien.MaBan != banCu.MaBan)
                {
                    daBiNhanVienDoiBan = true;
                    maQrTruocKhiDoi = banCu.MaQR;
                    CapNhatBanTrongPhien(banCu, banTheoPhien);
                    banCu = BanHienTai;
                    if (session != null) session["KH_ThongBaoDoiBan"] = banTheoPhien.TenBan;
                }
            }

            if (qr != null)
            {
                Guid g;
                if (Guid.TryParse(qr.Trim(), out g))
                {
                    var b = ToBan(Query(sql + " AND b.MaQR=@q", P("@q", g)));
                    if (b != null)
                    {
                        // Nếu khách bấm F5 link QR bàn cũ đúng lúc nhân viên vừa dời sang bàn mới -> giữ nguyên ở bàn mới
                        if (daBiNhanVienDoiBan && maQrTruocKhiDoi.HasValue && b.MaQR == maQrTruocKhiDoi.Value)
                        {
                            return null;
                        }

                        // Nếu khách đang có phiên mở ở bàn cũ (đã gọi món) và quét QR 1 bàn TRỐNG khác -> đề xuất tự dời bàn
                        if (banCu != null && banCu.MaBan != b.MaBan && banCu.MaPhien.HasValue
                            && !b.MaPhien.HasValue && LuotDaGui.Any(x => x.MaBan == banCu.MaBan))
                        {
                            var phienCuConMo = ToBan(Query(@"SELECT b.MaBan, b.TenBan, b.KhuVuc, b.MaQR, p.MaPhien
                                                             FROM dbo.PhienBan p
                                                             INNER JOIN dbo.Ban b ON b.MaBan=p.MaBan AND b.DaXoa=0
                                                             WHERE p.MaPhien=@p AND p.TrangThai=N'Mo'", P("@p", banCu.MaPhien.Value)));
                            if (phienCuConMo != null && phienCuConMo.MaBan == banCu.MaBan)
                            {
                                b.DaQuetQR = true;
                                if (session != null) session["KH_DeXuatDoiBan"] = Tuple.Create(banCu, b);
                                return null;
                            }
                        }

                        // Tự động đóng phiên cũ nếu bàn đã thanh toán & lên hết món (nhân viên quên bấm dọn bàn)
                        // và khách vừa quét là thiết bị mới (không thuộc phiên cũ)
                        if (b.MaPhien.HasValue
                            && (banCu == null || banCu.MaPhien != b.MaPhien)
                            && !LuotDaGui.Any(x => x.MaBan == b.MaBan))
                        {
                            if (TuDongDongPhienDaXong(b.MaBan, b.MaPhien.Value))
                                b.MaPhien = null;
                        }

                        if (session != null) session.Remove("KH_DeXuatDoiBan");
                        if (banCu != null && (banCu.MaQR != b.MaQR
                            || (banCu.MaPhien.HasValue && banCu.MaPhien != b.MaPhien)))
                            DatLaiGioVaLuotGoi();
                        else if (banCu != null && banCu.PhienDaXacNhan == b.MaPhien)
                            b.PhienDaXacNhan = banCu.PhienDaXacNhan;
                        b.DaQuetQR = true;
                        BanHienTai = b;
                        return null;
                    }
                }

                if (banCu != null) DatLaiGioVaLuotGoi();
                BanHienTai = null;
                return "Mã QR không hợp lệ hoặc bàn không tồn tại.";
            }

            if (banCu != null && banCu.DaQuetQR)
            {
                var refreshed = ToBan(Query(sql + " AND b.MaQR=@q", P("@q", banCu.MaQR)));
                if (refreshed != null)
                {
                    refreshed.DaQuetQR = true;
                    refreshed.MaPhien = banCu.MaPhien ?? refreshed.MaPhien;
                    refreshed.PhienDaXacNhan = banCu.PhienDaXacNhan;
                    BanHienTai = refreshed;
                    return null;
                }
                DatLaiGioVaLuotGoi();
                BanHienTai = null;
                return "Bàn đã thay đổi. Vui lòng quét lại mã QR tại bàn.";
            }

            BanHienTai = null;
            return null;
        }

        private static bool TuDongDongPhienDaXong(int maBan, Guid maPhien)
        {
            try
            {
                using (var cn = MoKetNoi())
                using (var tx = cn.BeginTransaction())
                {
                    try
                    {
                        using (var cmd = Cmd(cn, tx, @"
IF EXISTS (SELECT 1 FROM dbo.Ban WITH (UPDLOCK, HOLDLOCK) WHERE MaBan = @b AND DaXoa = 0)
   AND EXISTS (SELECT 1 FROM dbo.PhienBan WHERE MaPhien = @p AND MaBan = @b AND TrangThai = N'Mo')
   AND EXISTS (SELECT 1 FROM dbo.DonHang WHERE MaPhien = @p AND TrangThai = N'DaThanhToan')
   AND NOT EXISTS (SELECT 1 FROM dbo.DonHang WHERE MaPhien = @p AND TrangThai IN (N'Nhap', N'ChoThanhToan'))
   AND NOT EXISTS (
       SELECT 1 FROM dbo.DonHang x
       JOIN dbo.ChiTietDonHang c ON c.MaDonHang = x.MaDonHang
       WHERE x.MaPhien = @p AND x.TrangThai = N'DaThanhToan'
         AND c.TrangThai IN (N'ChoCheBien', N'DangCheBien', N'SanSangPhucVu'))
BEGIN
    UPDATE dbo.PhienBan SET TrangThai = N'Dong', ThoiGianDong = CURRENT_TIMESTAMP WHERE MaPhien = @p;
    UPDATE dbo.Ban SET TrangThai = N'Trong' WHERE MaBan = @b;
    SELECT 1;
END
ELSE
    SELECT 0;", P("@b", maBan), P("@p", maPhien)))
                        {
                            bool daDong = Convert.ToInt32(cmd.ExecuteScalar()) == 1;
                            tx.Commit();
                            return daDong;
                        }
                    }
                    catch
                    {
                        tx.Rollback();
                        return false;
                    }
                }
            }
            catch
            {
                return false;
            }
        }

        internal static void CapNhatBanTrongPhien(BanInfo banCu, BanInfo banMoi)
        {
            if (banMoi == null) return;
            banMoi.DaQuetQR = true;
            if (banCu != null)
            {
                banMoi.MaPhien = banMoi.MaPhien ?? banCu.MaPhien;
                banMoi.PhienDaXacNhan = banCu.PhienDaXacNhan;
                foreach (var luot in LuotDaGui.Where(x => x.MaBan == banCu.MaBan))
                    luot.MaBan = banMoi.MaBan;
            }
            BanHienTai = banMoi;
        }

        public static bool DoiBanPhien(Guid maPhien, int maBanCu, int maBanMoi, out string thongBao)
        {
            if (maBanCu <= 0 || maBanMoi <= 0 || maBanCu == maBanMoi)
            {
                thongBao = "Vui lòng chọn bàn đích khác với bàn hiện tại.";
                return false;
            }

            using (var cn = MoKetNoi())
            using (var tx = cn.BeginTransaction())
            {
                try
                {
                    int b1 = Math.Min(maBanCu, maBanMoi), b2 = Math.Max(maBanCu, maBanMoi);
                    string tenCu = null, tenMoi = null;
                    using (var cmdLock = Cmd(cn, tx,
                        "SELECT MaBan, TenBan FROM dbo.Ban WITH (UPDLOCK, HOLDLOCK) WHERE MaBan IN (@b1, @b2) AND DaXoa = 0 ORDER BY MaBan",
                        P("@b1", b1), P("@b2", b2)))
                    using (var rd = cmdLock.ExecuteReader())
                    {
                        while (rd.Read())
                        {
                            int id = rd.GetInt32(0);
                            if (id == maBanCu) tenCu = rd.GetString(1);
                            if (id == maBanMoi) tenMoi = rd.GetString(1);
                        }
                    }

                    if (tenCu == null || tenMoi == null)
                    {
                        tx.Rollback();
                        thongBao = "Không tìm thấy bàn nguồn hoặc bàn đích.";
                        return false;
                    }

                    object hasOld = Cmd(cn, tx,
                        "SELECT 1 FROM dbo.PhienBan WHERE MaPhien = @p AND MaBan = @cu AND TrangThai = N'Mo'",
                        P("@p", maPhien), P("@cu", maBanCu)).ExecuteScalar();
                    if (hasOld == null)
                    {
                        tx.Rollback();
                        thongBao = "Phiên của bàn cũ đã đóng hoặc đã được dời trước đó.";
                        return false;
                    }

                    object hasTarget = Cmd(cn, tx,
                        "SELECT 1 FROM dbo.PhienBan WHERE MaBan = @moi AND TrangThai = N'Mo'",
                        P("@moi", maBanMoi)).ExecuteScalar();
                    if (hasTarget != null)
                    {
                        tx.Rollback();
                        thongBao = tenMoi + " hiện đang có khách. Vui lòng chọn bàn trống khác.";
                        return false;
                    }

                    Cmd(cn, tx, "UPDATE dbo.PhienBan SET MaBan = @moi WHERE MaPhien = @p",
                        P("@moi", maBanMoi), P("@p", maPhien)).ExecuteNonQuery();
                    Cmd(cn, tx, "UPDATE dbo.Ban SET TrangThai = N'Trong' WHERE MaBan = @cu",
                        P("@cu", maBanCu)).ExecuteNonQuery();
                    Cmd(cn, tx, "UPDATE dbo.Ban SET TrangThai = N'DangDung' WHERE MaBan = @moi",
                        P("@moi", maBanMoi)).ExecuteNonQuery();

                    tx.Commit();
                    thongBao = "Đã dời phiên từ " + tenCu + " sang " + tenMoi + ".";
                    return true;
                }
                catch (SqlException ex)
                {
                    tx.Rollback();
                    System.Diagnostics.Trace.TraceError("DoiBanPhien: {0}", ex);
                    thongBao = "Không thể dời bàn lúc này. Vui lòng thử lại.";
                    return false;
                }
            }
        }

        internal static void ChuyenSangBanMoiBoQuaCu(BanInfo banMoi)
        {
            var session = HttpContext.Current?.Session;
            if (session != null) session.Remove("KH_DeXuatDoiBan");
            DatLaiGioVaLuotGoi();
            if (banMoi != null)
            {
                banMoi.DaQuetQR = true;
                BanHienTai = banMoi;
            }
        }

        private static void DatLaiGioVaLuotGoi()
        {
            var session = HttpContext.Current.Session;
            foreach (string key in new[] { "Gio", "LoiNhan", "MenuUndo", "LuotGoiMon", "LanMoThanhToan" })
                session.Remove(key);
        }

        internal static List<LuotGoiMon> LuotDaGui
        {
            get
            {
                var session = HttpContext.Current.Session;
                var luot = session["LuotGoiMon"] as List<LuotGoiMon>;
                if (luot == null) session["LuotGoiMon"] = luot = new List<LuotGoiMon>();
                return luot;
            }
        }

        public static BanInfo BanHienTai
        {
            get { return HttpContext.Current.Session["Ban"] as BanInfo; }
            set { HttpContext.Current.Session["Ban"] = value; }
        }

        internal static bool YeuCauMaPhienBan =>
            string.Equals(ConfigurationManager.AppSettings["RequireTableVisitCode"], "true", StringComparison.OrdinalIgnoreCase);

        internal static string MaXacNhanBan(Guid phien) => phien.ToString("N").Substring(0, 8).ToUpperInvariant();

        internal static bool XacNhanMaPhienBan(BanInfo ban, string ma)
        {
            var dt = Query(@"SELECT p.MaPhien FROM dbo.PhienBan p
                            JOIN dbo.Ban b ON b.MaBan=p.MaBan
                            WHERE b.MaQR=@qr AND b.DaXoa=0 AND p.TrangThai=N'Mo'", P("@qr", ban.MaQR));
            if (dt.Rows.Count == 0) return false;

            var phien = dt.Rows[0].Field<Guid>("MaPhien");
            if (ban.MaPhien.HasValue && ban.MaPhien != phien) return false;
            if (!string.Equals(MaXacNhanBan(phien), ma, StringComparison.OrdinalIgnoreCase)) return false;
            ban.MaPhien = ban.PhienDaXacNhan = phien;
            return true;
        }

        // ---------- Giỏ hàng (Session) ----------
        public static List<CartItem> Gio
        {
            get
            {
                var ss = HttpContext.Current.Session;
                var g = ss["Gio"] as List<CartItem>;
                if (g == null) { g = new List<CartItem>(); ss["Gio"] = g; }
                return g;
            }
        }

        internal static CartItem ThemVaoGio(MonAnInfo mon, int soLuong, string ghiChu)
        {
            if (soLuong < 1) soLuong = 1;
            ghiChu = (ghiChu ?? "").Trim();
            if (ghiChu.Length > 200) ghiChu = ghiChu.Substring(0, 200);

            foreach (var it in Gio)
            {
                if (it.MaMon == mon.MaMon && (it.Toppings == null || it.Toppings.Count == 0) &&
                    string.Equals(it.GhiChu ?? "", ghiChu, StringComparison.OrdinalIgnoreCase))
                {
                    it.SoLuong = Math.Min(99, it.SoLuong + soLuong);
                    return it;
                }
            }
            var dong = new CartItem
            {
                MaMon = mon.MaMon,
                TenMon = mon.TenMon,
                DonGia = mon.Gia,
                SoLuong = soLuong,
                GhiChu = ghiChu,
                HinhAnh = mon.HinhAnh,
                TenDanhMuc = mon.TenDanhMuc,
                LaTopping = mon.LaTopping
            };
            Gio.Add(dong);
            return dong;
        }

        public static void DoiSoLuong(int index, int delta)
        {
            var g = Gio;
            if (index < 0 || index >= g.Count) return;
            g[index].SoLuong = Math.Max(1, Math.Min(99, g[index].SoLuong + delta));
        }

        public static void CapNhatGhiChu(int index, string ghiChu)
        {
            var g = Gio;
            if (index < 0 || index >= g.Count) return;
            ghiChu = (ghiChu ?? "").Trim();
            if (ghiChu.Length > 150) ghiChu = ghiChu.Substring(0, 150);
            g[index].GhiChu = ghiChu;
        }

        public static void XoaMon(int index)
        {
            var g = Gio;
            if (index >= 0 && index < g.Count) g.RemoveAt(index);
        }

        /// <summary>Lời nhắn chung cho bếp (lưu trong Session).</summary>
        public static string LoiNhan
        {
            get { return (HttpContext.Current.Session["LoiNhan"] as string) ?? ""; }
            set
            {
                string v = (value ?? "").Trim();
                if (v.Length > 200) v = v.Substring(0, 200);
                HttpContext.Current.Session["LoiNhan"] = v;
            }
        }

        public static int TongSoPhan(List<CartItem> gio) { return gio.Sum(x => x.SoLuong); }
        public static decimal TamTinh(List<CartItem> gio) { return gio.Sum(x => x.LineTotal); }
        public static decimal TinhVat(decimal tamTinh) { return Math.Round(tamTinh * VatPercent / 100m, 0, MidpointRounding.AwayFromZero); }

        /// <summary>Lấy đơn hàng thuộc bàn hiện tại (để hiện màn hình "đã gửi bếp").</summary>
        public static List<ChiTietMonDon> LayChiTietDon(long maDon, int maBan)
        {
            var dt = Query(@"SELECT c.MaChiTiet, c.MaDonHang, m.TenMon, c.SoLuong, c.DonGia, c.TrangThai, c.GhiChu
                             FROM dbo.ChiTietDonHang c
                             INNER JOIN dbo.MonAn m ON m.MaMon = c.MaMon
                             INNER JOIN dbo.DonHang d ON d.MaDonHang = c.MaDonHang
                             INNER JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
                             WHERE c.MaDonHang = @m AND p.MaBan = @b
                             ORDER BY c.MaChiTiet ASC",
                P("@m", maDon), P("@b", maBan));
            var list = new List<ChiTietMonDon>();
            foreach (DataRow r in dt.Rows)
            {
                list.Add(new ChiTietMonDon
                {
                    MaChiTiet = Convert.ToInt64(r["MaChiTiet"]),
                    MaDonHang = Convert.ToInt64(r["MaDonHang"]),
                    TenMon = Convert.ToString(r["TenMon"]),
                    SoLuong = Convert.ToInt32(r["SoLuong"]),
                    DonGia = Convert.ToDecimal(r["DonGia"]),
                    TrangThai = Convert.ToString(r["TrangThai"]),
                    GhiChu = r["GhiChu"] == DBNull.Value ? "" : Convert.ToString(r["GhiChu"])
                });
            }
            return list;
        }

        public static bool HuyMonKhachHang(long maChiTiet, int maBan, out string thongBao)
        {
            if (maChiTiet <= 0 || maBan <= 0)
            {
                thongBao = "Thông tin món cần hủy không hợp lệ.";
                return false;
            }

            using (var cn = MoKetNoi())
            using (var tx = cn.BeginTransaction())
            {
                try
                {
                    long maDon = 0;
                    string trangThaiMon = null, trangThaiDon = null, ghiChuCu = "", tenMon = "";

                    using (var cmd = Cmd(cn, tx, @"
                        SELECT c.MaDonHang, c.TrangThai, d.TrangThai, COALESCE(c.GhiChu, N''), m.TenMon
                        FROM dbo.ChiTietDonHang c WITH (UPDLOCK)
                        INNER JOIN dbo.DonHang d WITH (UPDLOCK) ON d.MaDonHang = c.MaDonHang
                        INNER JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien AND p.TrangThai = N'Mo'
                        INNER JOIN dbo.MonAn m ON m.MaMon = c.MaMon
                        WHERE c.MaChiTiet = @ct AND p.MaBan = @b",
                        P("@ct", maChiTiet), P("@b", maBan)))
                    using (var rd = cmd.ExecuteReader())
                    {
                        if (rd.Read())
                        {
                            maDon = rd.GetInt64(0);
                            trangThaiMon = rd.GetString(1);
                            trangThaiDon = rd.GetString(2);
                            ghiChuCu = rd.GetString(3);
                            tenMon = rd.GetString(4);
                        }
                    }

                    if (maDon == 0)
                    {
                        tx.Rollback();
                        thongBao = "Không tìm thấy món trong phiên bàn hiện tại.";
                        return false;
                    }

                    if (trangThaiMon != "ChoCheBien")
                    {
                        tx.Rollback();
                        thongBao = trangThaiMon == "DangCheBien"
                            ? "Món đang được bếp chế biến. Vui lòng gọi nhân viên để hỗ trợ đổi/hủy."
                            : "Món này không thể hủy ở trạng thái hiện tại.";
                        return false;
                    }

                    string gcMoi = string.IsNullOrWhiteSpace(ghiChuCu) ? "Khách hủy" : (ghiChuCu + " | Khách hủy");
                    if (gcMoi.Length > 200) gcMoi = gcMoi.Substring(0, 200);

                    Cmd(cn, tx, "UPDATE dbo.ChiTietDonHang SET TrangThai = N'DaHuy', GhiChu = @gc WHERE MaChiTiet = @ct",
                        P("@gc", gcMoi), P("@ct", maChiTiet)).ExecuteNonQuery();

                    TinhLaiTongTienDon(cn, tx, maDon, trangThaiDon);
                    tx.Commit();
                    thongBao = "Đã hủy món \"" + tenMon + "\".";
                    return true;
                }
                catch (SqlException ex)
                {
                    tx.Rollback();
                    System.Diagnostics.Trace.TraceError("HuyMonKhachHang: {0}", ex);
                    thongBao = "Không thể hủy món lúc này. Vui lòng thử lại.";
                    return false;
                }
            }
        }

        internal static void TinhLaiTongTienDon(SqlConnection cn, SqlTransaction tx, long maDon, string trangThaiDonHienTai)
        {
            Cmd(cn, tx, @"
                UPDATE dbo.DonHang
                SET TongTien = (
                    SELECT ROUND(COALESCE(SUM(c.SoLuong * (c.DonGia + COALESCE(t.TongGia, 0))), 0) * (1 + @vat / 100.0), 0)
                    FROM dbo.ChiTietDonHang c
                    OUTER APPLY (SELECT SUM(tp.Gia) AS TongGia FROM dbo.ChiTietDonHangTopping tp WHERE tp.MaChiTiet = c.MaChiTiet) t
                    WHERE c.MaDonHang = @dh AND c.TrangThai <> N'DaHuy'
                )
                WHERE MaDonHang = @dh",
                P("@dh", maDon), P("@vat", VatPercent)).ExecuteNonQuery();

            if (trangThaiDonHienTai != "DaThanhToan")
            {
                int conLai = Convert.ToInt32(Cmd(cn, tx,
                    "SELECT COUNT(1) FROM dbo.ChiTietDonHang WHERE MaDonHang = @dh AND TrangThai <> N'DaHuy'",
                    P("@dh", maDon)).ExecuteScalar());
                if (conLai == 0)
                    Cmd(cn, tx, "UPDATE dbo.DonHang SET TrangThai = N'DaHuy' WHERE MaDonHang = @dh", P("@dh", maDon)).ExecuteNonQuery();
            }
        }

        public static decimal NguongCanhBaoTon(string donViTinh)
        {
            string dvt = (donViTinh ?? "").Trim().ToLowerInvariant();
            if (dvt == "kg") return 5m;
            if (dvt == "lít" || dvt == "lit") return 3m;
            if (dvt == "miếng" || dvt == "lon" || dvt == "xấp" || dvt == "chục") return 20m;
            return 10m;
        }

        public static List<NguyenLieuSapHetInfo> LayNguyenLieuSapHet()
        {
            var list = new List<NguyenLieuSapHetInfo>();
            try
            {
                var dt = Query(@"
                    SELECT nl.MaNguyenLieu, nl.TenNguyenLieu, nl.DonViTinh, nl.SoLuongTon
                    FROM dbo.NguyenLieu nl
                    ORDER BY nl.SoLuongTon ASC, nl.TenNguyenLieu ASC");

                var dtMon = Query(@"
                    SELECT dk.MaNguyenLieu, m.TenMon
                    FROM dbo.DinhMucKho dk
                    INNER JOIN dbo.MonAn m ON m.MaMon = dk.MaMon AND ISNULL(m.DaXoa, 0) = 0
                    ORDER BY m.MaDanhMuc ASC, m.MaMon ASC");

                var monTheoNL = new Dictionary<int, List<string>>();
                foreach (DataRow rm in dtMon.Rows)
                {
                    int id = Convert.ToInt32(rm["MaNguyenLieu"]);
                    List<string> ds;
                    if (!monTheoNL.TryGetValue(id, out ds)) monTheoNL[id] = ds = new List<string>();
                    ds.Add(Convert.ToString(rm["TenMon"]));
                }

                foreach (DataRow r in dt.Rows)
                {
                    string dvt = Convert.ToString(r["DonViTinh"] ?? "");
                    decimal ton = Convert.ToDecimal(r["SoLuongTon"]);
                    decimal nguong = NguongCanhBaoTon(dvt);
                    if (ton <= nguong)
                    {
                        int maNL = Convert.ToInt32(r["MaNguyenLieu"]);
                        List<string> dsMon;
                        monTheoNL.TryGetValue(maNL, out dsMon);
                        int soMon = dsMon == null ? 0 : dsMon.Count;
                        string tenMon = dsMon == null || dsMon.Count == 0
                            ? ""
                            : string.Join(", ", dsMon.Take(4)) + (dsMon.Count > 4 ? (" +" + (dsMon.Count - 4) + " món") : "");

                        list.Add(new NguyenLieuSapHetInfo
                        {
                            MaNguyenLieu = maNL,
                            TenNguyenLieu = Convert.ToString(r["TenNguyenLieu"]),
                            DonViTinh = Convert.ToString(r["DonViTinh"]),
                            SoLuongTon = ton,
                            NguongCanhBao = nguong,
                            SoMonAnhHuong = soMon,
                            TenCacMonAnhHuong = tenMon
                        });
                    }
                }
            }
            catch { }
            return list;
        }

        public static DonInfo LayDon(long maDon, int maBan, string maYeuCauOnline = null)
        {
            var dt = Query(@"SELECT d.MaDonHang, d.PhuongThuc, d.TrangThai, d.TongTien,
                               COALESCE((SELECT SUM(g.SoTien) FROM dbo.GiaoDichThanhToan g
                                         WHERE g.MaDonHang=d.MaDonHang AND g.TrangThai=N'ThanhCong'), 0) AS DaDoiSoat,
                               CAST(CASE WHEN EXISTS (
                                   SELECT 1 FROM dbo.GiaoDichThanhToan g
                                   WHERE g.MaDonHang=d.MaDonHang AND g.MaGiaoDich=@gd
                                     AND (g.TrangThai=N'HetHan' OR (g.TrangThai=N'ChoThanhToan' AND g.HetHanLuc<=CURRENT_TIMESTAMP))
                               ) THEN 1 ELSE 0 END AS bit) AS YeuCauOnlineHetHan
                             FROM DonHang d JOIN PhienBan p ON p.MaPhien = d.MaPhien
                             WHERE d.MaDonHang = @m AND p.MaBan = @b",
                P("@m", maDon), P("@b", maBan), P("@gd", maYeuCauOnline));
            if (dt.Rows.Count == 0) return null;
            var r = dt.Rows[0];
            return new DonInfo
            {
                MaDonHang = (long)r["MaDonHang"],
                PhuongThuc = r["PhuongThuc"] == DBNull.Value ? "" : (string)r["PhuongThuc"],
                TrangThai = (string)r["TrangThai"],
                TongTien = (decimal)r["TongTien"],
                DaDoiSoat = Convert.ToDecimal(r["DaDoiSoat"]),
                YeuCauOnlineHetHan = (bool)r["YeuCauOnlineHetHan"]
            };
        }

        static readonly object KhoaCauTrucDanhGia = new object();
        static volatile bool DaKiemTraCauTrucDanhGia;

        public static void DamBaoCauTrucDanhGia()
        {
            if (DaKiemTraCauTrucDanhGia) return;

            lock (KhoaCauTrucDanhGia)
            {
                if (DaKiemTraCauTrucDanhGia) return;

                using (var cn = MoKetNoi())
                using (var cmd = new SqlCommand(@"SELECT CASE WHEN
                    EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.DanhGia') AND name = N'SoSao' AND is_nullable = 1)
                    AND COL_LENGTH(N'dbo.DanhGia', N'TenKhachHang') IS NOT NULL
                    AND OBJECT_ID(N'dbo.CK_DanhGia_CoSaoHoacNoiDung', N'C') IS NOT NULL
                    AND EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.DanhGia') AND name = N'IX_DanhGia_TrangThai_ThoiGian')
                    THEN 1 ELSE 0 END", cn))
                {
                    if ((int)cmd.ExecuteScalar() == 0)
                    {
                        if (ChanThayDoiCauTruc)
                            throw new InvalidOperationException("Cơ sở dữ liệu thiếu cấu trúc đánh giá của BunDauQR.");

                        using (var script = typeof(XuLy).Assembly.GetManifestResourceStream("BunDauQR.SQLQuery1.sql"))
                        using (var reader = new StreamReader(script))
                        {
                            string batch = Regex.Match(reader.ReadToEnd(),
                                @"(?m)^IF OBJECT_ID\(N'dbo\.DonHang', N'U'\) IS NULL\r?\n[\s\S]*?(?=^GO[ \t]*\r?$)").Value;
                            if (!batch.Contains("CREATE TABLE dbo.DanhGia (") || !batch.TrimEnd().EndsWith("COMMIT TRANSACTION;", StringComparison.Ordinal))
                                throw new InvalidOperationException("Không tìm thấy khối cập nhật bảng DanhGia trong SQLQuery1.sql.");

                            cmd.CommandText = batch;
                            cmd.ExecuteNonQuery();
                        }
                    }
                }

                DaKiemTraCauTrucDanhGia = true;
            }
        }

        public static DataRow LayTongHopDanhGia()
        {
            return Query(@"SELECT COUNT(*) AS TongLuot, AVG(CAST(SoSao AS DECIMAL(5,2))) AS DiemTrungBinh
                           FROM dbo.DanhGia WHERE TrangThai = N'HienThi'").Rows[0];
        }

        public static DataTable LayDanhGia(byte? soSao)
        {
            return Query(@"SELECT g.TenKhachHang, g.SoSao, g.NoiDung, g.ThoiGian, g.PhanHoi, b.TenBan
                           FROM dbo.DanhGia g
                           JOIN dbo.DonHang d ON d.MaDonHang = g.MaDonHang
                           JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
                           JOIN dbo.Ban b ON b.MaBan = p.MaBan
                           WHERE g.TrangThai = N'HienThi' AND (@sao IS NULL OR g.SoSao = @sao)
                           ORDER BY g.ThoiGian DESC, g.MaDanhGia DESC",
                new SqlParameter("@sao", SqlDbType.TinyInt) { Value = (object)soSao ?? DBNull.Value });
        }

        static bool DaGuiDonTrenThietBi(BanInfo ban, long maDon)
        {
            return ban?.DaQuetQR == true && LuotDaGui.Any(x => x.MaBan == ban.MaBan && x.MaDon == maDon);
        }

        public static DataRow LayDonDanhGia(BanInfo ban, long? maDon)
        {
            if (!maDon.HasValue || !DaGuiDonTrenThietBi(ban, maDon.Value)) return null;

            var dt = Query(@"SELECT TOP (1) d.MaDonHang, g.MaDanhGia
                             FROM dbo.DonHang d JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
                             JOIN dbo.Ban b ON b.MaBan = p.MaBan
                             LEFT JOIN dbo.DanhGia g ON g.MaDonHang = d.MaDonHang
                             WHERE p.MaBan = @ban AND b.DaXoa = 0 AND d.TrangThai = N'DaThanhToan'
                               AND d.MaDonHang = @donDaGui
                             ORDER BY d.MaDonHang DESC",
                P("@ban", ban.MaBan), P("@donDaGui", maDon.Value));
            return dt.Rows.Count == 0 ? null : dt.Rows[0];
        }

        public static bool GuiDanhGia(BanInfo ban, long maDon, byte? soSao, string noiDung, string tenKhachHang = null)
        {
            if (!DaGuiDonTrenThietBi(ban, maDon)) return false;

            using (var cn = MoKetNoi())
            using (var cmd = Cmd(cn, null, @"INSERT INTO dbo.DanhGia (MaDonHang, TenKhachHang, SoSao, NoiDung)
                SELECT d.MaDonHang, @tenKH, @sao, @noiDung
                FROM dbo.DonHang d WITH (HOLDLOCK)
                JOIN dbo.PhienBan p WITH (HOLDLOCK) ON p.MaPhien = d.MaPhien
                JOIN dbo.Ban b ON b.MaBan = p.MaBan
                WHERE d.MaDonHang = @don AND p.MaBan = @ban AND b.DaXoa = 0
                  AND d.TrangThai = N'DaThanhToan'
                  AND NOT EXISTS (SELECT 1 FROM dbo.DanhGia WITH (UPDLOCK, HOLDLOCK) WHERE MaDonHang = d.MaDonHang)",
                P("@don", maDon), P("@ban", ban.MaBan),
                new SqlParameter("@tenKH", SqlDbType.NVarChar, 100) { Value = string.IsNullOrWhiteSpace(tenKhachHang) ? (object)DBNull.Value : tenKhachHang.Trim() },
                new SqlParameter("@sao", SqlDbType.TinyInt) { Value = (object)soSao ?? DBNull.Value },
                new SqlParameter("@noiDung", SqlDbType.NVarChar, 500) { Value = (object)noiDung ?? DBNull.Value }))
            {
                return cmd.ExecuteNonQuery() == 1;
            }
        }

        // ---------- Gửi đơn cho bếp ----------
        /// <summary>
        /// Lấy (hoặc mở) phiên bàn, lấy (hoặc tạo) đơn hàng đang mở, thêm chi tiết món (ChoCheBien)
        /// và cập nhật TongTien (đã gồm VAT). Thành công thì xóa giỏ hàng. Trả về MaDonHang.
        /// </summary>
        internal static LuotGoiMon GuiDonChoBep(BanInfo ban, List<CartItem> gio, string loiNhan, string phuongThuc, string maChuyenKhoan, bool daThanhToanOnline = false)
        {
            if (ban == null || !ban.DaQuetQR)
                throw new InvalidOperationException("Vui lòng quét mã QR tại bàn trước khi gửi món.");
            int maBan = ban.MaBan;
            using (var cn = new SqlConnection(ConnStr))
            {
                cn.Open();
                using (var tx = cn.BeginTransaction())
                {
                    try
                    {
                        KhoaCapNhatKho(cn, tx);
                        decimal tamTinh = TamTinh(gio);
                        decimal soTienLuot = tamTinh + TinhVat(tamTinh);

                        // Các lượt gửi cùng bàn dùng chung phiên; mỗi hóa đơn giữ phương thức đã chọn.
                        using (var khoaBan = Cmd(cn, tx,
                            "SELECT MaBan FROM Ban WITH (UPDLOCK, HOLDLOCK) WHERE MaBan=@b AND MaQR=@qr AND DaXoa=0",
                            P("@b", maBan), P("@qr", ban.MaQR)))
                        {
                            if (khoaBan.ExecuteScalar() == null)
                                throw new InvalidOperationException("Bàn không còn hoạt động. Vui lòng quét lại mã QR.");
                        }

                        // 1. Phiên bàn
                        Guid maPhien;
                        object o = Cmd(cn, tx, "SELECT TOP 1 MaPhien FROM PhienBan WHERE MaBan=@b AND TrangThai=N'Mo'", P("@b", maBan)).ExecuteScalar();
                        if (ban.MaPhien.HasValue && !Equals(o, ban.MaPhien.Value))
                            throw new InvalidOperationException("Phiên bàn đã kết thúc. Vui lòng quét lại mã QR ở bàn.");
                        if (YeuCauMaPhienBan && (!ban.PhienDaXacNhan.HasValue || !Equals(o, ban.PhienDaXacNhan.Value)))
                            throw new InvalidOperationException("Vui lòng xác nhận mã phiên do nhân viên cung cấp trước khi gửi món.");
                        if (o == null)
                        {
                            maPhien = Guid.NewGuid();
                            Cmd(cn, tx, "INSERT INTO PhienBan(MaPhien, MaBan) VALUES(@p, @b)", P("@p", maPhien), P("@b", maBan)).ExecuteNonQuery();
                        }
                        else maPhien = (Guid)o;

                        Cmd(cn, tx, "UPDATE Ban SET TrangThai=N'DangDung' WHERE MaBan=@b", P("@b", maBan)).ExecuteNonQuery();

                        // 2. Đơn hàng đang mở của phiên
                        // - Nếu khách đã xác nhận thanh toán online (VietQR), tạo hóa đơn riêng đã thanh toán cho đúng lượt này.
                        // - Chống gộp nhầm hóa đơn giữa 2 nhóm khách khác nhau khi nhân viên quên thu tiền & dọn bàn:
                        //   chỉ gộp vào đơn ChoThanhToan/Nhap đang mở nếu đơn đó thuộc chính thiết bị này (có trong LuotDaGui).
                        long maDon;
                        o = daThanhToanOnline ? null : Cmd(cn, tx, @"SELECT TOP 1 MaDonHang FROM DonHang WITH (UPDLOCK)
                                          WHERE MaPhien=@p AND TrangThai IN (N'Nhap', N'ChoThanhToan')
                                            AND (@pt IS NULL OR PhuongThuc IS NULL OR PhuongThuc=@pt)
                                          ORDER BY MaDonHang DESC",
                            P("@p", maPhien), new SqlParameter("@pt", SqlDbType.NVarChar, 20) { Value = (object)phuongThuc ?? DBNull.Value }).ExecuteScalar();
                        if (o != null && o != DBNull.Value)
                        {
                            long maDonCu = Convert.ToInt64(o);
                            if (!LuotDaGui.Any(x => x.MaDon == maDonCu))
                                o = null;
                        }
                        if (o == null || o == DBNull.Value)
                            maDon = Convert.ToInt64(Cmd(cn, tx,
                                "INSERT INTO DonHang(MaPhien, TrangThai) VALUES(@p, N'Nhap'); SELECT CAST(SCOPE_IDENTITY() AS bigint);",
                                P("@p", maPhien)).ExecuteScalar());
                        else maDon = Convert.ToInt64(o);

                        // 3. Chi tiết món
                        bool monDau = true;
                        foreach (var it in gio)
                        {
                            int ok = Convert.ToInt32(Cmd(cn, tx, @"SELECT COUNT(1) FROM dbo.MonAn m
                                WHERE m.MaMon=@m AND m.HetMon=0 AND m.DaXoa=0",
                                P("@m", it.MaMon)).ExecuteScalar());
                            if (ok == 0)
                                throw new InvalidOperationException("Món \"" + it.TenMon + "\" đã hết hoặc không đủ số lượng. Vui lòng cập nhật giỏ.");

                            // Lời nhắn chung cho bếp được gắn vào ghi chú của món đầu tiên
                            string gc = it.GhiChu ?? "";
                            if (monDau && !string.IsNullOrWhiteSpace(loiNhan))
                                gc = (gc.Length > 0 ? gc + " | " : "") + "Lời nhắn: " + loiNhan.Trim();
                            if (gc.Length > 200) gc = gc.Substring(0, 200);
                            monDau = false;

                            long maCt = Convert.ToInt64(Cmd(cn, tx,
                                @"INSERT INTO ChiTietDonHang(MaDonHang, MaMon, SoLuong, DonGia, GhiChu, TrangThai)
                                  VALUES(@dh, @m, @sl, @gia, @gc, N'ChoCheBien');
                                  SELECT CAST(SCOPE_IDENTITY() AS bigint);",
                                P("@dh", maDon), P("@m", it.MaMon), P("@sl", it.SoLuong),
                                P("@gia", it.DonGia), P("@gc", string.IsNullOrEmpty(gc) ? null : gc)).ExecuteScalar());

                            if (it.Toppings != null)
                            {
                                foreach (var t in it.Toppings)
                                    Cmd(cn, tx, "INSERT INTO ChiTietDonHangTopping(MaChiTiet, MaTopping, Gia) VALUES(@ct, @t, @g)",
                                        P("@ct", maCt), P("@t", t.MaTopping), P("@g", t.Gia)).ExecuteNonQuery();
                            }
                        }

                        using (var cmd = Cmd(cn, tx, NhuCauKhoSql + @"
                            SELECT TOP (1) nl.TenNguyenLieu
                            FROM NhuCauTheoDon d
                            JOIN TonGiu g ON g.MaNguyenLieu=d.MaNguyenLieu
                            JOIN dbo.NguyenLieu nl ON nl.MaNguyenLieu=d.MaNguyenLieu
                            WHERE d.MaDonHang=@dh AND nl.SoLuongTon<g.SoLuong
                            ORDER BY nl.MaNguyenLieu", P("@dh", maDon)))
                        {
                            if (cmd.ExecuteScalar() != null)
                                throw new InvalidOperationException("Kho không đủ nguyên liệu cho số món đã chọn. Vui lòng giảm số lượng hoặc chọn món khác.");
                        }

                        // 4. Tính lại tổng tiền (gồm VAT)
                        Cmd(cn, tx, @"UPDATE DonHang SET TongTien = (
                                        SELECT ROUND(COALESCE(SUM(c.SoLuong * (c.DonGia + COALESCE(t.TongGia, 0))), 0) * (1 + @vat / 100.0), 0)
                                        FROM ChiTietDonHang c
                                        OUTER APPLY (
                                            SELECT SUM(tp.Gia) AS TongGia
                                            FROM ChiTietDonHangTopping tp
                                            WHERE tp.MaChiTiet = c.MaChiTiet
                                        ) t
                                        WHERE c.MaDonHang = @dh AND c.TrangThai <> N'DaHuy')
                                      WHERE MaDonHang = @dh",
                            P("@dh", maDon), P("@vat", VatPercent)).ExecuteNonQuery();

                        // 5. Ghi nhận phương thức thanh toán đã chọn
                        if (phuongThuc == "TienMat" || phuongThuc == "ChuyenKhoan")
                        {
                            if (phuongThuc == "ChuyenKhoan" && daThanhToanOnline)
                            {
                                Cmd(cn, tx, "UPDATE DonHang SET PhuongThuc=N'ChuyenKhoan', TrangThai=N'DaThanhToan', ThoiGianThanhToan=CURRENT_TIMESTAMP WHERE MaDonHang=@dh",
                                    P("@dh", maDon)).ExecuteNonQuery();

                                Cmd(cn, tx, @"INSERT INTO GiaoDichThanhToan(MaGiaoDich, MaDonHang, SoTien, TrangThai, HetHanLuc, ThoiGianThanhToan)
                                              VALUES(@gd, @dh, @st, N'ThanhCong', DATEADD(MINUTE, 5, CURRENT_TIMESTAMP), CURRENT_TIMESTAMP)",
                                    P("@gd", maChuyenKhoan),
                                    P("@dh", maDon), P("@st", soTienLuot)).ExecuteNonQuery();
                            }
                            else
                            {
                                Cmd(cn, tx, "UPDATE DonHang SET PhuongThuc=@pt, TrangThai=N'ChoThanhToan' WHERE MaDonHang=@dh",
                                    P("@pt", phuongThuc), P("@dh", maDon)).ExecuteNonQuery();

                                if (phuongThuc == "ChuyenKhoan")
                                    Cmd(cn, tx, @"INSERT INTO GiaoDichThanhToan(MaGiaoDich, MaDonHang, SoTien, TrangThai, HetHanLuc)
                                                  VALUES(@gd, @dh, @st, N'ChoThanhToan', DATEADD(MINUTE, 5, CURRENT_TIMESTAMP))",
                                        P("@gd", maChuyenKhoan),
                                        P("@dh", maDon), P("@st", soTienLuot)).ExecuteNonQuery();
                            }
                        }

                        tx.Commit();
                        ban.MaPhien = maPhien;
                        var luot = new LuotGoiMon
                        {
                            MaLuot = Guid.NewGuid(), MaDon = maDon, MaBan = maBan, TongLuot = soTienLuot, MaYeuCauOnline = maChuyenKhoan,
                            CacMon = gio.Select(x => x.TenMon + " ×" + x.SoLuong).ToArray()
                        };
                        LuotDaGui.Add(luot);
                        HttpContext.Current.Session.Remove("MenuUndo");
                        gio.Clear();
                        LoiNhan = "";
                        return luot;
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }
    }
}

using System;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

namespace BunDauQR.Admin
{
    public abstract class TrangBaoCaoAdmin : Page
    {
        protected static readonly CultureInfo Vi = CultureInfo.GetCultureInfo("vi-VN");
        protected static readonly CultureInfo BatBien = CultureInfo.InvariantCulture;

        protected override void OnPreInit(EventArgs e)
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            if (Session["TenDangNhap"] == null && Session["Admin"] == null)
                Response.Redirect(ResolveUrl("~/KH/Menu.aspx"));
            if (!CoQuyen(Convert.ToString(Session["VaiTro"]).Trim()))
            {
                Response.StatusCode = 403;
                Response.TrySkipIisCustomErrors = true;
                Response.ContentType = "text/plain";
                Response.Write("Bạn không có quyền truy cập trang này.");
                Response.End();
            }
            base.OnPreInit(e);
        }

        protected virtual bool CoQuyen(string vaiTro)
        {
            return string.Equals(vaiTro, "Admin", StringComparison.OrdinalIgnoreCase);
        }

        protected static string Tien(decimal soTien) { return soTien.ToString("N0", Vi) + " đ"; }
        protected static string So(long giaTri) { return giaTri.ToString("N0", Vi); }
        protected static string NgayGio(DateTime luc) { return luc.ToString("dd/MM/yyyy HH:mm", Vi); }

        protected static string TenPhuongThuc(string ma)
        {
            switch (ma)
            {
                case "TienMat": return "Tiền mặt";
                case "ChuyenKhoan": return "Chuyển khoản";
                default: return "Chưa ghi nhận phương thức";
            }
        }

        protected void GhiLoi(Exception ex)
        {
            System.Diagnostics.Trace.TraceError("Báo cáo thống kê: {0}", ex);
            Response.StatusCode = 503;
            Response.TrySkipIisCustomErrors = true;
        }
    }

    public partial class BaoCaoThongKe : TrangBaoCaoAdmin
    {
        protected string Ky, Tu, Den, Loai, Loi;
        protected int Trang;
        protected bool ChoPhepThu, ThuTrong;
        protected KhoangBaoCao Khoang;
        protected BaoCaoKetQua KetQua;

        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);
            Ky = Request.QueryString["period"] ?? "7days";
            Tu = Request.QueryString["from"] ?? "";
            Den = Request.QueryString["to"] ?? "";
            Loai = ChuanHoaLoai(Request.QueryString["activity"]);
            int trang;
            Trang = int.TryParse(Request.QueryString["page"], NumberStyles.None, BatBien, out trang) && trang > 0 ? trang : 1;
            ChoPhepThu = Request.IsLocal && Environment.GetEnvironmentVariable("BUNDAUQR_REPORT_TEST_MODE") == "1";
            ThuTrong = ChoPhepThu && Request.QueryString["empty"] == "1";

            if (Request.HttpMethod == "POST" && Request.Form["reportApply"] != null)
            {
                Ky = Request.Form["reportPeriod"] ?? "";
                Tu = Request.Form["reportFrom"] ?? "";
                Den = Request.Form["reportTo"] ?? "";
                Response.Redirect(LienKet(Loai, 1, false));
            }

            // Kiểm tra định dạng và thứ tự ngày trước khi mở kết nối.
            KhoangBaoCao khoangHopLe;
            if (!KhoangBaoCao.ThuTao(Ky, Tu, Den, DateTime.Today, out khoangHopLe))
            {
                Loi = "Hãy chọn kỳ báo cáo hợp lệ. Với khoảng tùy chỉnh, nhập đủ hai ngày, ngày bắt đầu không sau ngày kết thúc và kỳ trước phải nằm trong phạm vi ngày được hỗ trợ.";
                return;
            }

            try
            {
                if (ThuTrong)
                {
                    Khoang = khoangHopLe;
                    KetQua = new BaoCaoKetQua { BieuDo = new decimal[3, Khoang.SoNhom] };
                    return;
                }
                using (var cn = XuLy.MoKetNoi())
                {
                    DateTime homNay = BaoCaoDuLieu.LayHomNay(cn);
                    KhoangBaoCao.ThuTao(Ky, Tu, Den, homNay, out Khoang);
                    KetQua = BaoCaoDuLieu.DocBaoCao(cn, Khoang, homNay, Loai, Trang);
                }
            }
            catch (Exception ex) when (ex is SqlException || ex is InvalidOperationException)
            {
                GhiLoi(ex);
                Loi = "Không thể tải dữ liệu báo cáo. Vui lòng thử lại sau.";
            }
        }

        protected string LuaChon(string ky) { return Ky == ky ? "selected" : ""; }

        protected string LienKet(string loai, int trang, bool cuonDenHoatDong = true, bool? thuTrong = null)
        {
            var query = HttpUtility.ParseQueryString("");
            query["period"] = Ky;
            if (Ky == "custom")
            {
                query["from"] = Tu;
                query["to"] = Den;
            }
            if (loai != "all") query["activity"] = loai;
            if (trang > 1) query["page"] = trang.ToString(BatBien);
            if (thuTrong ?? ThuTrong) query["empty"] = "1";
            return ResolveUrl("~/Admin/BaoCaoThongKe.aspx") + "?" + query + (cuonDenHoatDong ? "#bao-cao-hoat-dong" : "");
        }

        protected string LienKetHoaDon(long ma)
        {
            return ResolveUrl("~/Admin/ChiTietHoaDonBaoCao.aspx") + "?id=" + ma.ToString(BatBien);
        }

        protected string PhanTramPhuBan()
        {
            return KetQua.TongBan == 0 ? "0" : (100m * KetQua.BanDangDung / KetQua.TongBan).ToString("0.#", Vi);
        }

        protected string SoSanhDoanhThu()
        {
            decimal truoc = KetQua.DoanhThuKyTruoc;
            if (truoc == 0)
                return KetQua.DoanhThu == 0 ? "Cả hai kỳ có doanh thu 0 đ" : "Kỳ trước có doanh thu 0 đ";
            decimal thayDoi = 100m * (KetQua.DoanhThu - truoc) / truoc;
            return thayDoi.ToString("+0.#;-0.#;0", Vi) + "% so với kỳ trước";
        }

        protected string DuLieuBieuDo()
        {
            var nhom = Enumerable.Range(0, Khoang.SoNhom).ToArray();
            return new JavaScriptSerializer().Serialize(new
            {
                labels = nhom.Select(Khoang.NhanNhom),
                totals = nhom.Select(i => Tien(KetQua.BieuDo[0, i] + KetQua.BieuDo[1, i] + KetQua.BieuDo[2, i])),
                series = Enumerable.Range(0, 3).Where(pt => pt < 2 || nhom.Any(i => KetQua.BieuDo[pt, i] != 0))
                    .Select(pt => new
                    {
                        name = TenPhuongThuc(pt == 0 ? "TienMat" : pt == 1 ? "ChuyenKhoan" : null),
                        values = nhom.Select(i => KetQua.BieuDo[pt, i]),
                        amounts = nhom.Select(i => Tien(KetQua.BieuDo[pt, i]))
                    })
            });
        }

        protected string DuongDanAnh(string anh)
        {
            if (string.IsNullOrWhiteSpace(anh)) return null;
            anh = anh.Trim().Replace('\\', '/');
            Uri url;
            if (Uri.TryCreate(anh, UriKind.Absolute, out url) && (url.Scheme == Uri.UriSchemeHttp || url.Scheme == Uri.UriSchemeHttps))
                return url.AbsoluteUri;

            try
            {
                string ten = Path.GetFileName(anh);
                if (string.IsNullOrWhiteSpace(ten) || ten.IndexOfAny(Path.GetInvalidFileNameChars()) >= 0)
                    return null;
                string[] thuMuc = anh.StartsWith("~/img/", StringComparison.OrdinalIgnoreCase)
                    ? new[] { "~/img/", "~/Images/MonAn/" }
                    : new[] { "~/Images/MonAn/", "~/img/" };
                foreach (string thu in thuMuc)
                {
                    string duongDan = thu + ten;
                    if (File.Exists(Server.MapPath(duongDan))) return ResolveUrl(duongDan);
                }
            }
            catch (ArgumentException) { return null; }
            return null;
        }

        private static string ChuanHoaLoai(string loai)
        {
            return loai == "payment" || loai == "stock" ? loai : "all";
        }
    }
}

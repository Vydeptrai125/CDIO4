using System;
using System.Data.SqlClient;
using System.Globalization;
using System.Web;

namespace BunDauQR.Admin
{
    public partial class QuanLyThanhToan : TrangBaoCaoAdmin
    {
        private const string KhoaXacNhan = "QuanLyThanhToan.Token";
        private const string KhoaThongBao = "QuanLyThanhToan.ThongBao";
        private const decimal SoTienToiDa = 999999999999999999m;

        protected TrangThaiThanhToan DuLieu;
        protected string Tim, Loc, Loi, ThongBao, Token;
        protected int Trang;
        protected long Ma;
        protected bool GiaoDienPhucVu =>
            string.Equals(PhanQuyen.VaiTro(Session), PhanQuyen.NhanVien, StringComparison.OrdinalIgnoreCase)
            || Request.QueryString["khu"] == "phuc-vu";

        protected override void OnPreInit(EventArgs e)
        {
            if (GiaoDienPhucVu)
                MasterPageFile = "~/nhanVienPhucVu/DashboardNhanVien.Master";
            base.OnPreInit(e);
        }

        internal static bool CoQuyenThuNgan(string vaiTro)
        {
            return string.Equals(vaiTro, "Admin", StringComparison.OrdinalIgnoreCase)
                || string.Equals(vaiTro, "NhanVien", StringComparison.OrdinalIgnoreCase);
        }

        protected override bool CoQuyen(string vaiTro) { return CoQuyenThuNgan(vaiTro); }

        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);
            var dashboard = Master as nhanVienPhucVu.DashboardNhanVien;
            if (dashboard != null)
            {
                dashboard.PageTitle = "Quản lý hóa đơn";
                dashboard.PageSubTitle = "Tra cứu, xem và in hóa đơn. Xác nhận thanh toán trong chi tiết hóa đơn.";
            }
            Loc = ChuanHoaLoc(Request.QueryString["status"]);
            Tim = ChuanHoaTim(Request.QueryString["q"]);
            Ma = DocMa(Request.QueryString["id"]);
            int trang;
            Trang = int.TryParse(Request.QueryString["page"], NumberStyles.None, BatBien, out trang) && trang > 0 ? trang : 1;
            Token = Session[KhoaXacNhan] as string;
            if (Token == null)
                Session[KhoaXacNhan] = Token = Guid.NewGuid().ToString("N");
            ThongBao = Session[KhoaThongBao] as string;
            Session.Remove(KhoaThongBao);

            try
            {
                if (Request.HttpMethod == "POST")
                {
                    if (Request.Form["paymentSearch"] != null)
                    {
                        Tim = ChuanHoaTim(Request.Form["searchText"]);
                        Loc = ChuanHoaLoc(Request.Form["searchStatus"]);
                        Response.Redirect(LienKet(0, 1));
                    }
                    string yeuCau = Request.Form["paymentAction"];
                    if (!string.IsNullOrEmpty(yeuCau))
                        ThucHien(yeuCau);
                }

                DuLieu = QuanLyThanhToanDuLieu.Doc(Loc, Tim, DocMa(Tim), Trang, Ma);
                if (Ma > 0 && DuLieu.HoaDon == null && Loi == null)
                    Loi = "Không tìm thấy hóa đơn.";
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Trace.TraceError("Quản lý thanh toán: {0}", ex);
                Response.StatusCode = 503;
                Response.TrySkipIisCustomErrors = true;
                Loi = "Không thể truy xuất dữ liệu thanh toán. Vui lòng thử lại.";
            }
        }

        private void ThucHien(string yeuCau)
        {
            int nhanVien;
            if (!string.Equals(Request.Form["paymentToken"], Token, StringComparison.Ordinal)
                || !int.TryParse(Convert.ToString(Session["MaTaiKhoan"], BatBien), out nhanVien) || nhanVien <= 0)
            {
                Response.StatusCode = 403;
                Response.TrySkipIisCustomErrors = true;
                Loi = "Không thể xác thực thao tác. Vui lòng tải lại trang.";
                return;
            }

            bool nhapSoTien = yeuCau.StartsWith("transfer:", StringComparison.Ordinal);
            bool xacNhanDu = yeuCau.StartsWith("full:", StringComparison.Ordinal);
            bool laChuyenKhoan = nhapSoTien || xacNhanDu;
            string maGiaoDich = laChuyenKhoan ? yeuCau.Substring(yeuCau.IndexOf(':') + 1) : null;
            string thaoTac = nhapSoTien ? "transfer" : xacNhanDu ? "full" : yeuCau;
            decimal tong = 0, tienNhan = 0;
            if (Ma == 0 || (!laChuyenKhoan && thaoTac != "close" && thaoTac != "cash" && thaoTac != "cash_close" && thaoTac != "retry" && thaoTac != "zero" && thaoTac != "refund")
                || (thaoTac != "close" && thaoTac != "refund" && !DocSoTien(Request.Form["paymentTotal"], out tong))
                || (laChuyenKhoan && (maGiaoDich.Length == 0 || maGiaoDich.Length > 50
                    || (nhapSoTien && (!DocSoTien(Request.Form["amount-" + maGiaoDich], out tienNhan) || tienNhan == 0)))))
            {
                Loi = "Hóa đơn hoặc số tiền không hợp lệ. Nhập số tiền nguyên theo đồng Việt Nam.";
                return;
            }

            try
            {
                Session[KhoaThongBao] = QuanLyThanhToanDuLieu.XuLyHoaDon(Ma, nhanVien, thaoTac, tong, maGiaoDich, tienNhan);
            }
            catch (SqlException ex) when (ex.Number >= 51001 && ex.Number <= 51011)
            {
                Loi = ex.Message;
                return;
            }
            Response.Redirect(LienKet(Ma, Trang));
        }

        protected string LienKet(long ma, int trang)
        {
            var query = HttpUtility.ParseQueryString("");
            if (GiaoDienPhucVu) query["khu"] = "phuc-vu";
            if (!string.IsNullOrEmpty(Tim)) query["q"] = Tim;
            if (Loc != "all") query["status"] = Loc;
            if (trang > 1) query["page"] = trang.ToString(BatBien);
            if (ma > 0) query["id"] = ma.ToString(BatBien);
            return ResolveUrl("~/Admin/QuanLyThanhToan.aspx") + (query.Count > 0 ? "?" + query : "") + (ma > 0 ? "#chi-tiet-hoa-don" : "");
        }

        protected string LienKetIn(long ma)
        {
            return ResolveUrl("~/Admin/ChiTietHoaDonBaoCao.aspx") + "?scope=payment&id=" + ma.ToString(BatBien);
        }

        protected static string TenTrangThai(string trangThai)
        {
            return trangThai == "DaThanhToan" ? "Đã thanh toán" : "Chờ thanh toán";
        }

        protected static string TenTrangThaiKhoan(KhoanChuyen khoan)
        {
            if (khoan.Ma != null && khoan.Ma.StartsWith("RF-", StringComparison.Ordinal))
                return "Đã hoàn tiền";
            switch (khoan.TrangThai)
            {
                case "ThanhCong": return "Đã đối soát";
                case "ThatBai": return "Thất bại";
                case "HetHan": return "Hết hạn";
                default: return khoan.QuaHan ? "Quá hạn đối soát" : "Chờ đối soát";
            }
        }

        private static string ChuanHoaLoc(string loc)
        {
            return loc == "ChoThanhToan" || loc == "DaThanhToan" || loc == "CanHoanTien" ? loc : "all";
        }

        private static string ChuanHoaTim(string tim)
        {
            tim = (tim ?? "").Trim();
            return tim.Length > 50 ? tim.Substring(0, 50) : tim;
        }

        private static long DocMa(string ma)
        {
            ma = ma ?? "";
            if (ma.StartsWith("HD-", StringComparison.OrdinalIgnoreCase))
                ma = ma.Substring(3).Trim();
            long giaTri;
            return long.TryParse(ma, NumberStyles.None, BatBien, out giaTri) && giaTri > 0 ? giaTri : 0;
        }

        private static bool DocSoTien(string soTien, out decimal giaTri)
        {
            return decimal.TryParse(soTien, NumberStyles.None, BatBien, out giaTri)
                && giaTri >= 0 && giaTri <= SoTienToiDa;
        }
    }
}

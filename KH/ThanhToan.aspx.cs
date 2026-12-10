using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI.WebControls;

namespace BunDauQR.KH
{
    public partial class ThanhToan : System.Web.UI.Page
    {
        const string MsgErr = "p-3 rounded-xl bg-error-container text-on-error-container font-label-md text-label-md";
        protected const string BankCode = "TCB";
        protected const string BankName = "Techcombank";
        protected const string BankAccountNo = "5712052005";
        protected const string BankAccountName = "Trần Văn Vỹ";
        const string BankAccountNameQr = "TRAN VAN VY";

        protected string AmountText = "0đ";
        protected string VietQrUrl = "";
        protected string NoiDungChuyenKhoan = "";
        protected bool DangChonTienMat = true;
        protected DonInfo HoaDonDaGui;
        protected LuotGoiMon LuotHienTai;
        protected LuotGoiMon[] LuotTrenThietBi = new LuotGoiMon[0];
        protected string TrangThaiThanhToan;
        protected Panel pnlXacNhanBan;
        protected TextBox txtMaXacNhanBan;
        protected Panel pnlTraCuuYeuCau;
        protected string MaTraCuu, TienTraCuu, TrangThaiTraCuu, HanTraCuu;
        protected bool DangTraCuu => Request.QueryString["yeuCau"] != null;
        protected string UrlTraCuu, UrlAnhQrThanhToan, UrlXuLyYeuCau;
        protected bool DaThanhToan => HoaDonDaGui?.TrangThai == "DaThanhToan";
        protected bool DonDaHuy => HoaDonDaGui?.TrangThai == "DaHuy";
        protected decimal ConPhaiThu => DaThanhToan || DonDaHuy ? 0 : Math.Max(0, HoaDonDaGui.TongTien - HoaDonDaGui.DaDoiSoat);
        protected decimal TienHoanLai => HoaDonDaGui == null ? 0 : Math.Max(0, HoaDonDaGui.DaDoiSoat - HoaDonDaGui.TongTien);

        protected string TenTrangThaiMon(object ttObj)
        {
            string tt = Convert.ToString(ttObj ?? "");
            switch (tt)
            {
                case "ChoCheBien": return NgonNguKH.T("Chờ chế biến", "Pending");
                case "DangCheBien": return NgonNguKH.T("Đang chế biến", "Cooking");
                case "SanSangPhucVu": return NgonNguKH.T("Sẵn sàng phục vụ", "Ready");
                case "DaPhucVu": return NgonNguKH.T("Đã phục vụ", "Served");
                case "DaHuy": return NgonNguKH.T("Đã hủy", "Cancelled");
                default: return tt;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetNoStore();
            if (DangTraCuu)
            {
                Response.Headers["Referrer-Policy"] = "no-referrer";
                Response.Headers["X-Robots-Tag"] = "noindex";
                return;
            }
            if (!IsPostBack)
            {
                string loiQr = XuLy.KhoiTaoBan(Request.QueryString["qr"]);
                if (!string.IsNullOrEmpty(loiQr)) Loi(NgonNguKH.DichLoiQR(loiQr));
            }
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            Title = NgonNguKH.T("Thanh Toán", "Checkout");
            var btnConfirm = pnlXacNhanBan.FindControl("btnXacNhanBan") as Button;
            if (btnConfirm != null) btnConfirm.Text = NgonNguKH.T("Xác nhận bàn", "Confirm table");

            pnlTraCuuYeuCau.Visible = DangTraCuu;
            if (DangTraCuu)
            {
                pnlDone.Visible = pnlPay.Visible = pnlEmpty.Visible = pnlXacNhanBan.Visible = false;
                TraCuuYeuCau();
                return;
            }

            BanInfo ban = XuLy.BanHienTai;
            string tenBan = ban == null ? "" : NgonNguKH.DichBan(ban.TenBan);
            var gio = XuLy.Gio;

            LuotTrenThietBi = XuLy.LuotDaGui.Where(x => ban != null && x.MaBan == ban.MaBan).Reverse().ToArray();
            // Chỉ hiển thị lượt gọi do chính phiên trình duyệt này đã gửi.
            long maDon;
            Guid maLuot;
            var coMaLuot = Guid.TryParse(Request.QueryString["luot"], out maLuot);
            if (long.TryParse(Request.QueryString["xong"], out maDon))
            {
                LuotHienTai = LuotTrenThietBi.FirstOrDefault(x => x.MaDon == maDon && (!coMaLuot || x.MaLuot == maLuot));
                if (LuotHienTai != null)
                    HoaDonDaGui = XuLy.LayDon(maDon, LuotHienTai.MaBan, LuotHienTai.MaYeuCauOnline);
                if (HoaDonDaGui == null)
                    Loi(NgonNguKH.T(
                        "Không tìm thấy lượt gọi trên thiết bị này. Hãy kiểm tra bàn hoặc liên hệ nhân viên.",
                        "Order not found on this device. Please check your table or ask staff."));
            }

            var don = HoaDonDaGui;
            bool canDatMon = don == null && gio.Count > 0 && ban?.DaQuetQR == true;
            bool canXacNhanBan = canDatMon && XuLy.YeuCauMaPhienBan
                && (!ban.MaPhien.HasValue || ban.MaPhien != ban.PhienDaXacNhan);
            pnlXacNhanBan.Visible = canXacNhanBan;
            pnlDone.Visible = don != null;
            pnlPay.Visible = canDatMon && !canXacNhanBan;
            pnlEmpty.Visible = don == null && gio.Count == 0;
            if (don == null && gio.Count > 0 && !canDatMon && !pnlMsg.Visible)
                Loi(NgonNguKH.T(
                    "Bạn có thể giữ giỏ hàng. Quét mã QR tại bàn để gửi món.",
                    "Your cart is saved. Scan the table QR code to send your order."));
            if (canDatMon) ViewState["BanLucMo"] = ban.MaQR;

            if (don != null)
            {
                bool ck = don.PhuongThuc == "ChuyenKhoan";
                litDoneMa.Text = don.MaDonHang.ToString();
                litDoneBan.Text = Server.HtmlEncode(tenBan);
                litDonePT.Text = ck
                    ? NgonNguKH.T("Thanh toán online", "Online payment")
                    : NgonNguKH.T("Tiền mặt tại bàn", "Cash at table");
                if (ck && !string.IsNullOrEmpty(LuotHienTai.MaYeuCauOnline))
                {
                    UrlTraCuu = DiaChiCongKhai.UrlTuyetDoi(Request, "~/KH/ThanhToan.aspx")
                        + "?yeuCau=" + Uri.EscapeDataString(LuotHienTai.MaYeuCauOnline);
                    UrlAnhQrThanhToan = "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data="
                        + Uri.EscapeDataString(UrlTraCuu);
                }
                litDoneTienLabel.Text = NgonNguKH.T("Tiền lượt này", "This round");
                litDoneTien.Text = XuLy.Vnd(LuotHienTai.TongLuot);
                TrangThaiThanhToan = DonDaHuy ? NgonNguKH.T("Đã hủy hóa đơn", "Bill cancelled")
                    : DaThanhToan ? NgonNguKH.T("Đã thanh toán", "Paid")
                    : ck ? (don.YeuCauOnlineHetHan
                        ? NgonNguKH.T("Yêu cầu của lượt này đã hết hạn", "Payment request expired")
                        : NgonNguKH.T("Chờ nhân viên xác nhận", "Waiting for staff confirmation"))
                    : NgonNguKH.T("Trả tiền mặt tại bàn", "Pay cash at table");
                litDoneNote.Text = DonDaHuy
                    ? NgonNguKH.T("Liên hệ nhân viên nếu bạn cần hỗ trợ về lượt gọi này.", "Please contact staff if you need help with this order.")
                    : ck && !DaThanhToan ? (don.YeuCauOnlineHetHan
                        ? NgonNguKH.T("Đơn món vẫn được giữ. Nhờ nhân viên tạo yêu cầu mới cho số tiền còn phải thu.", "Your order is still active. Please ask staff to create a new payment request for the remaining balance.")
                        : NgonNguKH.T("Vui lòng cung cấp mã yêu cầu cho nhân viên khi cần đối chiếu.", "Please show this request code to staff for verification.")) : "";

                if (rptDoneItems != null)
                {
                    rptDoneItems.DataSource = XuLy.LayChiTietDon(don.MaDonHang, LuotHienTai.MaBan);
                    rptDoneItems.DataBind();
                }
                return;
            }

            if (!pnlPay.Visible) return;

            ViewState["GioLucMo"] = DauVanTayGio();
            Session["LanMoThanhToan"] = ViewState["LanMoThanhToan"] = Guid.NewGuid();

            decimal tam = XuLy.TamTinh(gio);
            decimal vat = XuLy.TinhVat(tam);
            decimal tong = tam + vat;

            rptItems.DataSource = gio;
            rptItems.DataBind();

            litTenBan.Text = Server.HtmlEncode(tenBan);
            litBanCash.Text = Server.HtmlEncode(ban == null ? "" : tenBan + " • " + NgonNguKH.DichKhuVuc(ban.KhuVuc));
            litSoMon.Text = NgonNguKH.LaTiengAnh
                ? (gio.Count + (gio.Count == 1 ? " dish • " : " dishes • ") + NgonNguKH.SoPhan(XuLy.TongSoPhan(gio)))
                : (gio.Count + " món • " + XuLy.TongSoPhan(gio) + " phần");
            litSubtotal.Text = XuLy.Vnd(tam);
            litVatPct.Text = XuLy.VatPercent.ToString("0.##");
            litVat.Text = XuLy.Vnd(vat);
            litTotal.Text = XuLy.Vnd(tong);

            string loi = XuLy.LoiNhan;
            pnlLoiNhan.Visible = loi.Length > 0;
            litLoiNhan.Text = Server.HtmlEncode(loi);

            AmountText = XuLy.Vnd(tong);

            string noiDung = ViewState["NoiDungCK"] as string;
            if (string.IsNullOrEmpty(noiDung))
            {
                string maBanTag = ban == null ? "00" : ban.MaBan.ToString("D2");
                string randTag = Guid.NewGuid().ToString("N").Substring(0, 4).ToUpperInvariant();
                noiDung = "BUNDAU B" + maBanTag + " " + randTag;
                ViewState["NoiDungCK"] = noiDung;
            }
            NoiDungChuyenKhoan = noiDung;

            string amountNum = Math.Round(tong, 0).ToString("0", System.Globalization.CultureInfo.InvariantCulture);
            VietQrUrl = "https://img.vietqr.io/image/" + BankCode + "-" + BankAccountNo + "-compact2.png"
                + "?amount=" + amountNum
                + "&addInfo=" + Uri.EscapeDataString(NoiDungChuyenKhoan)
                + "&accountName=" + Uri.EscapeDataString(BankAccountNameQr);
        }

        void Loi(string text)
        {
            pnlMsg.Visible = true;
            pnlMsg.CssClass = MsgErr + " mb-space-md";
            litMsg.Text = Server.HtmlEncode(text);
        }

        private void TraCuuYeuCau()
        {
            string ma = Request.QueryString["yeuCau"];
            Guid token;
            if ((ma.Length == 35 || ma.Length == 39) && ma.StartsWith("ON-", StringComparison.OrdinalIgnoreCase)
                && Guid.TryParseExact(ma.Substring(3), ma.Length == 35 ? "N" : "D", out token))
            {
                using (var cn = XuLy.MoKetNoi())
                using (var cmd = new SqlCommand(@"
SELECT g.MaGiaoDich, g.SoTien, g.TrangThai,
       DATEDIFF(second, CURRENT_TIMESTAMP, g.HetHanLuc) AS SoGiay, d.MaDonHang
FROM dbo.GiaoDichThanhToan g
JOIN dbo.DonHang d ON d.MaDonHang=g.MaDonHang
WHERE g.MaGiaoDich=@ma AND d.PhuongThuc=N'ChuyenKhoan' AND d.TrangThai<>N'DaHuy';", cn))
                {
                    cmd.Parameters.Add("@ma", SqlDbType.NVarChar, 50).Value = ma;
                    using (var rd = cmd.ExecuteReader())
                    {
                        if (rd.Read())
                        {
                            int soGiay = rd.GetInt32(3);
                            string trangThai = rd.GetString(2);
                            MaTraCuu = rd.GetString(0);
                            TienTraCuu = XuLy.Vnd(rd.GetDecimal(1));
                            TrangThaiTraCuu = trangThai == "ThanhCong" ? NgonNguKH.T("Đã xác nhận yêu cầu", "Payment confirmed")
                                : trangThai == "ThatBai" ? NgonNguKH.T("Yêu cầu không thành công", "Payment failed")
                                : trangThai == "HetHan" || soGiay <= 0 ? NgonNguKH.T("Yêu cầu đã hết hạn", "Request expired")
                                : NgonNguKH.T("Chờ nhân viên xác nhận", "Waiting for staff confirmation");
                            if (trangThai == "ChoThanhToan" && soGiay > 0)
                                HanTraCuu = TimeSpan.FromSeconds(soGiay).ToString(@"mm\:ss");
                            if (PhanQuyen.ChoPhep(Session, PhanQuyen.NhanVien))
                            {
                                string khu = PhanQuyen.VaiTro(Session) == PhanQuyen.NhanVien ? "&khu=phuc-vu" : "";
                                UrlXuLyYeuCau = ResolveUrl("~/Admin/QuanLyThanhToan.aspx?id=" + rd.GetInt64(4) + khu)
                                    + "#chi-tiet-hoa-don";
                            }
                            return;
                        }
                    }
                }
            }
            Response.StatusCode = 404;
            Response.TrySkipIisCustomErrors = true;
            TrangThaiTraCuu = NgonNguKH.T("Không tìm thấy yêu cầu thanh toán.", "Payment request not found.");
        }

        protected void btnChuyenKhoan_Click(object sender, EventArgs e) { GuiBep("ChuyenKhoan", true); }
        protected void btnTienMat_Click(object sender, EventArgs e) { GuiBep("TienMat", false); }

        protected void rptDoneItems_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "huy") return;
            var ban = XuLy.BanHienTai;
            long maCt;
            if (ban == null || !long.TryParse(Convert.ToString(e.CommandArgument), out maCt)) return;

            string msg;
            bool ok = XuLy.HuyMonKhachHang(maCt, ban.MaBan, out msg);
            pnlMsg.Visible = true;
            pnlMsg.CssClass = (ok
                ? "p-3 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed font-label-md text-label-md"
                : MsgErr) + " mb-space-md";
            litMsg.Text = Server.HtmlEncode(ok
                ? (NgonNguKH.LaTiengAnh ? "Item cancelled and bill updated." : msg)
                : (NgonNguKH.LaTiengAnh ? "Cannot cancel this item (kitchen may have started cooking)." : msg));
        }

        protected void btnXacNhanBan_Click(object sender, EventArgs e)
        {
            if (DangTraCuu) return;
            var ban = XuLy.BanHienTai;
            if (!XuLy.YeuCauMaPhienBan || ban?.DaQuetQR != true || !Equals(ViewState["BanLucMo"], ban.MaQR)) return;

            string diaChi = Request.UserHostAddress;
            string khoaBan = ban.MaQR.ToString("N");
            if (!XacThucMatKhau.ChoThuDangNhap(diaChi, khoaBan, "TableVisit"))
            {
                Loi(NgonNguKH.T("Bạn đã thử quá nhiều lần. Vui lòng liên hệ nhân viên hoặc thử lại sau.", "Too many attempts. Please ask staff or try again later."));
                return;
            }

            if (XuLy.XacNhanMaPhienBan(ban, txtMaXacNhanBan.Text.Trim()))
                XacThucMatKhau.DangNhapThanhCong(diaChi, khoaBan, "TableVisit");
            else
                Loi(NgonNguKH.T("Mã không hợp lệ hoặc phiên bàn đã kết thúc. Hãy hỏi nhân viên và quét lại QR nếu cần.", "Invalid code or table session ended. Ask staff and rescan the QR code if needed."));
            txtMaXacNhanBan.Text = "";
        }

        // Đã chọn xong phương thức => ghi đơn vào database và gửi cho bếp
        void GuiBep(string phuongThuc, bool daThanhToanOnline)
        {
            if (DangTraCuu) return;
            DangChonTienMat = phuongThuc == "TienMat";
            var gio = XuLy.Gio;
            if (gio.Count == 0) { Loi(NgonNguKH.T("Giỏ hàng đang trống.", "Your cart is empty.")); return; }

            BanInfo ban = XuLy.BanHienTai;
            if (ban?.DaQuetQR != true) { Loi(NgonNguKH.T("Vui lòng quét mã QR tại bàn trước khi gửi món.", "Please scan the table QR code before sending your order.")); return; }
            if (!Equals(ViewState["BanLucMo"], ban.MaQR) || !Equals(ViewState["GioLucMo"], DauVanTayGio())
                || ViewState["LanMoThanhToan"] == null || !Equals(ViewState["LanMoThanhToan"], Session["LanMoThanhToan"]))
            {
                Loi(NgonNguKH.T("Bàn hoặc giỏ hàng đã thay đổi. Vui lòng kiểm tra lại trước khi gửi món.", "Your table or cart has changed. Please review before sending."));
                return;
            }

            try
            {
                string maChuyenKhoan = null;
                if (phuongThuc == "ChuyenKhoan")
                {
                    string noiDung = (ViewState["NoiDungCK"] as string ?? "").Trim();
                    maChuyenKhoan = string.IsNullOrEmpty(noiDung)
                        ? "CK-" + Guid.NewGuid().ToString("N").Substring(0, 12).ToUpperInvariant()
                        : ("CK-" + noiDung.Replace(" ", "-") + "-" + DateTime.Now.ToString("HHmmss"));
                    if (maChuyenKhoan.Length > 50) maChuyenKhoan = maChuyenKhoan.Substring(0, 50);
                }
                var luot = XuLy.GuiDonChoBep(ban, gio, XuLy.LoiNhan, phuongThuc, maChuyenKhoan, daThanhToanOnline);
                Session.Remove("LanMoThanhToan");
                ViewState.Remove("NoiDungCK");
                Response.Redirect(UrlLuotGoi(luot), false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (InvalidOperationException ex)
            {
                Loi(ex.Message);
            }
            catch (SqlException ex)
            {
                Trace.Warn("ThanhToan", "Gửi đơn tới bếp thất bại.", ex);
                Loi(NgonNguKH.T("Chưa gửi được đơn tới bếp. Giỏ hàng vẫn được giữ để quý khách thử lại.", "Unable to send order to kitchen. Your cart is saved so you can try again."));
            }
        }

        protected internal static string UrlLuotGoi(LuotGoiMon luot) =>
            "~/KH/ThanhToan.aspx?xong=" + luot.MaDon + "&luot=" + luot.MaLuot.ToString("N");

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object LayTrangThaiDon(long maDon)
        {
            if (maDon <= 0) return new { ok = false };
            XuLy.KhoiTaoBan(null);
            var ban = XuLy.BanHienTai;
            if (ban == null) return new { ok = false };

            var luot = XuLy.LuotDaGui.LastOrDefault(x => x.MaDon == maDon && x.MaBan == ban.MaBan);
            if (luot == null) return new { ok = false };

            var don = XuLy.LayDon(maDon, ban.MaBan, luot.MaYeuCauOnline);
            if (don == null) return new { ok = false };

            var items = XuLy.LayChiTietDon(maDon, ban.MaBan);
            bool daThanhToan = don.TrangThai == "DaThanhToan";
            bool donDaHuy = don.TrangThai == "DaHuy";
            bool ck = don.PhuongThuc == "ChuyenKhoan";
            decimal conPhaiThu = daThanhToan || donDaHuy ? 0 : Math.Max(0, don.TongTien - don.DaDoiSoat);
            decimal hoanLai = Math.Max(0, don.DaDoiSoat - don.TongTien);

            string ttLabel = donDaHuy ? NgonNguKH.T("Đã hủy hóa đơn", "Bill cancelled")
                : daThanhToan ? NgonNguKH.T("Đã thanh toán", "Paid")
                : ck ? (don.YeuCauOnlineHetHan
                    ? NgonNguKH.T("Yêu cầu của lượt này đã hết hạn", "Payment request expired")
                    : NgonNguKH.T("Chờ nhân viên xác nhận", "Waiting for staff confirmation"))
                : NgonNguKH.T("Trả tiền mặt tại bàn", "Pay cash at table");

            bool daXongHet = donDaHuy || (daThanhToan && items.All(i => i.TrangThai == "DaPhucVu" || i.TrangThai == "DaHuy"));

            return new
            {
                ok = true,
                tenBan = NgonNguKH.DichBan(ban.TenBan),
                donTrangThai = don.TrangThai,
                trangThaiLabel = ttLabel,
                daThanhToan = daThanhToan,
                donDaHuy = donDaHuy,
                tongTien = XuLy.Vnd(don.TongTien),
                conPhaiThu = XuLy.Vnd(conPhaiThu),
                hoanLai = hoanLai,
                hoanLaiText = XuLy.Vnd(hoanLai),
                daXongHet = daXongHet,
                items = items.Select(i => new
                {
                    maChiTiet = i.MaChiTiet,
                    trangThai = i.TrangThai,
                    trangThaiLabel = i.TrangThai == "ChoCheBien" ? NgonNguKH.T("Chờ chế biến", "Pending")
                        : i.TrangThai == "DangCheBien" ? NgonNguKH.T("Đang chế biến", "Cooking")
                        : i.TrangThai == "SanSangPhucVu" ? NgonNguKH.T("Sẵn sàng phục vụ", "Ready")
                        : i.TrangThai == "DaPhucVu" ? NgonNguKH.T("Đã phục vụ", "Served")
                        : i.TrangThai == "DaHuy" ? NgonNguKH.T("Đã hủy", "Cancelled")
                        : i.TrangThai
                }).ToArray()
            };
        }

        private static string DauVanTayGio()
        {
            var gio = new System.Web.Script.Serialization.JavaScriptSerializer().Serialize(new { Mon = XuLy.Gio, GhiChu = XuLy.LoiNhan });
            using (var sha = SHA256.Create())
                return Convert.ToBase64String(sha.ComputeHash(Encoding.UTF8.GetBytes(gio)));
        }
    }
}

using System;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

namespace BunDauQR.KH
{
    public partial class Menu : System.Web.UI.Page
    {
        const string MsgOk = "mb-space-sm p-3 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed font-label-md text-label-md";
        const string MsgErr = "mb-space-sm p-3 rounded-xl bg-error-container text-on-error-container font-label-md text-label-md";

        private string _qrError;

        protected string UrlLuotGanNhat
        {
            get
            {
                var ban = XuLy.BanHienTai;
                var luot = XuLy.LuotDaGui.LastOrDefault(x => x.MaBan == ban?.MaBan);
                return luot == null ? null : ThanhToan.UrlLuotGoi(luot);
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Không cache trang Menu để luôn đồng bộ món mới / sửa / xóa mềm / hết món từ Admin
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();


            if (!IsPostBack)
            {
                Guid? banCu = XuLy.BanHienTai?.MaQR;
                bool coGio = banCu.HasValue && XuLy.Gio.Count > 0;
                _qrError = XuLy.KhoiTaoBan(Request.QueryString["qr"]);
                string tenBanDaDoi = Session["KH_ThongBaoDoiBan"] as string;
                if (!string.IsNullOrEmpty(tenBanDaDoi))
                {
                    Session.Remove("KH_ThongBaoDoiBan");
                    ShowMsg(NgonNguKH.LaTiengAnh
                        ? ("Your dining session has been moved to " + NgonNguKH.DichBan(tenBanDaDoi) + ".")
                        : ("Phiên gọi món của bạn đã được chuyển sang " + tenBanDaDoi + "."), true);
                }
                else if (coGio && _qrError == null && XuLy.Gio.Count == 0)
                    ShowMsg(NgonNguKH.T(
                        "Bạn đã chuyển bàn hoặc bắt đầu phiên mới. Món trong giỏ cũ không được chuyển sang.",
                        "You switched tables or started a new session. Items from the previous cart were cleared."), true);
            }
        }

        // Chạy sau khi các sự kiện (thêm/xóa/gửi) xử lý xong => thực đơn & giỏ luôn đồng bộ mới nhất từ CSDL
        protected void Page_PreRender(object sender, EventArgs e)
        {
            Title = NgonNguKH.T("Thực Đơn", "Menu");
            btnHoanTac.Text = NgonNguKH.T("Hoàn tác", "Undo");
            pnlCartMini.Attributes["aria-label"] = NgonNguKH.T("Giỏ hàng đang chọn", "Current cart");

            BindMenu();

            BanInfo ban = XuLy.BanHienTai;
            bool coLoiQr = !string.IsNullOrEmpty(_qrError);

            pnlQrError.Visible = coLoiQr;
            litQrError.Text = coLoiQr ? Server.HtmlEncode(NgonNguKH.DichLoiQR(_qrError)) : "";
            ViewState["BanCuaTrang"] = ban?.MaQR;

            var deXuat = Session["KH_DeXuatDoiBan"] as Tuple<BanInfo, BanInfo>;
            bool coDeXuat = !coLoiQr && deXuat != null && deXuat.Item1 != null && deXuat.Item2 != null;
            pnlDoiBan.Visible = coDeXuat;
            if (coDeXuat)
            {
                string tenCu = NgonNguKH.DichBan(deXuat.Item1.TenBan);
                string tenMoi = NgonNguKH.DichBan(deXuat.Item2.TenBan);
                litDoiBanDesc.Text = Server.HtmlEncode(NgonNguKH.LaTiengAnh
                    ? ("You have an active order at " + tenCu + ". Would you like to move your entire order to " + tenMoi + "?")
                    : ("Bạn đang có đơn tại " + tenCu + ". Bạn có muốn chuyển toàn bộ đơn sang " + tenMoi + " không?"));
                litBtnDoiBan.Text = Server.HtmlEncode(NgonNguKH.LaTiengAnh
                    ? ("Move order to " + tenMoi)
                    : ("Chuyển đơn sang " + tenMoi));
            }

            if (ban != null)
                litKhuVucTop.Text = Server.HtmlEncode(NgonNguKH.DichKhuVuc(ban.KhuVuc));

            BindCart();
        }

        protected string LayDuongDanAnh(object hinhAnhObj)
        {
            string fallback = "data:image/svg+xml;utf8," + Server.UrlEncode(
                "<svg xmlns='http://www.w3.org/2000/svg' width='600' height='400' viewBox='0 0 600 400'>" +
                "<rect width='600' height='400' fill='#f6f3f2'/>" +
                "<text x='50%' y='50%' dominant-baseline='middle' text-anchor='middle' fill='#850024' font-family='sans-serif' font-size='24' font-weight='bold'>Bún Đậu Gia Lai</text>" +
                "</svg>");

            string img = hinhAnhObj == null ? "" : hinhAnhObj.ToString().Trim();
            if (string.IsNullOrEmpty(img))
                return fallback;

            if (img.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                img.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                return img;

            string virtualPath = (img.StartsWith("~/") || img.StartsWith("/")) ? img : "~/Images/MonAn/" + img;
            try
            {
                if (!System.IO.File.Exists(Server.MapPath(virtualPath)))
                {
                    string altPath = "~/img/" + System.IO.Path.GetFileName(img);
                    if (System.IO.File.Exists(Server.MapPath(altPath)))
                        return ResolveUrl(altPath);
                    return fallback;
                }
            }
            catch { }

            return ResolveUrl(virtualPath);
        }

        void BindMenu()
        {
            try
            {
                var cats = XuLy.LayDanhMuc();
                var dishes = XuLy.LayMonAn();
                int soTopping = dishes.Count(mon => mon.LaTopping);
                litAllCount.Text = dishes.Count.ToString();
                litToppingCount.Text = soTopping.ToString();
                rptCategory.DataSource = cats;
                rptCategory.DataBind();
                rptDishes.DataSource = dishes;
                rptDishes.DataBind();
            }
            catch (Exception ex)
            {
                Trace.Warn("Menu", "Không tải được thực đơn.", ex);
                ShowMsg(Context.IsCustomErrorEnabled
                    ? NgonNguKH.T("Không tải được thực đơn. Vui lòng thử lại.", "Unable to load the menu. Please try again.")
                    : NgonNguKH.T("Không tải được thực đơn: ", "Unable to load the menu: ") + ex.Message, false);
            }
        }

        void BindCart()
        {
            var gio = XuLy.Gio;
            decimal tam = XuLy.TamTinh(gio);
            decimal vat = XuLy.TinhVat(tam);
            int soPhan = XuLy.TongSoPhan(gio);

            rptCart.DataSource = CacDongXemTruoc();
            rptCart.DataBind();
            if (gio.Count == 0)
                pnlCartMini.Attributes["hidden"] = "hidden";
            else
                pnlCartMini.Attributes.Remove("hidden");

            litBadge.Text = NgonNguKH.SoPhan(soPhan);
            litTotal.Text = XuLy.Vnd(tam + vat);
        }

        private static CartItem[] CacDongXemTruoc()
        {
            var hoanTac = MucHoanTac;
            return XuLy.Gio.AsEnumerable().Reverse()
                .OrderByDescending(it => hoanTac != null && ReferenceEquals(it, hoanTac.Item1)).Take(2).ToArray();
        }

        [WebMethod(EnableSession = true)]
        public static object CapNhatGio(string maQR, int maMon, int soLuong, string ghiChu, bool hoanTac)
        {
            if (!string.Equals(XuLy.BanHienTai?.MaQR.ToString("D") ?? "", maQR, StringComparison.OrdinalIgnoreCase))
                return new
                {
                    ok = false,
                    message = NgonNguKH.T(
                        "Bàn đã thay đổi. Vui lòng mở lại thực đơn của bàn hiện tại.",
                        "Your table has changed. Please reopen the menu for your current table.")
                };

            string message;
            bool ok = hoanTac ? HoanTac(out message) : ThemMon(maMon, soLuong, ghiChu, out message);
            var gio = XuLy.Gio;
            decimal tamTinh = XuLy.TamTinh(gio);
            return new
            {
                ok, message, count = XuLy.TongSoPhan(gio), subtotal = XuLy.Vnd(tamTinh),
                total = XuLy.Vnd(tamTinh + XuLy.TinhVat(tamTinh)),
                lines = CacDongXemTruoc().Select(it => new { name = NgonNguKH.DichMon(it.TenMon), quantity = it.SoLuong }).ToArray()
            };
        }

        void ShowMsg(string text, bool ok)
        {
            pnlMsg.Visible = true;
            pnlMsg.CssClass = ok ? MsgOk : MsgErr;
            litMsg.Text = Server.HtmlEncode(text);
        }

        // Thêm món vào giỏ
        protected void rptDishes_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "add") return;
            if (!CungBanTrenTrang()) return;

            int maMon;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maMon)) return;

            var hfQty = (HtmlInputHidden)e.Item.FindControl("hfQty");
            var txtNote = (TextBox)e.Item.FindControl("txtNote");
            int qty;
            int.TryParse(hfQty.Value, out qty);
            string message;
            if (!ThemMon(maMon, qty, txtNote?.Text, out message))
            {
                ShowMsg(message, false);
                return;
            }
            var json = new System.Web.Script.Serialization.JavaScriptSerializer()
                .Serialize(message).Replace("<", "\\u003c");
            ClientScript.RegisterStartupScript(GetType(), "daThem", "showAdded(" + json + ");", true);
            hfQty.Value = "1";
            if (txtNote != null) txtNote.Text = "";
        }

        private static bool ThemMon(int maMon, int qty, string ghiChu, out string message)
        {
            MonAnInfo mon = XuLy.LayMon(maMon);
            if (mon == null || mon.HetMon)
            {
                message = NgonNguKH.T(
                    "Món này hiện đã hết hoặc không còn trong thực đơn.",
                    "This dish is currently sold out or no longer on the menu.");
                return false;
            }
            int soPhanTruoc = XuLy.TongSoPhan(XuLy.Gio);
            var dong = XuLy.ThemVaoGio(mon, Math.Max(1, Math.Min(99, qty)), mon.LaTopping ? "" : ghiChu);
            int daThem = XuLy.TongSoPhan(XuLy.Gio) - soPhanTruoc;
            if (daThem == 0)
            {
                message = NgonNguKH.T(
                    "Món này đã đạt số lượng tối đa trong giỏ.",
                    "Maximum quantity reached for this item in your cart.");
                return false;
            }
            HttpContext.Current.Session["MenuUndo"] = Tuple.Create(dong, daThem, dong.SoLuong);
            message = NgonNguKH.T("Đã thêm ", "Added ") + daThem + " × " + NgonNguKH.DichMon(mon.TenMon);
            return true;
        }

        private static Tuple<CartItem, int, int> MucHoanTac
        {
            get { return HttpContext.Current.Session["MenuUndo"] as Tuple<CartItem, int, int>; }
        }

        protected void btnHoanTac_Click(object sender, EventArgs e)
        {
            if (!CungBanTrenTrang()) return;
            string message;
            bool ok = HoanTac(out message);
            ShowMsg(message, ok);
        }

        private static bool HoanTac(out string message)
        {
            var muc = MucHoanTac;
            HttpContext.Current.Session.Remove("MenuUndo");
            if (muc == null || !XuLy.Gio.Contains(muc.Item1) || muc.Item1.SoLuong != muc.Item3)
            {
                message = NgonNguKH.T(
                    "Không thể hoàn tác vì giỏ hàng đã thay đổi.",
                    "Cannot undo because your cart has changed.");
                return false;
            }

            if (muc.Item1.SoLuong == muc.Item2)
                XuLy.Gio.Remove(muc.Item1);
            else
                muc.Item1.SoLuong -= muc.Item2;
            message = NgonNguKH.T("Đã hoàn tác lượt thêm món.", "Last addition undone.");
            return true;
        }

        protected void btnXacNhanDoiBanKH_Click(object sender, EventArgs e)
        {
            var deXuat = Session["KH_DeXuatDoiBan"] as Tuple<BanInfo, BanInfo>;
            Session.Remove("KH_DeXuatDoiBan");
            if (deXuat == null || deXuat.Item1 == null || deXuat.Item2 == null || !deXuat.Item1.MaPhien.HasValue)
                return;

            string msg;
            if (XuLy.DoiBanPhien(deXuat.Item1.MaPhien.Value, deXuat.Item1.MaBan, deXuat.Item2.MaBan, out msg))
            {
                XuLy.CapNhatBanTrongPhien(deXuat.Item1, deXuat.Item2);
                ShowMsg(NgonNguKH.LaTiengAnh
                    ? ("Moved your order from " + NgonNguKH.DichBan(deXuat.Item1.TenBan) + " to " + NgonNguKH.DichBan(deXuat.Item2.TenBan) + ".")
                    : msg, true);
            }
            else
            {
                ShowMsg(NgonNguKH.LaTiengAnh ? "Unable to move table. Please ask staff for assistance." : msg, false);
            }
        }

        protected void btnBoQuaDoiBanKH_Click(object sender, EventArgs e)
        {
            var deXuat = Session["KH_DeXuatDoiBan"] as Tuple<BanInfo, BanInfo>;
            if (deXuat != null && deXuat.Item2 != null)
                XuLy.ChuyenSangBanMoiBoQuaCu(deXuat.Item2);
            else
                Session.Remove("KH_DeXuatDoiBan");
            ShowMsg(NgonNguKH.T("Đã bắt đầu phiên mới tại bàn vừa quét.", "Started a fresh session at this table."), true);
        }

        private bool CungBanTrenTrang()
        {
            if (Equals(ViewState["BanCuaTrang"], XuLy.BanHienTai?.MaQR)) return true;
            ShowMsg(NgonNguKH.T(
                "Bàn đã thay đổi. Vui lòng kiểm tra số bàn trước khi chọn món.",
                "Your table has changed. Please verify your table number before ordering."), false);
            return false;
        }
    }
}

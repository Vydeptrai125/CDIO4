using System;
using System.Web.UI.WebControls;

namespace BunDauQR.KH
{
    public partial class GioHang : System.Web.UI.Page
    {
        const string MsgOk = "p-3 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed font-label-md text-label-md";
        const string MsgErr = "p-3 rounded-xl bg-error-container text-on-error-container font-label-md text-label-md";

        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetNoStore();
            if (!IsPostBack)
                XuLy.KhoiTaoBan(Request.QueryString["qr"]);

            if (!IsPostBack)
                txtLoiNhan.Text = XuLy.LoiNhan;
            else if (CungBanTrenTrang())
                XuLy.LoiNhan = txtLoiNhan.Text;   // luôn lưu lời nhắn khi người dùng thao tác
        }

        // PreRender: chạy sau mọi sự kiện (+, -, xóa, lưu ghi chú) nên tiền luôn được tính lại đúng
        protected void Page_PreRender(object sender, EventArgs e)
        {
            Title = NgonNguKH.T("Giỏ Hàng", "Cart");
            txtLoiNhan.Attributes["placeholder"] = NgonNguKH.T(
                "Ghi chú gửi bếp (ví dụ: lên món cùng lúc, mắm tôm ít chanh, ớt để riêng...)",
                "Note for kitchen (e.g., serve together, less lime in shrimp paste, chili on side...)");
            btnXoaTatCa.OnClientClick = NgonNguKH.T(
                "return confirm('Xóa toàn bộ món trong giỏ hàng?');",
                "return confirm('Remove all items from your cart?');");

            BanInfo ban = XuLy.BanHienTai;
            ViewState["BanCuaTrang"] = ban?.MaQR;
            litTenBan.Text = ban == null
                ? NgonNguKH.T("Chưa xác định bàn", "No table selected")
                : Server.HtmlEncode(NgonNguKH.DichBan(ban.TenBan));
            litKhuVuc.Text = ban == null ? "" : Server.HtmlEncode(NgonNguKH.DichKhuVuc(ban.KhuVuc));
            BindCart();
        }

        void BindCart()
        {
            var gio = XuLy.Gio;
            decimal tam = XuLy.TamTinh(gio);
            decimal vat = XuLy.TinhVat(tam);

            rptItems.DataSource = gio;
            rptItems.DataBind();

            pnlCart.Visible = gio.Count > 0;
            pnlEmpty.Visible = gio.Count == 0;
            btnThanhToan.Enabled = gio.Count > 0 && XuLy.BanHienTai?.DaQuetQR == true;

            litSoMon.Text = NgonNguKH.LaTiengAnh
                ? (gio.Count + (gio.Count == 1 ? " dish • " : " dishes • ") + NgonNguKH.SoPhan(XuLy.TongSoPhan(gio)))
                : (gio.Count + " món • " + XuLy.TongSoPhan(gio) + " phần ăn");
            litSubtotal.Text = XuLy.Vnd(tam);
            litVatPct.Text = XuLy.VatPercent.ToString("0.##");
            litVat.Text = XuLy.Vnd(vat);
            litTotal.Text = XuLy.Vnd(tam + vat);
        }

        void ShowMsg(string text, bool ok)
        {
            pnlMsg.Visible = true;
            pnlMsg.CssClass = ok ? MsgOk : MsgErr;
            litMsg.Text = Server.HtmlEncode(text);
        }

        // +, -, xóa món, lưu ghi chú
        protected void rptItems_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (!CungBanTrenTrang()) return;
            int i = e.Item.ItemIndex;
            switch (e.CommandName)
            {
                case "inc": XuLy.DoiSoLuong(i, +1); break;
                case "dec": XuLy.DoiSoLuong(i, -1); break;
                case "del": XuLy.XoaMon(i); break;
                case "savenote":
                    var txt = (TextBox)e.Item.FindControl("txtNote");
                    if (txt != null) XuLy.CapNhatGhiChu(i, txt.Text);
                    ShowMsg(NgonNguKH.T("Đã cập nhật ghi chú.", "Note updated."), true);
                    break;
            }
        }

        protected void btnXoaTatCa_Click(object sender, EventArgs e)
        {
            if (!CungBanTrenTrang()) return;
            XuLy.Gio.Clear();
            XuLy.LoiNhan = "";
            txtLoiNhan.Text = "";
        }

        // Sang trang thanh toán (đơn chỉ được gửi cho bếp sau khi chọn phương thức thanh toán)
        protected void btnThanhToan_Click(object sender, EventArgs e)
        {
            if (!CungBanTrenTrang()) return;
            if (XuLy.BanHienTai?.DaQuetQR != true) { ShowMsg(NgonNguKH.T("Quét mã QR tại bàn để gửi món.", "Scan the table QR code to place an order."), false); return; }
            if (XuLy.Gio.Count == 0) { ShowMsg(NgonNguKH.T("Giỏ hàng đang trống.", "Your cart is empty."), false); return; }
            XuLy.LoiNhan = txtLoiNhan.Text;
            Response.Redirect("~/KH/ThanhToan.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private bool CungBanTrenTrang()
        {
            if (Equals(ViewState["BanCuaTrang"], XuLy.BanHienTai?.MaQR)) return true;
            ShowMsg(NgonNguKH.T("Bàn đã thay đổi. Vui lòng kiểm tra lại giỏ hàng.", "Your table has changed. Please review your cart."), false);
            return false;
        }
    }
}

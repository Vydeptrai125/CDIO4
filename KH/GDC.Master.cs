using System;
using System.IO;
using System.Web.UI;

namespace BunDauQR.KH
{
    public partial class GDC : System.Web.UI.MasterPage
    {
        const string NavBase = "px-space-md py-space-xs rounded-lg font-label-lg text-label-lg whitespace-nowrap transition-colors ";
        const string NavOff = "text-on-surface-variant hover:text-on-surface";
        const string NavOn = "bg-primary-container text-on-primary font-semibold shadow-sm";

        protected void Page_Init(object sender, EventArgs e)
        {
            string queryLang = Request.QueryString["lang"];
            if (!string.IsNullOrWhiteSpace(queryLang))
                NgonNguKH.DatNgonNgu(queryLang);
        }

        // PreRender: chạy sau khi trang con xử lý xong sự kiện (thêm/xóa giỏ) nên số liệu luôn mới nhất
        protected void Page_PreRender(object sender, EventArgs e)
        {
            bool isEn = NgonNguKH.LaTiengAnh;

            BanInfo ban = XuLy.BanHienTai;
            string ten = ban == null
                ? NgonNguKH.T("Chưa xác định bàn", "No table")
                : NgonNguKH.DichBan(ban.TenBan);
            if (ban != null && !DangOTrang("menu") && !string.IsNullOrWhiteSpace(ban.KhuVuc))
                ten += " • " + NgonNguKH.DichKhuVuc(ban.KhuVuc).Replace(" - ", " / ");
            litBan.Text = Server.HtmlEncode(ten);

            var gio = XuLy.Gio;
            litGio.Text = NgonNguKH.SoMon(XuLy.TongSoPhan(gio)) + " • " + XuLy.Vnd(XuLy.TamTinh(gio));

            btnLangVi.CssClass = isEn ? "customer-lang-btn" : "customer-lang-btn customer-lang-btn-active";
            btnLangEn.CssClass = isEn ? "customer-lang-btn customer-lang-btn-active" : "customer-lang-btn";
            btnLangVi.Attributes["aria-pressed"] = isEn ? "false" : "true";
            btnLangEn.Attributes["aria-pressed"] = isEn ? "true" : "false";
        }

        protected void btnLangVi_Click(object sender, EventArgs e)
        {
            DoiNgonNgu("vi");
        }

        protected void btnLangEn_Click(object sender, EventArgs e)
        {
            DoiNgonNgu("en");
        }

        private void DoiNgonNgu(string lang)
        {
            NgonNguKH.DatNgonNgu(lang);
            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        /// <summary>Trả về class CSS cho link menu (đang ở trang nào thì tô đậm).</summary>
        protected string NavClass(string key)
        {
            return NavBase + (DangOTrang(key) ? NavOn : NavOff);
        }

        private bool DangOTrang(string key)
        {
            string page = Path.GetFileNameWithoutExtension(Request.AppRelativeCurrentExecutionFilePath ?? "");
            return string.Equals(page, key, StringComparison.OrdinalIgnoreCase);
        }
    }
}

using System;
using System.IO;
using System.Web.Security;
using System.Web.Services;
using System.Web.UI;

namespace BunDauQR.boPhanBep
{
    public partial class DashboardBep : MasterPage
    {
        private const string NavBase = "w-full min-h-[48px] px-3.5 py-2.5 rounded-xl transition-all active:scale-[0.98] flex items-center justify-between gap-2 text-left ";
        private const string NavActive = "bg-[#881337] text-[#ffffff] font-bold shadow-[0_4px_14px_rgba(136,19,55,0.25)]";
        private const string NavInactive = "text-[#574144] hover:bg-[#f2f4f6] hover:text-[#191c1e] font-semibold";

        private const string BadgeActive = "text-[11px] font-bold px-2.5 py-1 rounded-full bg-[#640023] text-[#ff93a6] tabular-nums shrink-0";
        private const string BadgeInactive = "text-[11px] font-bold px-2.5 py-1 rounded-full bg-[#f2f4f6] text-[#191c1e] tabular-nums shrink-0";

        public string PageTitle { get; set; }
        public string PageSubTitle { get; set; }

        protected int InitialChoCheBien { get; private set; }
        protected int InitialDangCheBien { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            HienThiTaiKhoanBep();

            string title = string.IsNullOrWhiteSpace(PageTitle) ? "Dashboard bếp" : PageTitle.Trim();
            string subTitle = string.IsNullOrWhiteSpace(PageSubTitle) ? "" : PageSubTitle.Trim();

            Lit_PageTitle.Text = Server.HtmlEncode(title);
            Lit_PageSubTitle.Text = Server.HtmlEncode(subTitle);

            if (!IsPostBack)
            {
                var stats = BepService.LayThongKeMenu();
                InitialChoCheBien = stats.soChoCheBien;
                InitialDangCheBien = stats.soDangCheBien;
            }
        }

        private void HienThiTaiKhoanBep()
        {
            string hoTen = Convert.ToString(Session["HoTen"] ?? "").Trim();
            string tenDangNhap = Convert.ToString(Session["TenDangNhap"] ?? "").Trim();
            string hienThi = !string.IsNullOrEmpty(hoTen) ? hoTen : tenDangNhap;
            Lit_TenBep.Text = Server.HtmlEncode(string.IsNullOrEmpty(hienThi) ? "Bếp chính" : hienThi);
        }

        protected bool IsActivePage(string pageKey)
        {
            string current = Path.GetFileNameWithoutExtension(Request.AppRelativeCurrentExecutionFilePath ?? "");
            return string.Equals(current, pageKey, StringComparison.OrdinalIgnoreCase);
        }

        protected string NavClass(string pageKey)
        {
            return NavBase + (IsActivePage(pageKey) ? NavActive : NavInactive);
        }

        protected string BadgeClass(string pageKey)
        {
            return IsActivePage(pageKey) ? BadgeActive : BadgeInactive;
        }

        protected void Btn_DangXuatAn_Click(object sender, EventArgs e)
        {
            Session.Remove("MaTaiKhoan");
            Session.Remove("TenDangNhap");
            Session.Remove("HoTen");
            Session.Remove("VaiTro");
            Session.Remove("Admin");
            FormsAuthentication.SignOut();

            Response.Redirect(PhanQuyen.TrangDangNhap, false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}

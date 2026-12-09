using System;
using System.Collections.Generic;
using System.IO;
using System.Web.Security;
using System.Web.UI;

namespace BunDauQR.Admin
{
    public partial class AdminMaster : System.Web.UI.MasterPage
    {
        private const string NavBase = "flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-[13.5px] transition-all duration-150 ";
        private const string NavActive = "bg-gradient-to-r from-primary-container to-primary text-white font-semibold shadow-md shadow-primary/20";
        private const string NavInactive = "text-on-surface-variant hover:bg-surface-container-low hover:text-primary font-medium";

        protected bool LaQuanTri => PhanQuyen.ChoPhep(Session, PhanQuyen.Admin);
        protected string TrangChu => LaQuanTri ? "~/Admin/QuanLyMenu.aspx" : "~/nhanVienPhucVu/ChoPhucVu.aspx";
        protected List<NguyenLieuSapHetInfo> NguyenLieuSapHet { get; private set; } = new List<NguyenLieuSapHetInfo>();
        protected List<YeuCauNhapGap> YeuCauTuBep { get; private set; } = new List<YeuCauNhapGap>();
        protected int TongCanhBaoKho => NguyenLieuSapHet.Count + YeuCauTuBep.Count;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Page.Form != null)
                Page.Form.Enctype = "multipart/form-data";

            HienThiThongTinNguoiDung();
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            if (LaQuanTri)
            {
                NguyenLieuSapHet = XuLy.LayNguyenLieuSapHet();
                YeuCauTuBep = CanhBaoKhoService.LayYeuCauTuBep();
            }
        }

        public bool KiemTraQuyenAdmin()
        {
            return LaQuanTri;
        }

        private void HienThiThongTinNguoiDung()
        {
            string hoTen = Convert.ToString(Session["HoTen"] ?? "").Trim();
            string tenDangNhap = Convert.ToString(Session["TenDangNhap"] ?? Session["Admin"] ?? "").Trim();
            string hienThi = !string.IsNullOrEmpty(hoTen) ? hoTen : tenDangNhap;
            Lit_AdminName.Text = Server.HtmlEncode(string.IsNullOrEmpty(hienThi) ? "Quản trị viên" : hienThi);
        }

        protected string NavClass(string pageKey)
        {
            string current = Path.GetFileNameWithoutExtension(Request.AppRelativeCurrentExecutionFilePath ?? "");
            bool active = string.Equals(current, pageKey, StringComparison.OrdinalIgnoreCase);
            return NavBase + (active ? NavActive : NavInactive);
        }

        protected void Btn_DangXuat_Click(object sender, EventArgs e)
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

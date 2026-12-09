using System;
using System.Web;
using System.Web.SessionState;

namespace BunDauQR
{
    internal static class PhanQuyen
    {
        internal const string TrangDangNhap = "~/NhanVien/DangNhap.aspx";
        internal const string Admin = "Admin";
        internal const string NhanVien = "NhanVien";
        internal const string Bep = "Bep";

        internal static string VaiTro(HttpSessionState session)
        {
            int ma;
            if (session == null || !int.TryParse(Convert.ToString(session["MaTaiKhoan"]), out ma)
                || ma <= 0 || string.IsNullOrWhiteSpace(Convert.ToString(session["TenDangNhap"])))
                return "";
            return Convert.ToString(session["VaiTro"]).Trim();
        }

        internal static bool ChoPhep(HttpSessionState session, string quyen)
        {
            string vaiTro = VaiTro(session);
            return string.Equals(vaiTro, Admin, StringComparison.OrdinalIgnoreCase)
                || string.Equals(vaiTro, quyen, StringComparison.OrdinalIgnoreCase);
        }

        internal static string TrangLamViec(string vaiTro)
        {
            switch (vaiTro)
            {
                case Admin: return "~/Admin/QuanLyDanhMuc.aspx";
                case NhanVien: return "~/Admin/QuanLyThanhToan.aspx?khu=phuc-vu";
                case Bep: return "~/boPhanBep/DonMoi.aspx";
                default: return null;
            }
        }

        internal static T TuChoiApi<T>() where T : new()
        {
            var context = HttpContext.Current;
            context.Response.StatusCode = string.IsNullOrEmpty(VaiTro(context.Session)) ? 401 : 403;
            context.Response.TrySkipIisCustomErrors = true;
            context.Response.SuppressFormsAuthenticationRedirect = true;
            return new T();
        }
    }
}

using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.SessionState;

namespace BunDauQR
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_BeginRequest(object sender, EventArgs e)
        {
            if (Request.IsSecureConnection
                || !string.Equals(ConfigurationManager.AppSettings["RequirePublicHttps"], "true", StringComparison.OrdinalIgnoreCase)
                || Request.Path.StartsWith("/.well-known/acme-challenge/", StringComparison.OrdinalIgnoreCase))
                return;

            if (Request.HttpMethod == "GET" || Request.HttpMethod == "HEAD")
            {
                Uri diaChi = DiaChiCongKhai.DocDiaChiGoc();
                if (diaChi == null)
                    throw new ConfigurationErrorsException("RequirePublicHttps cần PublicBaseUrl.");

                Response.Redirect(diaChi.GetLeftPart(UriPartial.Authority) + Request.Url.PathAndQuery, false);
            }
            else
            {
                Response.StatusCode = 403;
                Response.TrySkipIisCustomErrors = true;
                Response.SuppressFormsAuthenticationRedirect = true;
            }

            CompleteRequest();
        }

        protected void Application_PostAcquireRequestState(object sender, EventArgs e)
        {
            string trang = Request.AppRelativeCurrentExecutionFilePath ?? "";
            string quyen;
            if (trang.StartsWith("~/boPhanBep/", StringComparison.OrdinalIgnoreCase))
                quyen = PhanQuyen.Bep;
            else if (trang.StartsWith("~/nhanVienPhucVu/", StringComparison.OrdinalIgnoreCase))
                quyen = PhanQuyen.NhanVien;
            else if (trang.StartsWith("~/Admin/", StringComparison.OrdinalIgnoreCase))
                quyen = trang.Equals("~/Admin/QuanLyThanhToan.aspx", StringComparison.OrdinalIgnoreCase)
                    || (trang.Equals("~/Admin/ChiTietHoaDonBaoCao.aspx", StringComparison.OrdinalIgnoreCase)
                        && Request.QueryString["scope"] == "payment") ? PhanQuyen.NhanVien : PhanQuyen.Admin;
            else
                return;

            Response.Cache.SetNoStore();
            if (PhanQuyen.ChoPhep(Context.Session, quyen))
                return;

            bool chuaDangNhap = string.IsNullOrEmpty(PhanQuyen.VaiTro(Context.Session));
            bool api = !string.IsNullOrEmpty(Request.PathInfo);
            if (chuaDangNhap && !api)
                Response.Redirect(VirtualPathUtility.ToAbsolute(PhanQuyen.TrangDangNhap), false);
            else
            {
                Response.StatusCode = chuaDangNhap ? 401 : 403;
                Response.TrySkipIisCustomErrors = true;
                Response.SuppressFormsAuthenticationRedirect = true;
                Response.ContentType = "text/plain";
                Response.Write("Bạn không có quyền truy cập chức năng này.");
            }
            CompleteRequest();
        }
    }
}

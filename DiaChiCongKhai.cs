using System;
using System.Configuration;
using System.Web;

namespace BunDauQR
{
    internal static class DiaChiCongKhai
    {
        private const string Khoa = "PublicBaseUrl";

        internal static Uri DocDiaChiGoc()
        {
            string giaTri = ConfigurationManager.AppSettings[Khoa];
            if (string.IsNullOrWhiteSpace(giaTri))
                return null;

            Uri uri;
            if (!Uri.TryCreate(giaTri.Trim(), UriKind.Absolute, out uri)
                || uri.Scheme != Uri.UriSchemeHttps || string.IsNullOrEmpty(uri.Host)
                || !string.IsNullOrEmpty(uri.UserInfo) || !string.IsNullOrEmpty(uri.Query)
                || !string.IsNullOrEmpty(uri.Fragment))
                throw new ConfigurationErrorsException("PublicBaseUrl phải là URL HTTPS gốc của ứng dụng, có thể kèm thư mục ảo.");

            return new Uri(uri.AbsoluteUri.TrimEnd('/') + "/", UriKind.Absolute);
        }

        internal static string UrlTuyetDoi(HttpRequest request, string duongDanUngDung)
        {
            Uri diaChiGoc = DocDiaChiGoc();
            if (diaChiGoc != null)
                return new Uri(diaChiGoc, duongDanUngDung.Substring(2)).AbsoluteUri;

            return request.Url.GetLeftPart(UriPartial.Authority)
                + VirtualPathUtility.ToAbsolute(duongDanUngDung, request.ApplicationPath);
        }
    }
}

using System;
using System.Configuration;
using System.Text;
using System.Web;
using System.Web.Caching;

namespace BunDauQR
{
    internal static class XacThucMatKhau
    {
        private static readonly object KhoaBoDem = new object();
        private static readonly TimeSpan ThoiHan = TimeSpan.FromMinutes(15);

        internal static bool ChoThuDangNhap(string diaChi, string tenDangNhap, string nhom = "Login")
        {
            string khoaDiaChi = nhom + ":IP:" + diaChi;
            string khoaTaiKhoan = KhoaTheoTaiKhoan(diaChi, tenDangNhap, nhom);
            lock (KhoaBoDem)
            {
                var theoDiaChi = (BoDem)HttpRuntime.Cache[khoaDiaChi];
                var theoTaiKhoan = (BoDem)HttpRuntime.Cache[khoaTaiKhoan];
                if ((theoDiaChi != null && theoDiaChi.SoLan >= 30)
                    || (theoTaiKhoan != null && theoTaiKhoan.SoLan >= 5))
                    return false;

                TangBoDem(khoaDiaChi, theoDiaChi);
                TangBoDem(khoaTaiKhoan, theoTaiKhoan);
                return true;
            }
        }

        internal static void DangNhapThanhCong(string diaChi, string tenDangNhap, string nhom = "Login")
        {
            lock (KhoaBoDem)
                HttpRuntime.Cache.Remove(KhoaTheoTaiKhoan(diaChi, tenDangNhap, nhom));
        }

        internal static bool Khop(string matKhau, string giaTriLuu)
        {
            if (giaTriLuu.StartsWith("$2", StringComparison.Ordinal))
            {
                if (giaTriLuu.Length != 60 || Encoding.UTF8.GetByteCount(matKhau) > 72)
                    return false;

                try
                {
                    return BCrypt.Net.BCrypt.Verify(matKhau, giaTriLuu);
                }
                catch (BCrypt.Net.SaltParseException)
                {
                    return false;
                }
                catch (ArgumentException)
                {
                    return false;
                }
                catch (FormatException)
                {
                    return false;
                }
            }

            return !string.Equals(ConfigurationManager.AppSettings["RejectLegacyPasswordHashes"], "true", StringComparison.OrdinalIgnoreCase)
                && string.Equals(giaTriLuu, matKhau.Trim(), StringComparison.Ordinal);
        }

        private static string KhoaTheoTaiKhoan(string diaChi, string tenDangNhap, string nhom)
        {
            return nhom + ":Account:" + diaChi + ":" + tenDangNhap.ToUpperInvariant();
        }

        private static void TangBoDem(string khoa, BoDem boDem)
        {
            if (boDem == null)
            {
                boDem = new BoDem();
                HttpRuntime.Cache.Insert(khoa, boDem, null, DateTime.UtcNow.Add(ThoiHan), Cache.NoSlidingExpiration);
            }
            boDem.SoLan++;
        }

        private sealed class BoDem
        {
            internal int SoLan;
        }
    }
}

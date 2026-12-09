using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;

namespace BunDauQR
{
    public sealed class CanhBaoEmailConfig
    {
        public string EmailNhan { get; set; }
        public string SmtpUser { get; set; }
        public string SmtpPass { get; set; }
        public bool TuDongGui { get; set; }
    }

    public sealed class YeuCauNhapGap
    {
        public long Id { get; set; }
        public string ThoiGian { get; set; }
        public string NguoiGui { get; set; }
        public string GhiChu { get; set; }
        public string DanhSachNL { get; set; }
    }

    /// <summary>
    /// Quản lý thông báo nhập hàng gấp từ Bếp -> Admin và gửi Email cảnh báo tồn kho (Gmail SMTP).
    /// </summary>
    public static class CanhBaoKhoService
    {
        private static readonly object SyncLock = new object();
        private static readonly List<YeuCauNhapGap> DanhSachYeuCau = new List<YeuCauNhapGap>();
        private static long _nextId = DateTime.UtcNow.Ticks / TimeSpan.TicksPerSecond;
        private static CanhBaoEmailConfig _cachedConfig;
        private static DateTime _lastAutoEmailUtc = DateTime.MinValue;

        private static string ConfigPath
        {
            get
            {
                try
                {
                    var ctx = HttpContext.Current;
                    if (ctx != null && ctx.Server != null)
                        return ctx.Server.MapPath("~/App_Data/CanhBaoKhoEmail.json");
                }
                catch { }
                return Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "App_Data", "CanhBaoKhoEmail.json");
            }
        }

        public static CanhBaoEmailConfig LayCauHinhEmail()
        {
            lock (SyncLock)
            {
                if (_cachedConfig == null)
                {
                    _cachedConfig = new CanhBaoEmailConfig { TuDongGui = true };
                    try
                    {
                        string path = ConfigPath;
                        if (File.Exists(path))
                        {
                            string json = File.ReadAllText(path, Encoding.UTF8);
                            var loaded = new JavaScriptSerializer().Deserialize<CanhBaoEmailConfig>(json);
                            if (loaded != null) _cachedConfig = loaded;
                        }
                    }
                    catch { }
                }

                // Cho phép fallback từ Web.config appSettings nếu chưa nhập trên web
                return new CanhBaoEmailConfig
                {
                    EmailNhan = !string.IsNullOrWhiteSpace(_cachedConfig.EmailNhan)
                        ? _cachedConfig.EmailNhan
                        : (ConfigurationManager.AppSettings["AlertRecipientEmail"] ?? ""),
                    SmtpUser = !string.IsNullOrWhiteSpace(_cachedConfig.SmtpUser)
                        ? _cachedConfig.SmtpUser
                        : (ConfigurationManager.AppSettings["AlertSmtpUser"] ?? ""),
                    SmtpPass = !string.IsNullOrWhiteSpace(_cachedConfig.SmtpPass)
                        ? _cachedConfig.SmtpPass
                        : (ConfigurationManager.AppSettings["AlertSmtpPass"] ?? ""),
                    TuDongGui = _cachedConfig.TuDongGui
                };
            }
        }

        public static void LuuCauHinhEmail(string emailNhan, string smtpUser, string smtpPass, bool tuDongGui)
        {
            lock (SyncLock)
            {
                var current = LayCauHinhEmail();
                var cfg = new CanhBaoEmailConfig
                {
                    EmailNhan = (emailNhan ?? "").Trim(),
                    SmtpUser = (smtpUser ?? "").Trim(),
                    // Nếu để trống mật khẩu khi lưu lại -> giữ nguyên mật khẩu cũ đã lưu; tự xóa khoảng trắng trong App Password
                    SmtpPass = string.IsNullOrWhiteSpace(smtpPass) ? (current.SmtpPass ?? "") : smtpPass.Replace(" ", "").Trim(),
                    TuDongGui = tuDongGui
                };
                _cachedConfig = cfg;
                try
                {
                    string path = ConfigPath;
                    string dir = Path.GetDirectoryName(path);
                    if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir)) Directory.CreateDirectory(dir);
                    File.WriteAllText(path, new JavaScriptSerializer().Serialize(cfg), Encoding.UTF8);
                }
                catch { }
            }
        }

        public static YeuCauNhapGap TaoYeuCauTuBep(string nguoiGui, string ghiChu, out string ketQuaEmail)
        {
            var sapHet = XuLy.LayNguyenLieuSapHet();
            string dsText = sapHet.Count > 0
                ? string.Join(", ", sapHet.Take(6).Select(x => x.TenNguyenLieu + " (" + (x.DaHet ? "HẾT" : ("còn " + string.Format("{0:0.###}", x.SoLuongTon) + " " + x.DonViTinh)) + ")"))
                : "Bếp báo kiểm tra kho";

            YeuCauNhapGap yc;
            lock (SyncLock)
            {
                yc = new YeuCauNhapGap
                {
                    Id = ++_nextId,
                    ThoiGian = DateTime.Now.ToString("HH:mm dd/MM"),
                    NguoiGui = string.IsNullOrWhiteSpace(nguoiGui) ? "Bộ phận Bếp" : nguoiGui.Trim(),
                    GhiChu = string.IsNullOrWhiteSpace(ghiChu) ? "Nguyên liệu sắp hết, cần nhập gấp!" : ghiChu.Trim(),
                    DanhSachNL = dsText
                };
                DanhSachYeuCau.Insert(0, yc);
                if (DanhSachYeuCau.Count > 15)
                    DanhSachYeuCau.RemoveRange(15, DanhSachYeuCau.Count - 15);
            }

            // Gửi email cảnh báo ngay nếu đã cấu hình
            GuiEmailCanhBao(sapHet, yc.NguoiGui + ": " + yc.GhiChu, out ketQuaEmail, false);
            return yc;
        }

        public static List<YeuCauNhapGap> LayYeuCauTuBep()
        {
            lock (SyncLock)
            {
                return DanhSachYeuCau.Take(8).ToList();
            }
        }

        public static void XoaYeuCauDaXem()
        {
            lock (SyncLock)
            {
                DanhSachYeuCau.Clear();
            }
        }

        /// <summary>Tự động gửi email khi kho tụt xuống ngưỡng (chống spam: tối thiểu 15 phút/lần).</summary>
        public static void KiemTraVaGuiEmailTuDong()
        {
            var cfg = LayCauHinhEmail();
            if (!cfg.TuDongGui || string.IsNullOrWhiteSpace(cfg.EmailNhan) || string.IsNullOrWhiteSpace(cfg.SmtpUser) || string.IsNullOrWhiteSpace(cfg.SmtpPass))
                return;

            lock (SyncLock)
            {
                if ((DateTime.UtcNow - _lastAutoEmailUtc).TotalMinutes < 15) return;
                _lastAutoEmailUtc = DateTime.UtcNow;
            }

            var sapHet = XuLy.LayNguyenLieuSapHet();
            if (sapHet.Count == 0) return;

            string ignored;
            GuiEmailCanhBao(sapHet, "Cảnh báo tự động sau khi trừ kho đơn hàng", out ignored, false);
        }

        public static bool GuiEmailCanhBao(List<NguyenLieuSapHetInfo> sapHet, string ghiChuThem, out string thongBao, bool laEmailThu)
        {
            var cfg = LayCauHinhEmail();
            if (string.IsNullOrWhiteSpace(cfg.EmailNhan))
            {
                thongBao = "Chưa nhập Email nhận cảnh báo.";
                return false;
            }
            if (string.IsNullOrWhiteSpace(cfg.SmtpUser) || !cfg.SmtpUser.Contains("@"))
            {
                thongBao = "Gmail gửi đi (SMTP) phải là địa chỉ email hợp lệ (VD: tenban@gmail.com).";
                return false;
            }
            if (string.IsNullOrWhiteSpace(cfg.SmtpPass))
            {
                thongBao = "Chưa nhập App Password Gmail (16 ký tự).";
                return false;
            }

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                var sb = new StringBuilder();
                sb.Append("<div style='font-family:Segoe UI,Arial,sans-serif;max-width:620px;margin:0 auto;border:1px solid #e5d8d4;border-radius:14px;overflow:hidden;'>");
                sb.Append("<div style='background:#780016;color:#fff;padding:18px 22px;'>");
                sb.Append("<h2 style='margin:0;font-size:18px;'>Bún Đậu Gia Lai — Cảnh Báo Tồn Kho</h2>");
                sb.Append("<p style='margin:4px 0 0;font-size:13px;opacity:.9;'>Thời gian: " + DateTime.Now.ToString("HH:mm dd/MM/yyyy") + "</p>");
                sb.Append("</div><div style='padding:20px 22px;background:#fff;color:#1c1917;font-size:14px;'>");

                if (!string.IsNullOrWhiteSpace(ghiChuThem))
                    sb.Append("<p style='margin:0 0 14px;padding:10px 12px;background:#fffbeb;border:1px solid #fcd34d;border-radius:8px;'><strong>Ghi chú:</strong> " + HttpUtility.HtmlEncode(ghiChuThem) + "</p>");

                if (sapHet == null || sapHet.Count == 0)
                {
                    sb.Append("<p>Đây là email kiểm tra kết nối thành công. Hiện tại kho nguyên liệu đang ổn định.</p>");
                }
                else
                {
                    sb.Append("<p style='margin:0 0 10px;'>Hiện có <strong style='color:#be123c;'>" + sapHet.Count + " nguyên liệu</strong> sắp hết / đã hết cần nhập bổ sung:</p>");
                    sb.Append("<table style='width:100%;border-collapse:collapse;font-size:13px;'>");
                    sb.Append("<tr style='background:#f6f1ef;text-align:left;'><th style='padding:8px;border-bottom:1px solid #e5d8d4;'>Nguyên liệu</th><th style='padding:8px;border-bottom:1px solid #e5d8d4;'>Tồn hiện tại</th><th style='padding:8px;border-bottom:1px solid #e5d8d4;'>Ảnh hưởng Menu</th></tr>");
                    foreach (var nl in sapHet)
                    {
                        string tonText = nl.DaHet ? "<strong style='color:#be123c;'>ĐÃ HẾT</strong>" : ("<strong>" + string.Format("{0:0.###}", nl.SoLuongTon) + " " + HttpUtility.HtmlEncode(nl.DonViTinh) + "</strong>");
                        string monText = nl.SoMonAnhHuong > 0 ? (nl.SoMonAnhHuong + " món (" + HttpUtility.HtmlEncode(nl.TenCacMonAnhHuong) + ")") : "Chưa gán món";
                        sb.Append("<tr><td style='padding:8px;border-bottom:1px solid #f1ecea;'>" + HttpUtility.HtmlEncode(nl.TenNguyenLieu) + "</td>");
                        sb.Append("<td style='padding:8px;border-bottom:1px solid #f1ecea;'>" + tonText + "</td>");
                        sb.Append("<td style='padding:8px;border-bottom:1px solid #f1ecea;color:#645352;'>" + monText + "</td></tr>");
                    }
                    sb.Append("</table>");
                }
                sb.Append("<p style='margin:16px 0 0;font-size:12px;color:#645352;'>Email tự động từ hệ thống quản lý Bún Đậu Gia Lai.</p>");
                sb.Append("</div></div>");

                using (var mail = new MailMessage())
                {
                    mail.From = new MailAddress(cfg.SmtpUser, "Bún Đậu Gia Lai - Cảnh báo kho", Encoding.UTF8);
                    foreach (string addr in cfg.EmailNhan.Split(new[] { ',', ';' }, StringSplitOptions.RemoveEmptyEntries))
                    {
                        string trimmed = addr.Trim();
                        if (trimmed.Contains("@")) mail.To.Add(trimmed);
                    }
                    if (mail.To.Count == 0)
                    {
                        thongBao = "Địa chỉ Email nhận không hợp lệ.";
                        return false;
                    }
                    mail.Subject = laEmailThu
                        ? "[Bún Đậu Gia Lai] Kiểm tra gửi Email cảnh báo kho"
                        : ("[Cảnh báo kho] " + (sapHet != null ? sapHet.Count : 0) + " nguyên liệu sắp hết cần nhập");
                    mail.SubjectEncoding = Encoding.UTF8;
                    mail.Body = sb.ToString();
                    mail.BodyEncoding = Encoding.UTF8;
                    mail.IsBodyHtml = true;

                    using (var smtp = new SmtpClient("smtp.gmail.com", 587))
                    {
                        smtp.EnableSsl = true;
                        smtp.UseDefaultCredentials = false;
                        smtp.Credentials = new NetworkCredential(cfg.SmtpUser, cfg.SmtpPass);
                        smtp.Timeout = 10000;
                        smtp.Send(mail);
                    }
                }

                thongBao = "Đã gửi Email cảnh báo tới " + cfg.EmailNhan + " thành công!";
                return true;
            }
            catch (Exception ex)
            {
                thongBao = "Gửi Email thất bại: " + ex.Message;
                return false;
            }
        }
    }
}

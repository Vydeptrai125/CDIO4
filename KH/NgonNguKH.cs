using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;

namespace BunDauQR.KH
{
    /// <summary>
    /// Quản lý ngôn ngữ (Tiếng Việt / Tiếng Anh) dành riêng cho giao diện khách hàng (KH).
    /// Lưu lựa chọn vào Session + Cookie để giữ nguyên khi chuyển trang hoặc tải lại.
    /// </summary>
    public static class NgonNguKH
    {
        public const string CookieName = "BunDauQR_KH_Lang";
        private const string SessionKey = "KH_Lang";
        private const string ItemKey = "KH_Lang";

        private static readonly Dictionary<string, string> DanhMucEn = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            { "Bún Đậu Mắm Tôm", "Bun Dau Mam Tom" },
            { "Tràng Đặc Biệt", "Special Platters" },
            { "Món Thêm (Topping)", "Add-ons (Toppings)" },
            { "Món Thêm", "Add-ons" },
            { "Topping", "Toppings" },
            { "Nước Uống", "Drinks" },
            { "Đồ Uống", "Drinks" },
            { "Tráng Miệng", "Desserts" },
            { "Combo", "Combos" }
        };

        private static readonly Dictionary<string, string> MonAnEn = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            // Bún Đậu Mắm Tôm
            { "Bún đậu thịt", "Bun Dau with Boiled Pork" },
            { "Bún đậu nem chua", "Bun Dau with Fried Fermented Pork" },
            { "Bún đậu chả cốm", "Bun Dau with Green Rice Pork Patty" },
            { "Bún đậu chay", "Vegetarian Bun Dau" },
            { "Bún đậu 45 (Đậu, thịt, cốm, nem)", "Bun Dau 45 (Tofu, Pork, Green Rice Patty, Nem)" },
            { "Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)", "Bun Dau 49 (Tofu, Pork, Spring Roll, Sausage, Patty)" },
            { "Bún đậu đầy đủ", "Full Combo Bun Dau" },
            { "Bún đậu thập cẩm", "Mixed Combo Bun Dau" },

            // Tràng Đặc Biệt
            { "Tràng 1 (1 người ăn)", "Special Platter 1 (For 1)" },
            { "Tràng 2 (2 người ăn)", "Special Platter 2 (For 2)" },
            { "Tràng 3-4 (Combo gia đình)", "Family Platter (For 3–4)" },

            // Nước Uống
            { "Nước sấu", "Dracontomelon Juice" },
            { "Nước mơ", "Salted Apricot Juice" },
            { "Trà chanh", "Lemon Iced Tea" },
            { "Trà tắc", "Kumquat Iced Tea" },
            { "Nước ngọt", "Soft Drink" },
            { "Bia Sài Gòn", "Saigon Beer" },
            { "Nước suối", "Bottled Water" },
            { "Trà đá", "Iced Tea" },

            // Topping / Món thêm
            { "Chả ốc", "Snail Patty" },
            { "Thịt luộc thêm", "Extra Boiled Pork" },
            { "Thịt luộc", "Boiled Pork" },
            { "Bún thêm", "Extra Vermicelli" },
            { "Đậu hũ thêm", "Extra Fried Tofu" },
            { "Đậu hũ chiên", "Fried Tofu" },
            { "Bánh tráng", "Rice Paper" },
            { "Rau sống thêm", "Extra Fresh Herbs" },
            { "Rau sống", "Fresh Herbs" },
            { "Chả cốm", "Green Rice Pork Patty" },
            { "Chả ram", "Crispy Spring Rolls" },
            { "Nem chua", "Fried Fermented Pork" },
            { "Nem chua rán", "Fried Fermented Pork" },
            { "Dồi sụn rán", "Fried Cartilage Sausage" },
            { "Dồi sụn", "Cartilage Sausage" },
            { "Lòng rán", "Fried Pork Intestines" },
            { "Chả cua", "Crab Patty" },
            { "Mắm tôm thêm", "Extra Shrimp Paste" }
        };

        /// <summary>Mã ngôn ngữ hiện tại: "vi" hoặc "en".</summary>
        public static string HienTai
        {
            get
            {
                var ctx = HttpContext.Current;
                if (ctx == null) return "vi";

                var itemLang = ctx.Items[ItemKey] as string;
                if (!string.IsNullOrEmpty(itemLang))
                    return ChuanHoa(itemLang);

                if (ctx.Session != null)
                {
                    var sessLang = ctx.Session[SessionKey] as string;
                    if (!string.IsNullOrEmpty(sessLang))
                        return ChuanHoa(sessLang);
                }

                var cookie = ctx.Request?.Cookies[CookieName];
                if (cookie != null && !string.IsNullOrEmpty(cookie.Value))
                    return ChuanHoa(cookie.Value);

                return "vi";
            }
        }

        public static bool LaTiengAnh => string.Equals(HienTai, "en", StringComparison.OrdinalIgnoreCase);

        public static string HtmlLang => LaTiengAnh ? "en" : "vi";

        public static string ChuanHoa(string lang)
        {
            return string.Equals(lang?.Trim(), "en", StringComparison.OrdinalIgnoreCase) ? "en" : "vi";
        }

        public static void DatNgonNgu(string lang)
        {
            var ctx = HttpContext.Current;
            if (ctx == null) return;

            string normalized = ChuanHoa(lang);
            ctx.Items[ItemKey] = normalized;

            if (ctx.Session != null)
                ctx.Session[SessionKey] = normalized;

            if (ctx.Response != null)
            {
                var cookie = new HttpCookie(CookieName, normalized)
                {
                    Expires = DateTime.Now.AddDays(30),
                    Path = "/",
                    HttpOnly = true,
                    SameSite = SameSiteMode.Lax
                };
                ctx.Response.Cookies.Set(cookie);
            }
        }

        /// <summary>Trả về chuỗi theo ngôn ngữ hiện tại của khách hàng.</summary>
        public static string T(string vi, string en)
        {
            return LaTiengAnh ? en : vi;
        }

        public static string SoMon(int count)
        {
            if (!LaTiengAnh) return count + " món";
            return count == 1 ? "1 item" : count + " items";
        }

        public static string SoPhan(int count)
        {
            if (!LaTiengAnh) return count + " phần";
            return count == 1 ? "1 item" : count + " items";
        }

        public static string DichDanhMuc(object tenDanhMucObj)
        {
            string ten = tenDanhMucObj == null ? "" : tenDanhMucObj.ToString().Trim();
            if (!LaTiengAnh || string.IsNullOrEmpty(ten)) return ten;

            string en;
            if (DanhMucEn.TryGetValue(ten, out en)) return en;
            return ten;
        }

        public static string DichMon(object tenMonObj)
        {
            string ten = tenMonObj == null ? "" : tenMonObj.ToString().Trim();
            if (!LaTiengAnh || string.IsNullOrEmpty(ten)) return ten;

            string en;
            if (MonAnEn.TryGetValue(ten, out en)) return en;
            return ten;
        }

        public static string DichToppingText(string toppingText)
        {
            if (!LaTiengAnh || string.IsNullOrWhiteSpace(toppingText)) return toppingText ?? "";
            string raw = toppingText.Trim();
            bool hasPlus = raw.StartsWith("+");
            string body = hasPlus ? raw.Substring(1).Trim() : raw;
            var parts = body.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(p => DichMon(p.Trim()));
            return (hasPlus ? "+ " : "") + string.Join(", ", parts);
        }

        public static string DichBan(string tenBan)
        {
            if (!LaTiengAnh || string.IsNullOrWhiteSpace(tenBan)) return tenBan ?? "";
            return Regex.Replace(tenBan.Trim(), @"^Bàn\b", "Table", RegexOptions.IgnoreCase);
        }

        public static string DichKhuVuc(string khuVuc)
        {
            if (!LaTiengAnh || string.IsNullOrWhiteSpace(khuVuc)) return khuVuc ?? "";
            string s = khuVuc.Trim();
            s = Regex.Replace(s, @"\bTầng\b", "Floor", RegexOptions.IgnoreCase);
            s = Regex.Replace(s, @"\bTrong nhà\b", "Indoor", RegexOptions.IgnoreCase);
            s = Regex.Replace(s, @"\bNgoài trời\b", "Outdoor", RegexOptions.IgnoreCase);
            s = Regex.Replace(s, @"\bMáy lạnh\b", "Air-conditioned", RegexOptions.IgnoreCase);
            s = Regex.Replace(s, @"\bSân vườn\b", "Garden", RegexOptions.IgnoreCase);
            s = Regex.Replace(s, @"\bPhòng VIP\b", "VIP Room", RegexOptions.IgnoreCase);
            return s;
        }

        public static string DichLoiQR(string loi)
        {
            if (!LaTiengAnh || string.IsNullOrWhiteSpace(loi)) return loi ?? "";
            if (loi.IndexOf("không hợp lệ", StringComparison.OrdinalIgnoreCase) >= 0)
                return "Invalid table QR code.";
            if (loi.IndexOf("không tồn tại", StringComparison.OrdinalIgnoreCase) >= 0 ||
                loi.IndexOf("không tìm thấy", StringComparison.OrdinalIgnoreCase) >= 0)
                return "Table not found or no longer active.";
            return "Unable to verify the table QR code.";
        }
    }
}

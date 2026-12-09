using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using BunDauQR.KH;

namespace BunDauQR
{
    // ===================== MODELS CHO TRANG AI GỢI Ý =====================

    [Serializable]
    public class AICriteria
    {
        public string DinersKey = "2";          // "1" | "2" | "3-4" | "5+"
        public string Taste = "bestseller";     // bestseller | full | save | party | chay
        public int BudgetPerPerson = 75000;     // 45000..150000 (>=150000 = Thoải mái)
        public bool KhongMamTom = false;
        public bool KhongNoiTang = false;
        public bool ItCay = false;
        public bool KemNuoc = true;

        public int Diners
        {
            get
            {
                switch (DinersKey)
                {
                    case "1": return 1;
                    case "3-4": return 4;
                    case "5+": return 6;
                    default: return 2;
                }
            }
        }

        public string DinersLabel(bool isEn)
        {
            switch (DinersKey)
            {
                case "1": return isEn ? "1 Diner" : "1 Người";
                case "3-4": return isEn ? "3–4 Diners" : "3 - 4 Người";
                case "5+": return isEn ? "Group 5+" : "Nhóm 5+ Người";
                default: return isEn ? "2 Diners" : "2 Người";
            }
        }

        public string TasteLabel(bool isEn)
        {
            switch (Taste)
            {
                case "full": return isEn ? "Hearty & Toppings" : "Ăn no, nhiều topping";
                case "save": return isEn ? "Budget / Quick Lunch" : "Tiết kiệm / Ăn nhanh";
                case "party": return isEn ? "Drinks & Sharing" : "Nhậu nhẹ cùng bạn bè";
                case "chay": return isEn ? "Vegetarian / Light" : "Ăn chay / Thanh đạm";
                default: return isEn ? "House Best-Sellers" : "Chuẩn vị quán (Best-seller)";
            }
        }

        public bool Unlimited => BudgetPerPerson >= 150000;

        public decimal TotalBudget => Unlimited ? decimal.MaxValue : (decimal)BudgetPerPerson * Diners;

        public string OptsString
        {
            get
            {
                var l = new List<string>();
                if (KhongMamTom) l.Add("nomamtom");
                if (KhongNoiTang) l.Add("nooffal");
                if (ItCay) l.Add("lessspicy");
                if (KemNuoc) l.Add("drink");
                return string.Join(",", l);
            }
        }

        public string GhiChuBep(bool isEn)
        {
            var notes = new List<string>();
            if (KhongMamTom)
                notes.Add(isEn ? "No shrimp paste (fish/soy sauce)" : "Không mắm tôm (đổi nước mắm/tương)");
            if (KhongNoiTang)
                notes.Add(isEn ? "No offal/sausage" : "Không lòng & dồi sụn");
            if (ItCay)
                notes.Add(isEn ? "Less spicy, chili on side" : "Ít cay, để ớt riêng");
            return string.Join(", ", notes);
        }

        public static AICriteria Parse(string dinersKey, string taste, string budget, string opts)
        {
            var c = new AICriteria();
            if (dinersKey == "1" || dinersKey == "2" || dinersKey == "3-4" || dinersKey == "5+")
                c.DinersKey = dinersKey;
            if (taste == "bestseller" || taste == "full" || taste == "save" || taste == "party" || taste == "chay")
                c.Taste = taste;

            int b;
            if (int.TryParse(budget, out b))
            {
                b = Math.Max(45000, Math.Min(150000, b));
                c.BudgetPerPerson = (int)(Math.Round(b / 5000.0) * 5000);
            }

            var set = new HashSet<string>((opts ?? "").Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries));
            c.KhongMamTom = set.Contains("nomamtom");
            c.KhongNoiTang = set.Contains("nooffal");
            c.ItCay = set.Contains("lessspicy");
            c.KemNuoc = set.Contains("drink");
            return c;
        }
    }

    [Serializable]
    public class AILineState
    {
        public int MaMon { get; set; }
        public int Qty { get; set; }
    }

    public class AILine
    {
        public MonAnInfo Mon { get; set; }
        public int Qty { get; set; }
        public bool IsDrink { get; set; }
        public bool IsTopping { get; set; }
        public bool IsBestSeller { get; set; }
        public int SoldCount { get; set; }
        public int Serves { get; set; }
        public string Note { get; set; }
        public string Reason { get; set; }
        public string Tag1 { get; set; }
        public string Tag2 { get; set; }

        public decimal UnitPrice => Mon.Gia;
        public decimal LineTotal => UnitPrice * Qty;
        public string TenMon => Mon.TenMon;
        public string HinhUrl => XuLy.UrlAnh(Mon.HinhAnh, Mon.TenMon);
        public string UnitText => XuLy.Vnd(UnitPrice) + " × " + Qty;
        public string LineTotalText => XuLy.Vnd(LineTotal);
    }

    public class AIAlt
    {
        public int OldMaMon { get; set; }
        public int NewMaMon { get; set; }
        public string OldName { get; set; }
        public string TenMon { get; set; }
        public string HinhUrl { get; set; }
        public decimal Diff { get; set; }
        public string DiffText { get; set; }
        public string Arg => OldMaMon + ":" + NewMaMon;
    }

    public class AIResult
    {
        public int PackageIndex;
        public string PackageBadge = "";
        public string PackageSubtitle = "";
        public List<AILine> Lines = new List<AILine>();
        public List<AIAlt> Alts = new List<AIAlt>();
        public decimal Total;
        public bool OverBudget;
        public int MatchPct;
        public string Title = "";
        public string Summary = "";
        public string BudgetTitle = "";
        public string BudgetNote = "";
        public string Warning = "";
        public int Diners;
        public int TongPhan => Lines.Sum(l => l.Qty);
    }

    // ===================== BỘ MÁY GỢI Ý BÚN ĐẬU THỰC TẾ =====================
    public static class AIGoiY
    {
        const int KMain = 0, KDrink = 1, KTopping = 2;

        public static string Norm(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            string d = s.Normalize(NormalizationForm.FormD);
            var sb = new StringBuilder();
            foreach (char c in d)
            {
                if (CharUnicodeInfo.GetUnicodeCategory(c) == UnicodeCategory.NonSpacingMark) continue;
                if (c == 'đ' || c == 'Đ') { sb.Append('d'); continue; }
                sb.Append(char.IsLetterOrDigit(c) ? char.ToLowerInvariant(c) : ' ');
            }
            return Regex.Replace(sb.ToString(), @"\s+", " ").Trim();
        }

        static bool Tok(string n, string word) => (" " + n + " ").Contains(" " + word + " ");

        /// <summary>Đọc số lượt gọi món trong 30 ngày gần nhất từ CSDL để xác định Best-seller thật.</summary>
        public static Dictionary<int, int> LayBanChay30Ngay()
        {
            var map = new Dictionary<int, int>();
            try
            {
                using (var cn = XuLy.MoKetNoi())
                using (var cmd = new SqlCommand(@"
                    SELECT c.MaMon, SUM(c.SoLuong) AS TongBan
                    FROM dbo.ChiTietDonHang c
                    INNER JOIN dbo.DonHang d ON d.MaDonHang = c.MaDonHang
                    WHERE c.TrangThai <> N'DaHuy' AND d.TrangThai <> N'DaHuy'
                      AND d.ThoiGianTao >= DATEADD(DAY, -30, CURRENT_TIMESTAMP)
                    GROUP BY c.MaMon", cn))
                using (var rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                        map[rd.GetInt32(0)] = rd.GetInt32(1);
                }
            }
            catch { }
            return map;
        }

        static int KindOf(MonAnInfo m)
        {
            string c = Norm(m.TenDanhMuc);
            if (m.LaTopping || c.Contains("topping") || c.Contains("mon them")) return KTopping;
            if (c.Contains("nuoc uong") || c.Contains("do uong") || c.Contains("thuc uong")) return KDrink;
            return KMain;
        }

        static int Serves(MonAnInfo m)
        {
            string n = Norm(m.TenMon);
            Match mt = Regex.Match(n, @"(\d+)(?:\s+(\d+))?\s+nguoi");
            if (!mt.Success) mt = Regex.Match(n, @"trang\s+(\d+)(?:\s+(\d+))?");
            if (!mt.Success) return 1;
            int a = int.Parse(mt.Groups[1].Value), b = 0;
            if (mt.Groups[2].Success) int.TryParse(mt.Groups[2].Value, out b);
            return Math.Max(1, Math.Min(10, Math.Max(a, b)));
        }

        static bool IsVeg(MonAnInfo m)
        {
            string n = Norm(m.TenMon);
            return Tok(n, "chay") || n.Contains("dau hu") || n.Contains("rau song") || n.Contains("bun them") || n.Contains("banh trang");
        }

        static bool HasOffal(MonAnInfo m)
        {
            string n = Norm(m.TenMon);
            return n.Contains("long") || n.Contains("doi sun") || n.Contains("doi ") || Tok(n, "49") || Tok(n, "trang");
        }

        static bool IsAlcohol(MonAnInfo m)
        {
            string n = Norm(m.TenMon);
            return Tok(n, "bia") || Tok(n, "ruou") || Tok(n, "beer");
        }

        static double SalesBoost(int maMon, Dictionary<int, int> sales)
        {
            if (sales == null) return 0;
            int count;
            if (!sales.TryGetValue(maMon, out count) || count <= 0) return 0;
            return Math.Min(3.5, Math.Log(1 + count, 2) * 0.85);
        }

        static double MainScore(MonAnInfo m, AICriteria c, Dictionary<int, int> sales)
        {
            string n = Norm(m.TenMon);
            bool chay = Tok(n, "chay");
            bool trang = Tok(n, "trang");
            bool c49 = Tok(n, "49"), c45 = Tok(n, "45");
            bool com = n.Contains("com"), nem = n.Contains("nem"), thit = Tok(n, "thit");

            if (c.Taste == "chay") return chay ? 10 : double.NegativeInfinity;
            if (c.KhongNoiTang && HasOffal(m)) return double.NegativeInfinity;

            double s = 2.0 + SalesBoost(m.MaMon, sales);
            switch (c.Taste)
            {
                case "save":
                    if (chay) s += 1.5;
                    if (thit || com || nem) s += 3.0;
                    if (m.Gia <= 35000) s += 2.5;
                    if (trang) s -= 1.0;
                    break;
                case "full":
                    if (trang) s += 4.0;
                    if (c49) s += 3.5;
                    if (c45) s += 2.8;
                    if (chay) s -= 4.0;
                    break;
                case "party":
                    if (trang) s += 4.5;
                    if (c49) s += 3.0;
                    if (chay) s -= 5.0;
                    break;
                default: // bestseller
                    if (c45 || c49) s += 2.5;
                    if (trang && c.Diners >= 2) s += 2.8;
                    if (thit || com) s += 2.0;
                    if (chay) s -= 3.0;
                    break;
            }
            return s;
        }

        static double ToppingScore(MonAnInfo m, AICriteria c, Dictionary<int, int> sales)
        {
            string n = Norm(m.TenMon);
            if (c.Taste == "chay")
            {
                if (n.Contains("dau hu") || n.Contains("rau song") || n.Contains("bun them") || n.Contains("banh trang"))
                    return 4.0 + SalesBoost(m.MaMon, sales);
                return double.NegativeInfinity;
            }
            if (c.KhongNoiTang && (n.Contains("long") || n.Contains("doi")))
                return double.NegativeInfinity;

            double s = 2.0 + SalesBoost(m.MaMon, sales);
            if (c.Taste == "party")
            {
                if (n.Contains("cha oc") || n.Contains("doi sun") || n.Contains("long ran") || n.Contains("cha cua") || n.Contains("nem chua"))
                    s += 3.5;
            }
            else
            {
                if (n.Contains("cha com") || n.Contains("cha oc") || n.Contains("nem chua") || n.Contains("cha ram") || n.Contains("cha cua"))
                    s += 3.0;
                if (n.Contains("bun them") || n.Contains("banh trang") || n.Contains("rau song"))
                    s -= 1.0;
            }
            return s;
        }

        static double DrinkScore(MonAnInfo m, AICriteria c, Dictionary<int, int> sales)
        {
            string n = Norm(m.TenMon);
            bool bia = IsAlcohol(m);
            if (c.Taste == "chay" && bia) return double.NegativeInfinity;

            double s = 2.0 + SalesBoost(m.MaMon, sales);
            if (c.Taste == "party")
            {
                if (bia) s += 5.0;
                if (n.Contains("sau") || n.Contains("tac")) s += 1.5;
            }
            else if (c.Taste == "save")
            {
                if (n.Contains("chanh") || n.Contains("tac")) s += 3.5;
                if (bia) s -= 3.0;
            }
            else
            {
                if (n.Contains("sau") || n.Contains("mo") || n.Contains("tac") || n.Contains("chanh")) s += 3.0;
                if (bia) s -= 2.5;
            }
            return s;
        }

        public static int DefaultPackageIndex(AICriteria c)
        {
            if (c.Taste == "save") return 0;
            if (c.Taste == "full" || c.Taste == "party") return 2;
            return 1;
        }

        /// <summary>Tạo 3 gói combo: [0] Tiết kiệm, [1] Chuẩn quán (Khuyên dùng), [2] Đầy đặn + Topping.</summary>
        public static List<List<AILineState>> RecommendAll(AICriteria c, List<MonAnInfo> menu, Dictionary<int, int> sales)
        {
            var avail = menu.Where(m => !m.HetMon).ToList();
            var mains = avail.Where(m => KindOf(m) == KMain && !double.IsInfinity(MainScore(m, c, sales))).ToList();
            if (mains.Count == 0)
                mains = avail.Where(m => KindOf(m) == KMain).ToList();

            var toppings = avail.Where(m => KindOf(m) == KTopping && !double.IsInfinity(ToppingScore(m, c, sales))).ToList();
            var drinks = avail.Where(m => KindOf(m) == KDrink && !double.IsInfinity(DrinkScore(m, c, sales))).ToList();

            var pkg0 = BuildPackage(c, mains, toppings, drinks, sales, 0);
            var pkg1 = BuildPackage(c, mains, toppings, drinks, sales, 1);
            var pkg2 = BuildPackage(c, mains, toppings, drinks, sales, 2);
            return new List<List<AILineState>> { pkg0, pkg1, pkg2 };
        }

        static List<AILineState> BuildPackage(AICriteria c, List<MonAnInfo> mains, List<MonAnInfo> toppings,
            List<MonAnInfo> drinks, Dictionary<int, int> sales, int pkgIndex)
        {
            var result = new List<AILineState>();
            if (mains.Count == 0) return result;

            int need = c.Diners;
            decimal spent = 0;

            // 1. Chọn món chính đủ số người
            var orderedMains = pkgIndex == 0
                ? mains.OrderBy(m => m.Gia / Serves(m)).ThenByDescending(m => MainScore(m, c, sales)).ToList()
                : pkgIndex == 2
                    ? mains.OrderByDescending(m => Serves(m) > 1 && c.Diners >= 2 ? 1 : 0)
                           .ThenByDescending(m => MainScore(m, c, sales))
                           .ThenByDescending(m => m.Gia).ToList()
                    : mains.OrderByDescending(m => MainScore(m, c, sales))
                           .ThenBy(m => Math.Abs((double)m.Gia / Serves(m) - Math.Min(c.BudgetPerPerson * 0.72, 60000))).ToList();

            int covered = 0;
            while (covered < need)
            {
                int rem = need - covered;
                MonAnInfo pick = orderedMains.FirstOrDefault(m => Serves(m) <= rem && Serves(m) > 1);
                if (pick == null)
                    pick = orderedMains.FirstOrDefault(m => Serves(m) == 1) ?? orderedMains[0];

                // Tránh lặp 1 món duy nhất ở gói Chuẩn/Đầy đặn nếu đi >=2 người và có nhiều món lẻ
                if (pkgIndex >= 1 && Serves(pick) == 1 && result.Any(x => x.MaMon == pick.MaMon))
                {
                    var alt = orderedMains.FirstOrDefault(m => Serves(m) == 1 && !result.Any(x => x.MaMon == m.MaMon));
                    if (alt != null) pick = alt;
                }

                AddQty(result, pick.MaMon, 1);
                covered += Serves(pick);
                spent += pick.Gia;
            }

            // 2. Gói Đầy Đặn (pkgIndex == 2) hoặc phong cách "full"/"party" ở gói Chuẩn: phối thêm Topping bán riêng!
            int topSlots = pkgIndex == 2 ? (c.Diners >= 3 ? 2 : 1)
                         : (pkgIndex == 1 && (c.Taste == "full" || c.Taste == "party") ? 1 : 0);

            if (topSlots > 0 && toppings.Count > 0)
            {
                var rankedTop = toppings
                    .OrderByDescending(t => ToppingScore(t, c, sales))
                    .ThenBy(t => t.Gia)
                    .ToList();

                int addedTop = 0;
                foreach (var tp in rankedTop)
                {
                    if (addedTop >= topSlots) break;
                    if (!c.Unlimited && pkgIndex < 2 && spent + tp.Gia > c.TotalBudget) continue;
                    AddQty(result, tp.MaMon, 1);
                    spent += tp.Gia;
                    addedTop++;
                }
            }

            // 3. Đồ uống (nếu khách chọn Kèm đồ uống)
            if (c.KemNuoc && drinks.Count > 0)
            {
                var rankedDrinks = pkgIndex == 0
                    ? drinks.OrderBy(d => d.Gia).ThenByDescending(d => DrinkScore(d, c, sales)).ToList()
                    : drinks.OrderByDescending(d => DrinkScore(d, c, sales)).ThenBy(d => d.Gia).ToList();

                MonAnInfo drink1 = rankedDrinks[0];
                if (c.Diners >= 2 && pkgIndex >= 1 && rankedDrinks.Count > 1 && c.Taste != "party")
                {
                    int half = c.Diners / 2;
                    AddQty(result, drink1.MaMon, c.Diners - half);
                    AddQty(result, rankedDrinks[1].MaMon, half);
                }
                else
                {
                    AddQty(result, drink1.MaMon, c.Diners);
                }
            }

            return result;
        }

        static void AddQty(List<AILineState> list, int maMon, int qty)
        {
            var ex = list.FirstOrDefault(x => x.MaMon == maMon);
            if (ex != null) ex.Qty += qty;
            else list.Add(new AILineState { MaMon = maMon, Qty = qty });
        }

        public static void Swap(List<AILineState> state, int oldId, int newId)
        {
            if (state == null || oldId == newId) return;
            var cur = state.FirstOrDefault(x => x.MaMon == oldId);
            if (cur == null) return;
            cur.Qty -= 1;
            if (cur.Qty <= 0) state.Remove(cur);
            AddQty(state, newId, 1);
        }

        public static AIResult BuildView(List<AILineState> state, AICriteria c, List<MonAnInfo> menu,
            Dictionary<int, int> sales, int pkgIndex, bool isEn)
        {
            var r = new AIResult
            {
                PackageIndex = pkgIndex,
                Diners = c.Diners
            };

            if (pkgIndex == 0)
            {
                r.PackageBadge = isEn ? "Budget Saver" : "Gói Tiết Kiệm";
                r.PackageSubtitle = isEn ? "Smart price, still filling" : "Giá mềm nhất, vừa đủ no";
            }
            else if (pkgIndex == 2)
            {
                r.PackageBadge = isEn ? "Feast + Toppings" : "Gói Đầy Đặn + Topping";
                r.PackageSubtitle = isEn ? "Includes signature add-on plates" : "Kèm đĩa topping đặc sản gọi thêm";
            }
            else
            {
                r.PackageBadge = isEn ? "House Pick · Recommended" : "Chuẩn Quán · Khuyên Dùng";
                r.PackageSubtitle = isEn ? "Balanced & best-seller favorites" : "Cân bằng nhất & ưu tiên món bán chạy";
            }

            if (state == null || menu == null) return r;

            int topThreshold = (sales != null && sales.Count > 0)
                ? sales.Values.OrderByDescending(v => v).Take(5).LastOrDefault()
                : int.MaxValue;

            string kitchenNote = c.GhiChuBep(isEn);
            var byId = menu.Where(m => !m.HetMon).ToDictionary(m => m.MaMon);

            foreach (var st in state)
            {
                MonAnInfo mon;
                if (!byId.TryGetValue(st.MaMon, out mon) || st.Qty <= 0) continue;

                int kind = KindOf(mon);
                int sold = (sales != null && sales.ContainsKey(mon.MaMon)) ? sales[mon.MaMon] : 0;
                bool isBest = sold > 0 && sold >= topThreshold;
                int serves = kind == KMain ? Serves(mon) : 0;

                string tag1 = kind == KDrink
                    ? (isEn ? "Refreshing drink" : "Đồ uống giải nhiệt")
                    : kind == KTopping
                        ? (isEn ? "Signature topping" : "Topping gọi thêm")
                        : (serves > 1
                            ? (isEn ? ("Platter for " + serves) : ("Tràng cho " + serves + " người"))
                            : (isEn ? "Main dish" : "Món chính"));

                string tag2 = isBest
                    ? (isEn ? ("🔥 Best-seller (" + sold + " ordered)") : ("🔥 Bán chạy (" + sold + " lượt gọi)"))
                    : (isEn ? NgonNguKH.DichDanhMuc(mon.TenDanhMuc) : mon.TenDanhMuc);

                r.Lines.Add(new AILine
                {
                    Mon = mon,
                    Qty = st.Qty,
                    IsDrink = kind == KDrink,
                    IsTopping = kind == KTopping,
                    IsBestSeller = isBest,
                    SoldCount = sold,
                    Serves = serves,
                    Note = kind == KMain ? kitchenNote : "",
                    Tag1 = tag1,
                    Tag2 = tag2,
                    Reason = BuildReason(mon, kind, serves, isBest, sold, c, isEn)
                });
            }

            r.Total = r.Lines.Sum(l => l.LineTotal);
            r.OverBudget = !c.Unlimited && r.Total > c.TotalBudget;

            // Tính % độ phù hợp thực tế
            int pct = 86;
            if (pkgIndex == DefaultPackageIndex(c)) pct += 8;
            if (r.Lines.Any(l => l.IsBestSeller)) pct += 3;
            if (!r.OverBudget) pct += 2;
            else pct -= Math.Min(18, (int)Math.Ceiling((double)(r.Total - c.TotalBudget) / 15000.0) * 3);
            r.MatchPct = Math.Max(62, Math.Min(99, pct));

            r.Title = isEn
                ? (r.PackageBadge + " for " + c.DinersLabel(true))
                : (r.PackageBadge + " cho " + c.DinersLabel(false));

            int mainCount = r.Lines.Where(l => !l.IsDrink && !l.IsTopping).Sum(l => l.Qty);
            int topCount = r.Lines.Where(l => l.IsTopping).Sum(l => l.Qty);
            int drinkCount = r.Lines.Where(l => l.IsDrink).Sum(l => l.Qty);

            r.Summary = isEn
                ? string.Format("{0} main(s){1}{2} • Styled for {3}.",
                    mainCount,
                    topCount > 0 ? (", " + topCount + " extra topping plate(s)") : "",
                    drinkCount > 0 ? (", " + drinkCount + " drink(s)") : "",
                    c.TasteLabel(true))
                : string.Format("Gồm {0} phần món chính{1}{2} • Thiết kế theo kiểu \"{3}\".",
                    mainCount,
                    topCount > 0 ? (", " + topCount + " đĩa topping thêm") : "",
                    drinkCount > 0 ? (", " + drinkCount + " ly nước") : "",
                    c.TasteLabel(false));

            if (c.Unlimited)
            {
                r.BudgetTitle = isEn ? "Flexible budget" : "Ngân sách thoải mái";
                r.BudgetNote = isEn
                    ? "Prioritizing signature platters, extra toppings, and top-ordered dishes."
                    : "Ưu tiên mẹt/tràng đầy đặn, topping đặc sản và các món bán chạy nhất.";
            }
            else if (!r.OverBudget)
            {
                decimal save = c.TotalBudget - r.Total;
                r.BudgetTitle = isEn ? "Within your budget" : "Vừa khít ngân sách";
                r.BudgetNote = isEn
                    ? ("Saves " + XuLy.Vnd(save) + " vs. your " + XuLy.Vnd(c.TotalBudget) + " target.")
                    : ("Tiết kiệm " + XuLy.Vnd(save) + " so với mức dự kiến " + XuLy.Vnd(c.TotalBudget) + ".");
            }
            else
            {
                decimal over = r.Total - c.TotalBudget;
                r.BudgetTitle = isEn ? "Slightly above budget" : "Nhỉnh hơn ngân sách dự kiến";
                r.BudgetNote = isEn
                    ? ("Over by " + XuLy.Vnd(over) + " — switch to Budget Saver tab or swap an item below.")
                    : ("Vượt " + XuLy.Vnd(over) + " — bạn có thể chuyển sang Gói Tiết Kiệm hoặc đổi món bên dưới.");
            }

            if (c.KhongMamTom || c.KhongNoiTang || c.ItCay)
            {
                r.Warning = isEn
                    ? ("Auto kitchen note attached: " + kitchenNote + ".")
                    : ("Tự động gắn ghi chú bếp khi thêm giỏ: " + kitchenNote + ".");
            }

            // Gợi ý đổi món tương đương
            BuildAlts(r, c, menu, sales, isEn);
            return r;
        }

        static string BuildReason(MonAnInfo mon, int kind, int serves, bool isBest, int sold, AICriteria c, bool isEn)
        {
            if (kind == KDrink)
            {
                if (IsAlcohol(mon))
                    return isEn ? "Great pairing with crispy fried toppings for a casual hangout." : "Rất hợp khi dùng kèm lòng rán, dồi sụn và chả ốc cho buổi tụ tập.";
                return isEn ? "Light sweet-and-sour drink that balances rich fried tofu and shrimp paste." : "Vị chua ngọt thanh mát giúp giải ngấy cực tốt khi ăn bún đậu chiên giòn.";
            }
            if (kind == KTopping)
            {
                if (isBest)
                    return isEn
                        ? ("Top-ordered add-on (" + sold + " orders in 30 days) — elevates the whole table.")
                        : ("Topping được gọi thêm nhiều nhất (" + sold + " lượt trong 30 ngày) — giúp bữa ăn đầy đặn hơn hẳn.");
                return isEn
                    ? "Signature crispy side dish that's easy to share across the table."
                    : "Đĩa topping đặc sản dễ chia sẻ cho cả bàn, ăn nóng giòn rất cuốn.";
            }
            if (isBest)
                return isEn
                    ? ("House favorite with " + sold + " orders in the past 30 days" + (serves > 1 ? (", sized for " + serves + " diners.") : "."))
                    : ("Món bán chạy của quán với " + sold + " lượt gọi trong 30 ngày qua" + (serves > 1 ? (", khẩu phần chuẩn cho " + serves + " người.") : "."));

            if (c.Taste == "chay")
                return isEn ? "100% meat-free with crispy golden tofu, fresh herbs, and soy sauce." : "Hoàn toàn thanh đạm với đậu hũ chiên nóng giòn, bún tươi và rau sống sạch.";
            if (c.KhongNoiTang)
                return isEn ? "Selected with zero offal or sausage, keeping all the classic flavors." : "Đã lọc sạch không có lòng/dồi sụn theo đúng yêu cầu của bạn.";
            return serves > 1
                ? (isEn ? ("Value sharing platter sized neatly for " + serves + " people.") : ("Mẹt tràng chia sẻ tiết kiệm hơn gọi lẻ, đầy đủ món cho " + serves + " người."))
                : (isEn ? "Well-balanced Bun Dau portion matching your selected flavor and budget." : "Phần bún đậu cân đối đúng khẩu vị và mức ngân sách bạn đã chọn.");
        }

        static void BuildAlts(AIResult r, AICriteria c, List<MonAnInfo> menu, Dictionary<int, int> sales, bool isEn)
        {
            var inIds = new HashSet<int>(r.Lines.Select(l => l.Mon.MaMon));
            var avail = menu.Where(m => !m.HetMon && !inIds.Contains(m.MaMon)).ToList();

            foreach (var line in r.Lines)
            {
                if (r.Alts.Count >= 4) break;
                int kind = KindOf(line.Mon);
                var cand = avail.Where(m =>
                {
                    if (KindOf(m) != kind) return false;
                    if (kind == KMain && Serves(m) != Serves(line.Mon)) return false;
                    if (c.Taste == "chay" && !IsVeg(m) && kind != KDrink) return false;
                    if (c.KhongNoiTang && HasOffal(m)) return false;
                    return true;
                })
                .OrderByDescending(m => kind == KMain ? MainScore(m, c, sales) : kind == KTopping ? ToppingScore(m, c, sales) : DrinkScore(m, c, sales))
                .FirstOrDefault();

                if (cand == null) continue;
                avail.Remove(cand);
                decimal diff = cand.Gia - line.Mon.Gia;
                string diffText = diff == 0
                    ? (isEn ? "Same price" : "Bằng giá")
                    : (isEn ? "Diff: " : "Chênh lệch: ") + (diff > 0 ? "+" : "-") + XuLy.Vnd(Math.Abs(diff));

                r.Alts.Add(new AIAlt
                {
                    OldMaMon = line.Mon.MaMon,
                    NewMaMon = cand.MaMon,
                    OldName = line.Mon.TenMon,
                    TenMon = cand.TenMon,
                    HinhUrl = XuLy.UrlAnh(cand.HinhAnh, cand.TenMon),
                    Diff = diff,
                    DiffText = diffText
                });
            }
        }
    }
}

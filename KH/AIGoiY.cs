using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;

namespace BunDauQR
{
    // ===================== MODELS CHO TRANG AI GỢI Ý =====================

    /// <summary>Tiêu chí khách chọn ở cột bên trái trang AI.aspx.</summary>
    [Serializable]
    public class AICriteria
    {
        public string DinersKey = "2";      // "1" | "2" | "3-4" | "5+"
        public string Taste = "cay";        // cay | thanh | dam | chay
        public int BudgetPerPerson = 100000;
        public bool KhongBotNgot = true;
        public bool KhongHanh = false;
        public bool NhieuRau = true;
        public bool KemNuoc = true;

        /// <summary>Số thực khách quy đổi để tính phần ăn.</summary>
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

        public string DinersLabel
        {
            get
            {
                switch (DinersKey)
                {
                    case "1": return "1 Người";
                    case "3-4": return "3 - 4 Người";
                    case "5+": return "Tiệc 5+ Người";
                    default: return "2 Người";
                }
            }
        }

        public string TasteLabel
        {
            get
            {
                switch (Taste)
                {
                    case "thanh": return "Thanh đạm";
                    case "dam": return "Nhiều đạm";
                    case "chay": return "Rau củ / Chay";
                    default: return "Đậm đà & Cay";
                }
            }
        }

        public bool Unlimited { get { return BudgetPerPerson >= 300000; } }

        public decimal TotalBudget
        {
            get { return Unlimited ? decimal.MaxValue : (decimal)BudgetPerPerson * Diners; }
        }

        /// <summary>Chuỗi lưu các ô tích: nomsg,noonion,herbs,drink</summary>
        public string OptsString
        {
            get
            {
                var l = new List<string>();
                if (KhongBotNgot) l.Add("nomsg");
                if (KhongHanh) l.Add("noonion");
                if (NhieuRau) l.Add("herbs");
                if (KemNuoc) l.Add("drink");
                return string.Join(",", l);
            }
        }

        public static AICriteria Parse(string dinersKey, string taste, string budget, string opts)
        {
            var c = new AICriteria();
            if (dinersKey == "1" || dinersKey == "2" || dinersKey == "3-4" || dinersKey == "5+") c.DinersKey = dinersKey;
            if (taste == "cay" || taste == "thanh" || taste == "dam" || taste == "chay") c.Taste = taste;

            int b;
            if (int.TryParse(budget, out b))
            {
                b = Math.Max(50000, Math.Min(300000, b));
                c.BudgetPerPerson = (int)(Math.Round(b / 25000.0) * 25000);
            }

            var set = new HashSet<string>((opts ?? "").Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries));
            c.KhongBotNgot = set.Contains("nomsg");
            c.KhongHanh = set.Contains("noonion");
            c.NhieuRau = set.Contains("herbs");
            c.KemNuoc = set.Contains("drink");
            return c;
        }
    }

    /// <summary>Một dòng của combo đang đề xuất (lưu trong Session).</summary>
    [Serializable]
    public class AILineState
    {
        public int MaMon { get; set; }
        public int Qty { get; set; }
    }

    /// <summary>Một dòng combo đã tính toán đầy đủ để hiển thị.</summary>
    public class AILine
    {
        public MonAnInfo Mon { get; set; }
        public int Qty { get; set; }
        public bool IsDrink { get; set; }
        public int Serves { get; set; }
        public string Note { get; set; }
        public string Reason { get; set; }
        public string Tag1 { get; set; }
        public string Tag2 { get; set; }

        public decimal UnitPrice { get { return Mon.Gia; } }
        public decimal LineTotal { get { return UnitPrice * Qty; } }

        public string TenMon { get { return Mon.TenMon; } }
        public string HinhUrl { get { return XuLy.UrlAnh(Mon.HinhAnh, Mon.TenMon); } }
        public string UnitText { get { return XuLy.Vnd(UnitPrice) + " × " + Qty; } }
        public string LineTotalText { get { return XuLy.Vnd(LineTotal); } }
    }

    /// <summary>Gợi ý đổi 1 món trong combo sang món khác tương đương.</summary>
    public class AIAlt
    {
        public int OldMaMon { get; set; }
        public int NewMaMon { get; set; }
        public string OldName { get; set; }
        public string TenMon { get; set; }
        public string HinhUrl { get; set; }
        public decimal Diff { get; set; }

        public string Arg { get { return OldMaMon + ":" + NewMaMon; } }

        public string DiffText
        {
            get
            {
                if (Diff == 0) return "Chênh lệch: 0đ";
                return "Chênh lệch: " + (Diff > 0 ? "+" : "-") + XuLy.Vnd(Math.Abs(Diff));
            }
        }
    }

    public class AIResult
    {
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
        public int TongPhan { get { return Lines.Sum(l => l.Qty); } }
    }

    // ===================== BỘ MÁY GỢI Ý =====================
    public static class AIGoiY
    {
        const int KMain = 0, KDrink = 1, KSkip = 2;

        // ---------- Tiện ích văn bản ----------
        /// <summary>Chữ thường, bỏ dấu tiếng Việt, ký tự lạ thành khoảng trắng.</summary>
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

        static bool Tok(string n, string word)
        {
            return (" " + n + " ").Contains(" " + word + " ");
        }

        // ---------- Phân loại món ----------
        static int KindOf(MonAnInfo m)
        {
            string c = Norm(m.TenDanhMuc);
            if (m.LaTopping || c.Contains("topping") || c.Contains("mon them")) return KSkip;
            if (c.Contains("nuoc uong") || c.Contains("do uong") || c.Contains("thuc uong")) return KDrink;
            return KMain;
        }

        /// <summary>Số người ăn của 1 phần: đọc từ tên món ("2 người ăn", "Tràng 3-4"), mặc định 1.</summary>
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

        static bool IsVeg(MonAnInfo m) { return Tok(Norm(m.TenMon), "chay"); }

        static bool IsAlcohol(MonAnInfo m)
        {
            string n = Norm(m.TenMon);
            return Tok(n, "bia") || Tok(n, "ruou") || Tok(n, "beer");
        }

        /// <summary>Nén điểm để món điểm quá cao không lấn át hoàn toàn các món còn lại.</summary>
        static double W(double s) { return Math.Log(1 + Math.Max(0, s)); }

        // ---------- Chấm điểm ----------
        static double MainScore(MonAnInfo m, string taste)
        {
            string n = Norm(m.TenMon), cat = Norm(m.TenDanhMuc);
            bool chay = Tok(n, "chay");
            bool nem = n.Contains("nem chua"), doi = n.Contains("doi sun"), ram = n.Contains("cha ram");
            bool com = n.Contains("com"), trang = n.Contains("trang"), thit = Tok(n, "thit");
            bool c45 = Tok(n, "45"), c49 = Tok(n, "49");
            double s = 1;

            switch (taste)
            {
                case "chay":
                    return chay ? 8 : double.NegativeInfinity;

                case "thanh":
                    if (chay) s += 4;
                    if (thit) s += 1;
                    if (Tok(n, "dau") && !c45 && !c49) s += 0.5;
                    if (nem || doi || ram || trang) s -= 1.5;
                    if (c45 || c49) s -= 1;
                    break;

                case "dam":   // Nhiều đạm
                    if (thit) s += 2.5;
                    if (c45) s += 3;
                    if (c49) s += 3.5;
                    if (trang) s += 3;
                    if (com) s += 1;
                    if (nem) s += 1;
                    if (doi) s += 1.5;
                    if (ram) s += 1;
                    if (chay) s -= 4;
                    break;

                default:      // Đậm đà & Cay
                    if (nem) s += 3;
                    if (doi) s += 3;
                    if (ram) s += 2.5;
                    if (com) s += 1.5;
                    if (trang) s += 3;
                    if (c49) s += 2;
                    if (c45) s += 1.5;
                    if (cat.Contains("mam tom")) s += 1.5;
                    if (chay) s -= 3;
                    break;
            }
            return s;
        }

        // Thứ tự điểm: cay, thanh, dam, chay
        static readonly Dictionary<string, double[]> DrinkTable = new Dictionary<string, double[]>
        {
            { "sau",   new[] { 2.0, 2.0, 1.0, 2.0 } },
            { "mo",    new[] { 1.5, 2.5, 1.0, 2.0 } },
            { "chanh", new[] { 1.5, 2.0, 1.0, 2.0 } },
            { "tac",   new[] { 2.0, 2.0, 1.5, 2.0 } },
            { "ngot",  new[] { 1.0, -0.5, 1.5, 0.5 } },
            { "bia",   new[] { 2.0, -2.0, 2.5, -1.0 } }
        };

        static double DrinkScore(MonAnInfo m, string taste)
        {
            string n = Norm(m.TenMon);
            int idx = taste == "thanh" ? 1 : taste == "dam" ? 2 : taste == "chay" ? 3 : 0;
            double s = 1;
            foreach (var kv in DrinkTable)
                if (Tok(n, kv.Key)) { s += kv.Value[idx]; break; }
            return s;
        }

        static double ScoreOf(MonAnInfo m, int kind, string taste)
        {
            return kind == KDrink ? DrinkScore(m, taste) : MainScore(m, taste);
        }

        // ---------- Tạo combo ----------
        /// <summary>Tìm combo tốt nhất theo tiêu chí; trả về danh sách (MaMon, SoLuong).</summary>
        public static List<AILineState> Recommend(AICriteria c, List<MonAnInfo> menu)
        {
            var result = new List<AILineState>();
            int n = c.Diners;
            decimal total = c.TotalBudget;
            bool unlimited = c.Unlimited;

            var mains = new List<MonAnInfo>();
            var drinks = new List<MonAnInfo>();
            foreach (var m in menu)
            {
                if (m.HetMon) continue;
                int k = KindOf(m);
                if (k == KMain && !double.IsNegativeInfinity(MainScore(m, c.Taste))) mains.Add(m);
                else if (k == KDrink && !IsAlcohol(m)) drinks.Add(m);   // không tự đề xuất đồ uống có cồn
            }
            if (mains.Count == 0) return result;
            var good = mains.Where(m => MainScore(m, c.Taste) > 0).ToList();
            if (good.Count > 0) mains = good;

            // 1. Đồ uống (nếu khách chọn kèm đồ uống)
            var drinkLines = new List<AILineState>();
            decimal drinkCost = 0;
            if (c.KemNuoc && drinks.Count > 0)
            {
                var pool = drinks;
                if (!unlimited)
                {
                    var okPrice = drinks.Where(d => d.Gia * n <= total * 0.3m).ToList();
                    if (okPrice.Count > 0) pool = okPrice;
                    else pool = new List<MonAnInfo> { drinks.OrderBy(d => d.Gia).First() };
                }
                var sorted = pool.OrderByDescending(d => DrinkScore(d, c.Taste)).ThenBy(d => d.Gia).ToList();
                var d1 = sorted[0];
                if (n <= 3 || sorted.Count == 1)
                    drinkLines.Add(new AILineState { MaMon = d1.MaMon, Qty = n });
                else
                {
                    int q1 = (n + 1) / 2;
                    drinkLines.Add(new AILineState { MaMon = d1.MaMon, Qty = q1 });
                    drinkLines.Add(new AILineState { MaMon = sorted[1].MaMon, Qty = n - q1 });
                }
                foreach (var dl in drinkLines)
                    drinkCost += menu.First(x => x.MaMon == dl.MaMon).Gia * dl.Qty;
            }

            // 2. Món chính: duyệt các tổ hợp, chọn tổ hợp điểm cao nhất trong ngân sách
            decimal mainBudget = unlimited ? decimal.MaxValue : Math.Max(0, total - drinkCost);
            decimal fillTarget = unlimited ? 150000m * n : mainBudget;

            // Giới hạn số món xét để duyệt nhanh: top theo điểm + món rẻ nhất của mỗi kích cỡ phần
            var cand = mains.OrderByDescending(m => MainScore(m, c.Taste)).Take(12).ToList();
            foreach (var g in mains.GroupBy(m => Serves(m)))
            {
                var cheapest = g.OrderBy(m => m.Gia).First();
                if (!cand.Contains(cheapest)) cand.Add(cheapest);
            }

            var pick = SearchMains(cand, c, n, mainBudget, fillTarget, false);
            if (pick == null)
                pick = SearchMains(cand, c, n, decimal.MaxValue, fillTarget, true);   // không đủ ngân sách => lấy combo rẻ nhất
            if (pick == null) return result;

            foreach (var kv in pick) result.Add(new AILineState { MaMon = cand[kv.Key].MaMon, Qty = kv.Value });
            result.AddRange(drinkLines);
            return result;
        }

        /// <summary>Duyệt tổ hợp món chính phủ đủ n phần (tối đa n+1). Trả về danh sách (chỉ số món, số lượng).</summary>
        static List<KeyValuePair<int, int>> SearchMains(List<MonAnInfo> cand, AICriteria crit, int n,
            decimal budget, decimal fillTarget, bool minCost)
        {
            int M = cand.Count;
            var serves = cand.Select(Serves).ToArray();
            var price = cand.Select(m => m.Gia).ToArray();
            var score = cand.Select(m => W(MainScore(m, crit.Taste))).ToArray();
            var counts = new int[M];
            int[] best = null;
            double bestScore = double.NegativeInfinity;
            decimal bestCost = decimal.MaxValue;

            Action<int, int, decimal> rec = null;
            rec = (start, covered, cost) =>
            {
                if (covered >= n)
                {
                    int units = 0, distinct = 0;
                    double sum = 0;
                    for (int i = 0; i < M; i++)
                        if (counts[i] > 0)
                        {
                            units += counts[i]; distinct++;
                            double w = 1;                       // gọi lặp cùng một món thì điểm giảm dần => ưu tiên đa dạng
                            for (int k = 0; k < counts[i]; k++) { sum += w * score[i]; w *= 0.8; }
                        }
                    double sc;
                    if (minCost) sc = -(double)cost;
                    else
                    {
                        double fill = fillTarget <= 0 ? 0 : Math.Min(1.0, (double)(cost / fillTarget));
                        sc = sum / units + 0.35 * Math.Min(3, distinct - 1) + 1.0 * fill - (covered > n ? 0.6 : 0);   // phạt nhẹ nếu dư phần
                    }
                    if (sc > bestScore + 1e-9 || (Math.Abs(sc - bestScore) <= 1e-9 && cost < bestCost))
                    {
                        bestScore = sc; bestCost = cost; best = (int[])counts.Clone();
                    }
                    return;
                }
                for (int i = start; i < M; i++)
                {
                    int nc = covered + serves[i];
                    if (nc > n + 1) continue;
                    decimal c2 = cost + price[i];
                    if (c2 > budget) continue;
                    counts[i]++;
                    rec(i, nc, c2);
                    counts[i]--;
                }
            };
            rec(0, 0, 0m);

            if (best == null) return null;
            var res = new List<KeyValuePair<int, int>>();
            for (int i = 0; i < M; i++)
                if (best[i] > 0) res.Add(new KeyValuePair<int, int>(i, best[i]));
            return res;
        }

        // ---------- Dựng dữ liệu hiển thị từ combo đã lưu ----------
        public static AIResult BuildView(List<AILineState> state, AICriteria c, List<MonAnInfo> menu)
        {
            var r = new AIResult { Diners = c.Diners };
            var byId = menu.ToDictionary(m => m.MaMon);
            bool missing = false;

            foreach (var st in state)
            {
                MonAnInfo m;
                if (!byId.TryGetValue(st.MaMon, out m) || m.HetMon || st.Qty < 1) { missing = true; continue; }
                int kind = KindOf(m);
                var line = new AILine
                {
                    Mon = m,
                    Qty = st.Qty,
                    IsDrink = kind == KDrink,
                    Serves = Serves(m)
                };

                // Ghi chú khẩu vị cho bếp áp dụng cho món chính.
                if (kind != KDrink)
                {
                    var notes = new List<string>();
                    if (c.KhongBotNgot) notes.Add("Không bột ngọt");
                    if (c.KhongHanh) notes.Add("Không hành tươi");
                    if (c.NhieuRau) notes.Add("Nhiều rau sống ăn kèm");
                    line.Note = string.Join(", ", notes);
                }
                else line.Note = "";

                line.Tag1 = m.TenDanhMuc;
                line.Tag2 = line.IsDrink ? "Giải nhiệt" : (line.Serves > 1 ? "Phần cho " + line.Serves + " người" : "Mỗi người một phần");
                line.Reason = Reason(line, c);
                r.Lines.Add(line);
            }

            if (r.Lines.Count == 0) return r;
            r.Lines = r.Lines.Where(l => !l.IsDrink).Concat(r.Lines.Where(l => l.IsDrink)).ToList();

            r.Total = r.Lines.Sum(l => l.LineTotal);
            decimal budget = c.TotalBudget;
            r.OverBudget = !c.Unlimited && r.Total > budget;

            if (missing) r.Warning = "Một số món trong combo vừa hết hoặc không còn bán nên đã được bỏ ra. Hãy bấm \"Phân Tích & Gợi Ý\" để tạo lại combo.";
            int phanAn = r.Lines.Where(l => !l.IsDrink).Sum(l => l.Qty * l.Serves);
            if (phanAn < c.Diners && string.IsNullOrEmpty(r.Warning))
                r.Warning = "Combo hiện chưa đủ phần cho " + c.Diners + " thực khách, quý khách có thể thêm món ở trang Thực Đơn.";

            if (r.OverBudget && string.IsNullOrEmpty(r.Warning))
                r.Warning = "Ngân sách đã chọn thấp hơn mức tối thiểu để đủ phần cho " + c.Diners +
                            " thực khách. Đây là combo rẻ nhất có thể, quý khách có thể tăng ngân sách để có thêm lựa chọn.";

            // Tiêu đề, mô tả, thanh ngân sách
            r.Title = "Combo Hoàn Hảo Cho " + c.DinersLabel;
            var names = r.Lines.Select(l => (l.Qty > 1 ? l.Qty + " " : "") + l.TenMon).ToList();
            r.Summary = "Thực đơn theo khẩu vị \"" + c.TasteLabel + "\" cho " + c.Diners + " thực khách gồm: " +
                        string.Join(", ", names) + ". Tổng cộng " + XuLy.Vnd(r.Total) + " (khoảng " +
                        XuLy.Vnd(Math.Round(r.Total / c.Diners, 0)) + "/người).";

            if (c.Unlimited)
            {
                r.BudgetTitle = "Ngân sách thoải mái";
                r.BudgetNote = "Combo được chọn ưu tiên khẩu vị, không giới hạn chi phí.";
            }
            else if (r.OverBudget)
            {
                r.BudgetTitle = "Vượt ngân sách " + XuLy.Vnd(r.Total - budget);
                r.BudgetNote = "Ngân sách đã chọn: " + XuLy.Vnd(budget) + " cho " + c.Diners + " người.";
            }
            else
            {
                r.BudgetTitle = "Nằm trong ngân sách, còn dư " + XuLy.Vnd(budget - r.Total);
                r.BudgetNote = "Ngân sách đã chọn: " + XuLy.Vnd(budget) + " cho " + c.Diners + " người.";
            }

            // Độ phù hợp ước tính
            var mainLines = r.Lines.Where(l => !l.IsDrink).ToList();
            double maxMain = menu.Where(m => !m.HetMon && KindOf(m) == KMain)
                                 .Select(m => MainScore(m, c.Taste)).Where(x => !double.IsNegativeInfinity(x))
                                 .DefaultIfEmpty(1).Max();
            double avg = mainLines.Count == 0 ? 0 :
                mainLines.Sum(l => l.Qty * MainScore(l.Mon, c.Taste)) / mainLines.Sum(l => l.Qty);
            double fit = maxMain <= 0 ? 0 : Math.Max(0, Math.Min(1, avg / maxMain));
            double fill = c.Unlimited ? 1 : Math.Min(1.0, (double)(r.Total / budget));
            double pct = 55 + 35 * fit + (r.OverBudget ? -15 : 10 * fill);
            r.MatchPct = (int)Math.Max(40, Math.Min(99, Math.Round(pct)));

            // Gợi ý thay thế: cùng loại, cùng cỡ phần, chưa có trong combo
            var inCombo = new HashSet<int>(r.Lines.Select(l => l.Mon.MaMon));
            var usedNew = new HashSet<int>();
            foreach (var l in r.Lines)
            {
                int kind = l.IsDrink ? KDrink : KMain;
                var pool = menu.Where(m => !m.HetMon && KindOf(m) == kind && !inCombo.Contains(m.MaMon) && !usedNew.Contains(m.MaMon)
                                           && (kind == KDrink || Serves(m) == l.Serves)
                                           && !double.IsNegativeInfinity(ScoreOf(m, kind, c.Taste)))
                               .OrderByDescending(m => ScoreOf(m, kind, c.Taste))
                               .ThenBy(m => Math.Abs(m.Gia - l.Mon.Gia)).ToList();
                if (pool.Count == 0) continue;
                var alt = pool[0];
                usedNew.Add(alt.MaMon);
                r.Alts.Add(new AIAlt
                {
                    OldMaMon = l.Mon.MaMon,
                    NewMaMon = alt.MaMon,
                    OldName = l.TenMon,
                    TenMon = alt.TenMon,
                    HinhUrl = XuLy.UrlAnh(alt.HinhAnh, alt.TenMon),
                    Diff = alt.Gia - l.Mon.Gia
                });
                if (r.Alts.Count >= 4) break;
            }
            return r;
        }

        /// <summary>Đổi 1 phần của món cũ sang món mới (người dùng bấm nút hoán đổi).</summary>
        public static void Swap(List<AILineState> state, int oldId, int newId)
        {
            var old = state.FirstOrDefault(s => s.MaMon == oldId);
            if (old == null) return;
            old.Qty--;
            if (old.Qty <= 0) state.Remove(old);
            var ex = state.FirstOrDefault(s => s.MaMon == newId);
            if (ex != null) ex.Qty++;
            else state.Add(new AILineState { MaMon = newId, Qty = 1 });
        }

        // ---------- Lý do gợi ý (AI Rationale) ----------
        static string Reason(AILine l, AICriteria c)
        {
            string n = Norm(l.Mon.TenMon);
            var parts = new List<string>();

            if (l.IsDrink)
            {
                if (Tok(n, "bia")) parts.Add("Bia lạnh hợp với món rán và mắm tôm, quý khách nhớ uống có trách nhiệm");
                else if (Tok(n, "sau") || Tok(n, "mo")) parts.Add("Vị chua thanh của " + l.TenMon.ToLower() + " giúp giải ngấy sau các món rán, béo và mắm tôm");
                else if (Tok(n, "chanh") || Tok(n, "tac")) parts.Add(l.TenMon + " chua nhẹ, mát lạnh, cân bằng vị đậm của mắm tôm và đồ rán");
                else parts.Add(l.TenMon + " mát lạnh, dễ uống cho cả nhóm");
                parts.Add(l.Qty >= c.Diners ? "mỗi thực khách một ly" : "gọi " + l.Qty + " phần cho bàn");
                return string.Join(", ", parts) + ".";
            }

            bool nem = n.Contains("nem chua"), doi = n.Contains("doi sun"), ram = n.Contains("cha ram");
            bool com = n.Contains("com"), trang = n.Contains("trang"), thit = Tok(n, "thit");
            bool chay = Tok(n, "chay"), c45 = Tok(n, "45"), c49 = Tok(n, "49");

            switch (c.Taste)
            {
                case "chay":
                    parts.Add("Món chay với đậu hũ, bún và rau sống, không dùng thịt nên đúng tiêu chí \"Rau củ / Chay\"");
                    break;
                case "thanh":
                    if (chay) parts.Add("Bún, đậu hũ và rau sống nhẹ bụng, ít dầu mỡ, đúng khẩu vị thanh đạm");
                    else if (nem || doi || ram || trang) parts.Add("Có món rán/đậm vị nhưng vẫn ăn kèm nhiều bún, rau sống để cân bằng");
                    else parts.Add("Bún, đậu hũ, thịt luộc và rau sống cân bằng, vừa miệng cho khẩu vị thanh đạm");
                    break;
                case "dam":
                    if (c49) parts.Add("Phần nhiều loại đạm (thịt, chả ram, dồi sụn, chả cốm), hợp tiêu chí \"Nhiều đạm\"");
                    else if (c45) parts.Add("Đủ thịt, chả cốm và nem trong một phần, nhiều đạm mà giá vừa phải");
                    else if (trang) parts.Add("Mâm tràng nhiều loại món ăn kèm, nhiều đạm và dễ chia sẻ cho cả bàn");
                    else if (thit) parts.Add("Thịt luộc mềm là nguồn đạm chính, đáp ứng tiêu chí \"Nhiều đạm\"");
                    else parts.Add("Thêm đạm từ " + (nem ? "nem chua" : com ? "chả cốm" : "đồ ăn kèm") + " cho bữa ăn chắc bụng");
                    break;
                default:
                    if (nem) parts.Add("Nem chua chua cay đậm vị, chấm mắm tôm rất hợp khẩu vị \"Đậm đà & Cay\"");
                    else if (trang) parts.Add("Mâm tràng đủ loại món ăn kèm đậm vị, chấm mắm tôm rất hợp khẩu vị \"Đậm đà & Cay\"");
                    else if (doi || ram || c49) parts.Add("Dồi sụn, chả ram giòn chấm mắm tôm đậm đà, ăn kèm ớt theo ý thích");
                    else if (com) parts.Add("Chả cốm thơm bùi, chấm mắm tôm đậm đà đúng gu cay đậm");
                    else parts.Add("Bún đậu chấm mắm tôm đậm vị, thêm ớt theo khẩu vị cay");
                    break;
            }

            if (l.Serves > 1) parts.Add("khẩu phần dành cho " + l.Serves + " người nên vừa đủ cho bàn " + c.Diners + " thực khách");
            else if (l.Qty > 1) parts.Add("mỗi thực khách một phần");

            if (!string.IsNullOrEmpty(l.Note))
            {
                var req = new List<string>();
                if (c.KhongBotNgot) req.Add("không bột ngọt");
                if (c.KhongHanh) req.Add("không hành tươi");
                if (c.NhieuRau) req.Add("nhiều rau sống");
                if (req.Count > 0) parts.Add("sẽ ghi chú cho bếp: " + string.Join(", ", req));
            }
            return string.Join(", ", parts) + ".";
        }
    }
}

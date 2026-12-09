using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Script.Serialization;
using System.Web.UI.WebControls;

namespace BunDauQR.KH
{
    public partial class AI : System.Web.UI.Page
    {
        const string KeyCrit = "AICrit_V2";
        const string KeyPackages = "AIPackages_V2";
        const string KeyActivePkg = "AIActivePkg_V2";

        const string MsgOk = "mb-space-md p-3 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed font-label-md text-label-md";
        const string MsgErr = "mb-space-md p-3 rounded-xl bg-error-container text-on-error-container font-label-md text-label-md";

        const string TabOn = "flex flex-col items-start p-3 rounded-xl border-2 border-primary bg-primary-fixed/35 text-left transition-all shadow-sm";
        const string TabOff = "flex flex-col items-start p-3 rounded-xl border border-outline-variant bg-surface-container-lowest hover:bg-surface-container-low text-left transition-all";

        protected int MatchPct = 0;
        protected string MatchLabel = "";

        List<MonAnInfo> _menuCache;
        List<MonAnInfo> MenuAn => _menuCache ?? (_menuCache = XuLy.LayMonAn());

        Dictionary<int, int> _salesCache;
        Dictionary<int, int> BanChay => _salesCache ?? (_salesCache = AIGoiY.LayBanChay30Ngay());

        int ActivePkg
        {
            get
            {
                object v = Session[KeyActivePkg];
                int idx = v is int ? (int)v : 1;
                return idx < 0 || idx > 2 ? 1 : idx;
            }
            set { Session[KeyActivePkg] = value < 0 || value > 2 ? 1 : value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                XuLy.KhoiTaoBan(Request.QueryString["qr"]);

            if (IsPostBack) return;

            AICriteria c = Session[KeyCrit] as AICriteria ?? new AICriteria();
            hfDiners.Value = c.DinersKey;
            hfTaste.Value = c.Taste;
            hfBudget.Value = c.BudgetPerPerson.ToString();
            hfOpts.Value = c.OptsString;

            if (Session[KeyPackages] == null) Phantich(c);
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            bool isEn = NgonNguKH.LaTiengAnh;
            Title = NgonNguKH.T("AI Gợi Ý Món Ăn", "AI Menu Picks");

            BanInfo ban = XuLy.BanHienTai;
            ViewState["BanCuaTrang"] = ban?.MaQR;
            litKhach.Text = ban == null
                ? NgonNguKH.T("Khách tại quán", "Guest")
                : NgonNguKH.T("Khách ", "Guest · ") + Server.HtmlEncode(NgonNguKH.DichBan(ban.TenBan));

            var crit = Session[KeyCrit] as AICriteria ?? new AICriteria();
            var pkgs = Session[KeyPackages] as List<List<AILineState>>;
            AIResult r = null;
            AIResult[] allViews = new AIResult[3];

            try
            {
                if (pkgs != null && pkgs.Count == 3)
                {
                    for (int i = 0; i < 3; i++)
                        allViews[i] = AIGoiY.BuildView(pkgs[i], crit, MenuAn, BanChay, i, isEn);
                    r = allViews[ActivePkg];
                }
            }
            catch (Exception ex)
            {
                Trace.Warn("AI", "Không tải được dữ liệu gợi ý.", ex);
                ShowMsg(Context.IsCustomErrorEnabled
                    ? NgonNguKH.T("Chưa thể tải gợi ý. Vui lòng thử lại sau.", "Unable to load recommendations. Please try again later.")
                    : NgonNguKH.T("Không kết nối được cơ sở dữ liệu: ", "Database connection error: ") + ex.Message, false);
            }

            bool co = r != null && r.Lines.Count > 0;
            pnlResult.Visible = co;
            pnlMeter.Visible = co;
            pnlNone.Visible = !co;
            if (!co) return;

            // 3 tab so sánh gói combo
            int act = ActivePkg;
            btnPkg0.CssClass = act == 0 ? TabOn : TabOff;
            btnPkg1.CssClass = act == 1 ? TabOn : TabOff;
            btnPkg2.CssClass = act == 2 ? TabOn : TabOff;
            litPkg0Price.Text = allViews[0] != null ? XuLy.Vnd(allViews[0].Total) : "0đ";
            litPkg1Price.Text = allViews[1] != null ? XuLy.Vnd(allViews[1].Total) : "0đ";
            litPkg2Price.Text = allViews[2] != null ? XuLy.Vnd(allViews[2].Total) : "0đ";

            MatchPct = r.MatchPct;
            MatchLabel = r.MatchPct >= 90 ? NgonNguKH.T("Độ Phù Hợp Rất Cao", "Excellent Match")
                       : r.MatchPct >= 75 ? NgonNguKH.T("Độ Phù Hợp Cao", "Great Match")
                       : r.MatchPct >= 60 ? NgonNguKH.T("Độ Phù Hợp Khá", "Good Match")
                       : NgonNguKH.T("Độ Phù Hợp Trung Bình", "Fair Match");

            litPkgBadge.Text = Server.HtmlEncode(r.PackageBadge);
            litTitle.Text = Server.HtmlEncode(r.Title);
            litSummary.Text = Server.HtmlEncode(r.Summary);
            litTotal.Text = XuLy.Vnd(r.Total);
            litAddTotal.Text = XuLy.Vnd(r.Total);
            litPerPerson.Text = NgonNguKH.T("Khoảng ", "Approx. ") + XuLy.Vnd(Math.Round(r.Total / r.Diners, 0)) + NgonNguKH.T(" / người", " / person");
            litBudgetTitle.Text = Server.HtmlEncode(r.BudgetTitle);
            litBudgetNote.Text = Server.HtmlEncode(r.BudgetNote);

            pnlWarn.Visible = !string.IsNullOrEmpty(r.Warning);
            litWarn.Text = Server.HtmlEncode(r.Warning ?? "");

            rptLines.DataSource = r.Lines;
            rptLines.DataBind();

            pnlAlt.Visible = r.Alts.Count > 0;
            rptAlt.DataSource = r.Alts;
            rptAlt.DataBind();
        }

        void ShowMsg(string text, bool ok)
        {
            pnlMsg.Visible = true;
            pnlMsg.CssClass = ok ? MsgOk : MsgErr;
            litMsg.Text = Server.HtmlEncode(text);
        }

        void Toast(string msg, bool linkGio)
        {
            string js = "showToast(" + new JavaScriptSerializer().Serialize(msg).Replace("<", "\\u003c") + "," +
                        (linkGio ? "true" : "false") + ");";
            ClientScript.RegisterStartupScript(GetType(), "toast", js, true);
        }

        void Phantich(AICriteria c)
        {
            try
            {
                Session[KeyCrit] = c;
                Session[KeyPackages] = AIGoiY.RecommendAll(c, MenuAn, BanChay);
                ActivePkg = AIGoiY.DefaultPackageIndex(c);
            }
            catch (Exception ex)
            {
                Session[KeyPackages] = null;
                Trace.Warn("AI", "Không tạo được gợi ý.", ex);
                ShowMsg(Context.IsCustomErrorEnabled
                    ? NgonNguKH.T("Chưa thể tạo gợi ý. Vui lòng thử lại sau.", "Unable to generate recommendations. Please try again later.")
                    : NgonNguKH.T("Không kết nối được cơ sở dữ liệu: ", "Database connection error: ") + ex.Message, false);
            }
        }

        protected void btnRun_Click(object sender, EventArgs e)
        {
            AICriteria c = AICriteria.Parse(hfDiners.Value, hfTaste.Value, hfBudget.Value, hfOpts.Value);
            Phantich(c);
        }

        protected void btnPkg_Click(object sender, EventArgs e)
        {
            var btn = sender as LinkButton;
            int idx;
            if (btn != null && int.TryParse(btn.CommandArgument, out idx))
                ActivePkg = idx;
        }

        protected void rptAlt_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "swap") return;

            string[] p = Convert.ToString(e.CommandArgument).Split(':');
            int oldId, newId;
            if (p.Length != 2 || !int.TryParse(p[0], out oldId) || !int.TryParse(p[1], out newId)) return;

            var pkgs = Session[KeyPackages] as List<List<AILineState>>;
            if (pkgs == null || pkgs.Count != 3) return;

            MonAnInfo moi = MenuAn.FirstOrDefault(m => m.MaMon == newId && !m.HetMon);
            MonAnInfo cu = MenuAn.FirstOrDefault(m => m.MaMon == oldId);
            if (moi == null)
            {
                ShowMsg(NgonNguKH.T("Món này hiện đã hết, vui lòng chọn món khác.", "This dish is currently sold out, please pick another."), false);
                return;
            }

            AIGoiY.Swap(pkgs[ActivePkg], oldId, newId);
            Session[KeyPackages] = pkgs;
            Toast(NgonNguKH.LaTiengAnh
                ? ("Swapped " + (cu == null ? "dish" : NgonNguKH.DichMon(cu.TenMon)) + " to " + NgonNguKH.DichMon(moi.TenMon) + ".")
                : ("Đã đổi " + (cu == null ? "món" : cu.TenMon) + " sang " + moi.TenMon + "."), false);
        }

        protected void btnAddCombo_Click(object sender, EventArgs e)
        {
            if (!Equals(ViewState["BanCuaTrang"], XuLy.BanHienTai?.MaQR))
            {
                ShowMsg(NgonNguKH.T("Bàn đã thay đổi. Hãy kiểm tra lại trước khi thêm gợi ý vào giỏ.", "Your table has changed. Please verify before adding to cart."), false);
                return;
            }

            var pkgs = Session[KeyPackages] as List<List<AILineState>>;
            var crit = Session[KeyCrit] as AICriteria ?? new AICriteria();
            if (pkgs == null || pkgs.Count != 3)
            {
                ShowMsg(NgonNguKH.T("Chưa có combo để thêm.", "No combo to add yet."), false);
                return;
            }

            AIResult r = AIGoiY.BuildView(pkgs[ActivePkg], crit, MenuAn, BanChay, ActivePkg, NgonNguKH.LaTiengAnh);
            if (r.Lines.Count == 0)
            {
                ShowMsg(NgonNguKH.T("Combo hiện chưa có món nào để thêm.", "This combo has no items to add."), false);
                return;
            }

            foreach (AILine l in r.Lines)
                XuLy.ThemVaoGio(l.Mon, l.Qty, l.Note);

            Toast(NgonNguKH.LaTiengAnh
                ? ("Added " + r.PackageBadge + " (" + NgonNguKH.SoPhan(r.TongPhan) + " • " + XuLy.Vnd(r.Total) + ") to cart!")
                : ("Đã thêm " + r.PackageBadge + " (" + r.TongPhan + " phần • " + XuLy.Vnd(r.Total) + ") vào giỏ hàng!"), true);
        }
    }
}

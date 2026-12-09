using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Script.Serialization;
using System.Web.UI.WebControls;

namespace BunDauQR.KH
{
    public partial class AI : System.Web.UI.Page
    {
        const string KeyCrit = "AICrit";     // tiêu chí đã dùng để tạo combo hiện tại
        const string KeyCombo = "AICombo";   // combo hiện tại (danh sách MaMon + SoLuong)

        const string MsgOk = "mb-space-md p-3 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed font-label-md text-label-md";
        const string MsgErr = "mb-space-md p-3 rounded-xl bg-error-container text-on-error-container font-label-md text-label-md";

        // Dùng trong AI.aspx: <%= MatchPct %> ...
        protected int MatchPct = 0;
        protected string MatchLabel = "";

        List<MonAnInfo> _menuCache;
        List<MonAnInfo> MenuAn
        {
            get { return _menuCache ?? (_menuCache = XuLy.LayMonAn()); }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                XuLy.KhoiTaoBan(Request.QueryString["qr"]);

            if (IsPostBack) return;

            // Lần đầu vào trang: hiện lại tiêu chí đã chọn trước đó (hoặc mặc định) và tạo combo ngay
            AICriteria c = Session[KeyCrit] as AICriteria ?? new AICriteria();
            hfDiners.Value = c.DinersKey;
            hfTaste.Value = c.Taste;
            hfBudget.Value = c.BudgetPerPerson.ToString();
            hfOpts.Value = c.OptsString;

            if (Session[KeyCombo] == null) Phantich(c);
        }

        // PreRender: chạy sau các sự kiện (phân tích / đổi món / thêm giỏ) nên luôn hiển thị đúng combo mới nhất
        protected void Page_PreRender(object sender, EventArgs e)
        {
            Title = NgonNguKH.T("AI Gợi Ý Món Ăn", "AI Menu Picks");
            BanInfo ban = XuLy.BanHienTai;
            ViewState["BanCuaTrang"] = ban?.MaQR;
            litKhach.Text = ban == null
                ? NgonNguKH.T("Khách", "Guest")
                : NgonNguKH.T("Khách ", "Guest · ") + Server.HtmlEncode(NgonNguKH.DichBan(ban.TenBan));

            AIResult r = null;
            try
            {
                var state = Session[KeyCombo] as List<AILineState>;
                var crit = Session[KeyCrit] as AICriteria ?? new AICriteria();
                if (state != null) r = AIGoiY.BuildView(state, crit, MenuAn);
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

            MatchPct = r.MatchPct;
            MatchLabel = r.MatchPct >= 90 ? NgonNguKH.T("Độ Phù Hợp Rất Cao", "Excellent Match")
                       : r.MatchPct >= 75 ? NgonNguKH.T("Độ Phù Hợp Cao", "Great Match")
                       : r.MatchPct >= 60 ? NgonNguKH.T("Độ Phù Hợp Khá", "Good Match")
                       : NgonNguKH.T("Độ Phù Hợp Trung Bình", "Fair Match");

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

        /// <summary>Tạo combo mới theo tiêu chí và lưu vào Session.</summary>
        void Phantich(AICriteria c)
        {
            try
            {
                Session[KeyCrit] = c;
                Session[KeyCombo] = AIGoiY.Recommend(c, MenuAn);
            }
            catch (Exception ex)
            {
                Session[KeyCombo] = new List<AILineState>();
                Trace.Warn("AI", "Không tạo được gợi ý.", ex);
                ShowMsg(Context.IsCustomErrorEnabled
                    ? NgonNguKH.T("Chưa thể tạo gợi ý. Vui lòng thử lại sau.", "Unable to generate recommendations. Please try again later.")
                    : NgonNguKH.T("Không kết nối được cơ sở dữ liệu: ", "Database connection error: ") + ex.Message, false);
            }
        }

        // Nút "Phân Tích & Gợi Ý Thực Đơn"
        protected void btnRun_Click(object sender, EventArgs e)
        {
            AICriteria c = AICriteria.Parse(hfDiners.Value, hfTaste.Value, hfBudget.Value, hfOpts.Value);
            Phantich(c);
        }

        // Nút đổi món ở mục "Gợi Ý Thay Thế"
        protected void rptAlt_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "swap") return;

            string[] p = Convert.ToString(e.CommandArgument).Split(':');
            int oldId, newId;
            if (p.Length != 2 || !int.TryParse(p[0], out oldId) || !int.TryParse(p[1], out newId)) return;

            var state = Session[KeyCombo] as List<AILineState>;
            if (state == null) return;

            MonAnInfo moi = MenuAn.FirstOrDefault(m => m.MaMon == newId && !m.HetMon);
            MonAnInfo cu = MenuAn.FirstOrDefault(m => m.MaMon == oldId);
            if (moi == null) { ShowMsg(NgonNguKH.T("Món này hiện đã hết, vui lòng chọn món khác.", "This dish is currently sold out, please pick another."), false); return; }

            AIGoiY.Swap(state, oldId, newId);
            Session[KeyCombo] = state;
            Toast(NgonNguKH.LaTiengAnh
                ? ("Swapped " + (cu == null ? "dish" : NgonNguKH.DichMon(cu.TenMon)) + " to " + NgonNguKH.DichMon(moi.TenMon) + ".")
                : ("Đã đổi " + (cu == null ? "món" : cu.TenMon) + " sang " + moi.TenMon + "."), false);
        }

        // Nút "Thêm Toàn Bộ Vào Giỏ"
        protected void btnAddCombo_Click(object sender, EventArgs e)
        {
            if (!Equals(ViewState["BanCuaTrang"], XuLy.BanHienTai?.MaQR))
            {
                ShowMsg(NgonNguKH.T("Bàn đã thay đổi. Hãy kiểm tra lại trước khi thêm gợi ý vào giỏ.", "Your table has changed. Please verify before adding to cart."), false);
                return;
            }
            var state = Session[KeyCombo] as List<AILineState>;
            var crit = Session[KeyCrit] as AICriteria ?? new AICriteria();
            if (state == null) { ShowMsg(NgonNguKH.T("Chưa có combo để thêm.", "No combo to add yet."), false); return; }

            AIResult r = AIGoiY.BuildView(state, crit, MenuAn);
            if (r.Lines.Count == 0) { ShowMsg(NgonNguKH.T("Combo hiện chưa có món nào để thêm.", "This combo has no items to add."), false); return; }

            foreach (AILine l in r.Lines)
            {
                // Giá và topping được lấy lại từ database, không tin dữ liệu từ trình duyệt
                XuLy.ThemVaoGio(l.Mon, l.Qty, l.Note);
            }

            Toast(NgonNguKH.LaTiengAnh
                ? ("Added combo (" + NgonNguKH.SoPhan(r.TongPhan) + " • " + XuLy.Vnd(r.Total) + ") to cart!")
                : ("Đã thêm combo (" + r.TongPhan + " phần • " + XuLy.Vnd(r.Total) + ") vào giỏ hàng!"), true);
        }
    }
}

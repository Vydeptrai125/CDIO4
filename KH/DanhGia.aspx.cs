using System;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;

namespace BunDauQR.KH
{
    public partial class DanhGia : System.Web.UI.Page
    {
        private long? DonDuocChon()
        {
            long ma;
            if (long.TryParse(Request.QueryString["don"], out ma)) return ma;
            return XuLy.LuotDaGui.LastOrDefault()?.MaDon;
        }

        private long? MaDonDangDanhGia
        {
            get { return ViewState["MaDonDangDanhGia"] as long?; }
            set { ViewState["MaDonDangDanhGia"] = value; }
        }

        protected void Page_Init(object sender, EventArgs e)
        {
            ViewStateUserKey = Session.SessionID;
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            Title = NgonNguKH.T("Đánh giá", "Reviews");
            btnWrite.Text = NgonNguKH.T("Viết đánh giá", "Write a review");
            btnSend.Text = NgonNguKH.T("Gửi đánh giá", "Submit review");
            btnCancel.Text = NgonNguKH.T("Hủy", "Cancel");
            txtCustomerName.Attributes["placeholder"] = NgonNguKH.T("VD: Nguyễn Văn A...", "e.g., Alex Nguyen...");
            CapNhatNhanDanhSach();

            try
            {
                if (!IsPostBack && (XuLy.BanHienTai == null || !string.IsNullOrEmpty(Request.QueryString["qr"])))
                    XuLy.KhoiTaoBan(Request.QueryString["qr"]);

                XuLy.DamBaoCauTrucDanhGia();
                byte sao;
                var tongHop = XuLy.LayTongHopDanhGia();
                int tongLuot = (int)tongHop["TongLuot"];
                litAverage.Text = tongHop.IsNull("DiemTrungBinh")
                    ? NgonNguKH.T("Chưa có điểm trung bình", "No average rating yet")
                    : ((decimal)tongHop["DiemTrungBinh"]).ToString("0.0", CultureInfo.GetCultureInfo(NgonNguKH.LaTiengAnh ? "en-US" : "vi-VN")) + NgonNguKH.T(" / 5 sao", " / 5 stars");
                litTotal.Text = NgonNguKH.LaTiengAnh
                    ? (tongLuot + (tongLuot == 1 ? " review" : " reviews"))
                    : (tongLuot + " lượt đánh giá");

                var danhSach = XuLy.LayDanhGia(byte.TryParse(ddlFilter.SelectedValue, out sao) ? (byte?)sao : null);
                rptReviews.DataSource = danhSach;
                rptReviews.DataBind();
                pnlEmpty.Visible = danhSach.Rows.Count == 0;
                litEmpty.Text = tongLuot == 0
                    ? NgonNguKH.T("Chưa có đánh giá nào.", "No reviews yet.")
                    : NgonNguKH.T("Chưa có đánh giá nào ở mức sao này.", "No reviews with this star rating yet.");

                var don = XuLy.LayDonDanhGia(XuLy.BanHienTai, DonDuocChon());
                bool coTheViet = don != null && don.IsNull("MaDanhGia");
                if (MaDonDangDanhGia.HasValue && (!coTheViet || (long)don["MaDonHang"] != MaDonDangDanhGia.Value))
                {
                    DongBieuMau();
                    if (!pnlMessage.Visible) HienThongBao(NgonNguKH.T("Đơn hiện tại đã thay đổi. Vui lòng mở lại biểu mẫu.", "Current order changed. Please reopen the form."));
                }

                pnlForm.Visible = MaDonDangDanhGia.HasValue;
                btnWrite.Visible = coTheViet && !pnlForm.Visible;
                pnlWriteStatus.Visible = !coTheViet && !pnlMessage.Visible;
                litWriteStatus.Text = don == null
                    ? NgonNguKH.T("Bạn có thể đánh giá sau khi nhân viên xác nhận thanh toán đơn trên thiết bị này.", "You can leave a review after staff confirms payment for your order on this device.")
                    : NgonNguKH.T("Đơn này đã được đánh giá.", "This order has already been reviewed.");
            }
            catch (SqlException ex)
            {
                Trace.Warn("DanhGia", "Không thể tải đánh giá.", ex);
                pnlReviews.Visible = false;
                if (!pnlMessage.Visible) HienThongBao(NgonNguKH.T("Chưa thể tải đánh giá. Vui lòng thử lại sau.", "Unable to load reviews. Please try again later."));
            }
        }

        private void CapNhatNhanDanhSach()
        {
            if (rblStars.Items.Count >= 6)
            {
                rblStars.Items[0].Text = NgonNguKH.T("Bỏ qua", "Skip");
                rblStars.Items[1].Text = NgonNguKH.T("★ 1 sao", "★ 1 star");
                rblStars.Items[2].Text = NgonNguKH.T("★ 2 sao", "★ 2 stars");
                rblStars.Items[3].Text = NgonNguKH.T("★ 3 sao", "★ 3 stars");
                rblStars.Items[4].Text = NgonNguKH.T("★ 4 sao", "★ 4 stars");
                rblStars.Items[5].Text = NgonNguKH.T("★ 5 sao", "★ 5 stars");
            }
            if (ddlFilter.Items.Count >= 6)
            {
                ddlFilter.Items[0].Text = NgonNguKH.T("Tất cả", "All");
                ddlFilter.Items[1].Text = NgonNguKH.T("5 sao", "5 stars");
                ddlFilter.Items[2].Text = NgonNguKH.T("4 sao", "4 stars");
                ddlFilter.Items[3].Text = NgonNguKH.T("3 sao", "3 stars");
                ddlFilter.Items[4].Text = NgonNguKH.T("2 sao", "2 stars");
                ddlFilter.Items[5].Text = NgonNguKH.T("1 sao", "1 star");
            }
        }

        protected void btnWrite_Click(object sender, EventArgs e)
        {
            try
            {
                XuLy.DamBaoCauTrucDanhGia();
                var don = XuLy.LayDonDanhGia(XuLy.BanHienTai, DonDuocChon());
                if (don == null || !don.IsNull("MaDanhGia"))
                {
                    HienThongBao(NgonNguKH.T(
                        "Bạn chỉ có thể đánh giá đơn chưa được đánh giá của phiên bàn hiện tại.",
                        "You can only review an unreviewed order from your current table session."));
                    return;
                }

                MaDonDangDanhGia = (long)don["MaDonHang"];
                pnlForm.Visible = true;
                txtCustomerName.Focus();
            }
            catch (SqlException ex)
            {
                Trace.Warn("DanhGia", "Không thể mở biểu mẫu đánh giá.", ex);
                HienThongBao(NgonNguKH.T("Chưa thể mở biểu mẫu đánh giá. Vui lòng thử lại sau.", "Unable to open the review form. Please try again later."));
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            DongBieuMau();
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            string tenKhachHang = (txtCustomerName.Text ?? "").Trim();
            string giaTriSao = rblStars.SelectedValue;
            string noiDung = txtReview.Text.Trim();
            byte sao = 0;

            if (tenKhachHang.Length == 0)
            {
                HienThongBao(NgonNguKH.T("Vui lòng nhập tên của bạn.", "Please enter your name."));
                txtCustomerName.Focus();
                return;
            }
            if (tenKhachHang.Length > 100)
            {
                HienThongBao(NgonNguKH.T("Tên tối đa 100 ký tự.", "Name must be 100 characters or fewer."));
                txtCustomerName.Focus();
                return;
            }
            if (giaTriSao.Length > 0 && (!byte.TryParse(giaTriSao, out sao) || sao < 1 || sao > 5))
            {
                HienThongBao(NgonNguKH.T("Vui lòng chọn từ 1 đến 5 sao.", "Please select between 1 and 5 stars."));
                return;
            }
            if (sao == 0 && noiDung.Length == 0)
            {
                HienThongBao(NgonNguKH.T("Vui lòng chọn số sao hoặc nhập bình luận.", "Please choose a rating or write a comment."));
                return;
            }
            if (noiDung.Length > 500)
            {
                HienThongBao(NgonNguKH.T("Bình luận tối đa 500 ký tự.", "Comment must be 500 characters or fewer."));
                return;
            }

            try
            {
                XuLy.DamBaoCauTrucDanhGia();
                bool daLuu = MaDonDangDanhGia.HasValue && XuLy.GuiDanhGia(XuLy.BanHienTai, MaDonDangDanhGia.Value,
                    sao == 0 ? (byte?)null : sao, noiDung.Length == 0 ? null : noiDung, tenKhachHang);
                DongBieuMau();
                if (daLuu) ddlFilter.SelectedIndex = 0;
                HienThongBao(daLuu
                    ? NgonNguKH.T("Cảm ơn bạn đã đánh giá!", "Thank you for your review!")
                    : NgonNguKH.T("Đơn đã được đánh giá hoặc phiên bàn đã kết thúc.", "This order has already been reviewed or the table session ended."));
            }
            catch (SqlException ex)
            {
                Trace.Warn("DanhGia", "Không thể lưu đánh giá.", ex);
                HienThongBao(NgonNguKH.T("Chưa thể lưu đánh giá. Vui lòng thử lại sau.", "Unable to save your review. Please try again later."));
            }
        }

        private void DongBieuMau()
        {
            MaDonDangDanhGia = null;
            txtCustomerName.Text = "";
            rblStars.SelectedIndex = 0;
            txtReview.Text = "";
        }

        private void HienThongBao(string noiDung)
        {
            pnlMessage.Visible = true;
            litMessage.Text = noiDung;
        }
    }
}

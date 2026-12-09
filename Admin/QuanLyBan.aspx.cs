using System;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace BunDauQR.Admin
{
    public partial class QuanLyBan : System.Web.UI.Page
    {
        private string ConnectionString => XuLy.ConnStr;

        protected void Page_Load(object sender, EventArgs e)
        {
            // TODO: Bật lại kiểm tra phân quyền đăng nhập Admin khi hoàn thiện chức năng đăng nhập
            if (!IsPostBack)
            {
                LoadThongKe();
                LoadDanhSachBan();
            }
        }

        // ==================== HELPER TẠO URL & QR ====================
        protected string LayUrlMenuKhach(object maQrObj)
        {
            string maQr = maQrObj == null || maQrObj == DBNull.Value ? "" : maQrObj.ToString().Trim();
            return DiaChiCongKhai.UrlTuyetDoi(Request, "~/KH/Menu.aspx") + "?qr=" + HttpUtility.UrlEncode(maQr);
        }

        protected string LayUrlAnhQR(object maQrObj, int size)
        {
            string menuUrl = LayUrlMenuKhach(maQrObj);
            return "https://api.qrserver.com/v1/create-qr-code/?size=" + size + "x" + size +
                   "&margin=8&format=png&data=" + Uri.EscapeDataString(menuUrl);
        }

        protected string LayConfirmXoa(object trangThaiObj, object tenBanObj)
        {
            string trangThai = Convert.ToString(trangThaiObj ?? "").Trim();
            if (string.Equals(trangThai, "DangDung", StringComparison.OrdinalIgnoreCase))
                return "alert('Bàn đang sử dụng, không thể xóa!'); return false;";

            string tenBan = Convert.ToString(tenBanObj ?? "bàn này")
                .Replace("\\", "\\\\")
                .Replace("'", "\\'");
            return "return confirm('Bạn có chắc chắn muốn xóa " + tenBan + " không?');";
        }

        // ==================== TẢI DỮ LIỆU ====================
        private void LoadThongKe()
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT
                    COUNT(*) AS TongBan,
                    SUM(CASE WHEN TrangThai = N'Trong' THEN 1 ELSE 0 END) AS BanTrong,
                    SUM(CASE WHEN TrangThai = N'DangDung' THEN 1 ELSE 0 END) AS DangDung
                FROM Ban
                WHERE DaXoa = 0", conn))
            {
                conn.Open();
                using (var rd = cmd.ExecuteReader())
                {
                    if (rd.Read())
                    {
                        Lit_TongBan.Text = (rd["TongBan"] == DBNull.Value ? 0 : Convert.ToInt32(rd["TongBan"])).ToString();
                        Lit_BanTrong.Text = (rd["BanTrong"] == DBNull.Value ? 0 : Convert.ToInt32(rd["BanTrong"])).ToString();
                        Lit_DangDung.Text = (rd["DangDung"] == DBNull.Value ? 0 : Convert.ToInt32(rd["DangDung"])).ToString();
                    }
                }
            }
        }

        private void LoadDanhSachBan()
        {
            string tuKhoa = (Txt_TimKiem.Text ?? "").Trim();
            string trangThai = (Ddl_LocTrangThai.SelectedValue ?? "").Trim();

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT MaBan, TenBan, KhuVuc, MaQR, TrangThai
                FROM Ban
                WHERE DaXoa = 0
                  AND (@TuKhoa = N'' OR TenBan LIKE N'%' + @TuKhoa + N'%' OR KhuVuc LIKE N'%' + @TuKhoa + N'%')
                  AND (@TrangThai = N'' OR TrangThai = @TrangThai)
                ORDER BY KhuVuc ASC, TenBan ASC, MaBan ASC", conn))
            {
                cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 100).Value = tuKhoa;
                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 20).Value = trangThai;

                using (var da = new SqlDataAdapter(cmd))
                {
                    var dt = new DataTable();
                    da.Fill(dt);

                    Rpt_Ban.DataSource = dt;
                    Rpt_Ban.DataBind();

                    Pnl_Empty.Visible = dt.Rows.Count == 0;
                    Lit_KetQuaLoc.Text = dt.Rows.Count.ToString();
                }
            }
        }

        // ==================== TÌM KIẾM & LỌC ====================
        protected void BoLoc_Changed(object sender, EventArgs e)
        {
            LoadDanhSachBan();
        }

        protected void Btn_TimKiem_Click(object sender, EventArgs e)
        {
            LoadDanhSachBan();
        }

        protected void Btn_DatLaiLoc_Click(object sender, EventArgs e)
        {
            Txt_TimKiem.Text = "";
            if (Ddl_LocTrangThai.Items.Count > 0) Ddl_LocTrangThai.SelectedIndex = 0;
            LoadDanhSachBan();
        }

        // ==================== MỞ / ĐÓNG MODAL ====================
        protected void Btn_MoModalThem_Click(object sender, EventArgs e)
        {
            DatLaiFormModal();
            Lit_TieuDeModal.Text = "Thêm Bàn Mới";
            Lit_NutLuu.Text = "Thêm bàn mới";
            Pnl_ModalBan.Visible = true;
            Txt_TenBan.Focus();
        }

        protected void Btn_DongModal_Click(object sender, EventArgs e)
        {
            DatLaiFormModal();
            Pnl_ModalBan.Visible = false;
        }

        private void DatLaiFormModal()
        {
            Hf_MaBan.Value = "";
            Txt_TenBan.Text = "";
            Txt_KhuVuc.Text = "";
            Txt_MaQR.Text = "";
            Pnl_MaQRReadonly.Visible = false;
            Pnl_ModalError.Visible = false;
            Lit_ModalError.Text = "";
        }

        // ==================== THAO TÁC TRÊN THẺ BÀN ====================
        protected void Rpt_Ban_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int maBan;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maBan) || maBan <= 0)
                return;

            if (e.CommandName == "SuaBan")
            {
                MoModalSua(maBan);
            }
            else if (e.CommandName == "XoaBan")
            {
                XoaMemBan(maBan);
            }
        }

        private void MoModalSua(int maBan)
        {
            DatLaiFormModal();

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT MaBan, TenBan, KhuVuc, MaQR
                FROM Ban
                WHERE MaBan = @MaBan AND DaXoa = 0", conn))
            {
                cmd.Parameters.Add("@MaBan", SqlDbType.Int).Value = maBan;
                conn.Open();
                using (var rd = cmd.ExecuteReader())
                {
                    if (!rd.Read())
                    {
                        HienThongBao("Không tìm thấy bàn hoặc bàn đã bị xóa.", false);
                        LoadThongKe();
                        LoadDanhSachBan();
                        return;
                    }

                    Hf_MaBan.Value = rd["MaBan"].ToString();
                    Txt_TenBan.Text = Convert.ToString(rd["TenBan"]);
                    Txt_KhuVuc.Text = Convert.ToString(rd["KhuVuc"]);
                    Txt_MaQR.Text = Convert.ToString(rd["MaQR"]);
                    Pnl_MaQRReadonly.Visible = true;
                }
            }

            Lit_TieuDeModal.Text = "Chỉnh Sửa Thông Tin Bàn";
            Lit_NutLuu.Text = "Lưu cập nhật";
            Pnl_ModalBan.Visible = true;
            Txt_TenBan.Focus();
        }

        private void XoaMemBan(int maBan)
        {
            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();

                    // Truy vấn kiểm tra trạng thái hiện tại của bàn trong CSDL
                    string trangThai = null;
                    using (var cmdCheck = new SqlCommand(@"
                        SELECT TrangThai
                        FROM Ban
                        WHERE MaBan = @MaBan AND DaXoa = 0", conn))
                    {
                        cmdCheck.Parameters.Add("@MaBan", SqlDbType.Int).Value = maBan;
                        object res = cmdCheck.ExecuteScalar();
                        if (res != null && res != DBNull.Value)
                            trangThai = Convert.ToString(res).Trim();
                    }

                    if (trangThai == null)
                    {
                        Pnl_ThongBao.Visible = false;
                        Alert("Bàn không tồn tại hoặc đã bị xóa trước đó.");
                        LoadThongKe();
                        LoadDanhSachBan();
                        return;
                    }

                    if (string.Equals(trangThai, "DangDung", StringComparison.OrdinalIgnoreCase))
                    {
                        Pnl_ThongBao.Visible = false;
                        Alert("Bàn đang sử dụng, không thể xóa!");
                        LoadThongKe();
                        LoadDanhSachBan();
                        return;
                    }

                    int affected;
                    using (var cmdDel = new SqlCommand(@"
                        UPDATE Ban
                        SET DaXoa = 1
                        WHERE MaBan = @MaBan AND DaXoa = 0 AND TrangThai = N'Trong'", conn))
                    {
                        cmdDel.Parameters.Add("@MaBan", SqlDbType.Int).Value = maBan;
                        affected = cmdDel.ExecuteNonQuery();
                    }

                    Pnl_ThongBao.Visible = false;
                    if (affected == 0)
                        Alert("Bàn đang sử dụng, không thể xóa!");
                }

                LoadThongKe();
                LoadDanhSachBan();
            }
            catch (SqlException ex)
            {
                Pnl_ThongBao.Visible = false;
                Alert("Lỗi cơ sở dữ liệu khi xóa bàn: " + ex.Message);
            }
        }

        // ==================== THÊM / SỬA BÀN ====================
        protected void Btn_LuuBan_Click(object sender, EventArgs e)
        {
            Pnl_ModalBan.Visible = true;
            Pnl_ModalError.Visible = false;

            int maBan = 0;
            bool laCapNhat = int.TryParse(Hf_MaBan.Value, out maBan) && maBan > 0;

            string tenBan = (Txt_TenBan.Text ?? "").Trim();
            string khuVuc = (Txt_KhuVuc.Text ?? "").Trim();

            if (string.IsNullOrEmpty(tenBan))
            {
                HienLoiModal("Vui lòng nhập tên bàn.");
                Txt_TenBan.Focus();
                return;
            }
            if (tenBan.Length > 50)
            {
                HienLoiModal("Tên bàn tối đa 50 ký tự.");
                Txt_TenBan.Focus();
                return;
            }
            if (string.IsNullOrEmpty(khuVuc))
            {
                HienLoiModal("Vui lòng nhập khu vực.");
                Txt_KhuVuc.Focus();
                return;
            }
            if (khuVuc.Length > 50)
            {
                HienLoiModal("Khu vực tối đa 50 ký tự.");
                Txt_KhuVuc.Focus();
                return;
            }

            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();

                    // Kiểm tra không trùng TenBan với các bàn DaXoa = 0
                    string sqlTrung = @"
                        SELECT COUNT(1)
                        FROM Ban
                        WHERE DaXoa = 0
                          AND LOWER(LTRIM(RTRIM(TenBan))) = LOWER(@TenBan)" +
                        (laCapNhat ? " AND MaBan <> @MaBan" : "");

                    using (var cmdTrung = new SqlCommand(sqlTrung, conn))
                    {
                        cmdTrung.Parameters.Add("@TenBan", SqlDbType.NVarChar, 50).Value = tenBan;
                        if (laCapNhat)
                            cmdTrung.Parameters.Add("@MaBan", SqlDbType.Int).Value = maBan;

                        if (Convert.ToInt32(cmdTrung.ExecuteScalar()) > 0)
                        {
                            HienLoiModal("Tên bàn \"" + tenBan + "\" đã tồn tại. Vui lòng nhập tên khác.");
                            Txt_TenBan.Focus();
                            return;
                        }
                    }

                    if (!laCapNhat)
                    {
                        // MaQR tự sinh bằng DEFAULT NEWID(), TrangThai mặc định 'Trong', DaXoa = 0
                        using (var cmdIns = new SqlCommand(@"
                            INSERT INTO Ban (TenBan, KhuVuc, TrangThai, DaXoa)
                            VALUES (@TenBan, @KhuVuc, N'Trong', 0)", conn))
                        {
                            cmdIns.Parameters.Add("@TenBan", SqlDbType.NVarChar, 50).Value = tenBan;
                            cmdIns.Parameters.Add("@KhuVuc", SqlDbType.NVarChar, 50).Value = khuVuc;
                            cmdIns.ExecuteNonQuery();
                        }

                        DatLaiFormModal();
                        Pnl_ModalBan.Visible = false;
                        LoadThongKe();
                        LoadDanhSachBan();
                        HienThongBao("Đã thêm \"" + tenBan + "\" và tự động sinh mã QR thành công.", true);
                    }
                    else
                    {
                        // Chỉ cập nhật TenBan và KhuVuc, không cho sửa tay MaQR
                        int affected;
                        using (var cmdUpd = new SqlCommand(@"
                            UPDATE Ban
                            SET TenBan = @TenBan, KhuVuc = @KhuVuc
                            WHERE MaBan = @MaBan AND DaXoa = 0", conn))
                        {
                            cmdUpd.Parameters.Add("@TenBan", SqlDbType.NVarChar, 50).Value = tenBan;
                            cmdUpd.Parameters.Add("@KhuVuc", SqlDbType.NVarChar, 50).Value = khuVuc;
                            cmdUpd.Parameters.Add("@MaBan", SqlDbType.Int).Value = maBan;
                            affected = cmdUpd.ExecuteNonQuery();
                        }

                        if (affected == 0)
                        {
                            HienLoiModal("Bàn không còn tồn tại hoặc đã bị xóa.");
                            return;
                        }

                        DatLaiFormModal();
                        Pnl_ModalBan.Visible = false;
                        LoadThongKe();
                        LoadDanhSachBan();
                        HienThongBao("Đã cập nhật thông tin \"" + tenBan + "\" thành công.", true);
                    }
                }
            }
            catch (SqlException ex)
            {
                HienLoiModal("Lỗi cơ sở dữ liệu: " + ex.Message);
            }
        }

        // ==================== THÔNG BÁO ====================
        private void Alert(string message)
        {
            string safe = (message ?? "").Replace("\\", "\\\\").Replace("'", "\\'").Replace("\r", "").Replace("\n", " ");
            ScriptManager.RegisterStartupScript(this, GetType(), "alert_" + Guid.NewGuid().ToString("N"), "alert('" + safe + "');", true);
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            Pnl_ThongBao.Visible = true;
            Pnl_ThongBao.CssClass = thanhCong
                ? "rounded-xl px-4 py-3 text-sm font-semibold flex items-center justify-between gap-3 bg-emerald-50 border border-emerald-200 text-emerald-800"
                : "rounded-xl px-4 py-3 text-sm font-semibold flex items-center justify-between gap-3 bg-red-50 border border-red-200 text-error";
            Lit_ThongBaoIcon.Text = thanhCong ? "check_circle" : "error";
            Lit_ThongBao.Text = Server.HtmlEncode(noiDung);
        }

        private void HienLoiModal(string noiDung)
        {
            Pnl_ModalError.Visible = true;
            Lit_ModalError.Text = Server.HtmlEncode(noiDung);
        }

        protected void Btn_DongThongBao_Click(object sender, EventArgs e)
        {
            Pnl_ThongBao.Visible = false;
        }
    }
}

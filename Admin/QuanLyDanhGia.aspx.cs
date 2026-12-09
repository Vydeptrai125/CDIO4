using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace BunDauQR.Admin
{
    public partial class QuanLyDanhGia : System.Web.UI.Page
    {
        private string ConnectionString => XuLy.ConnStr;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                try
                {
                    XuLy.DamBaoCauTrucDanhGia();
                    LoadThongKe();
                    LoadDanhSachDanhGia();
                }
                catch (SqlException ex)
                {
                    Alert("Không thể tải dữ liệu đánh giá: " + ex.Message);
                }
            }
        }

        // ==================== HELPER HIỂN THỊ SAO ====================
        protected string RenderSaoHtml(object soSaoObj)
        {
            if (soSaoObj == null || soSaoObj == DBNull.Value)
                return "<span class='inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-surface-container-low text-on-surface-variant'>Chỉ bình luận</span>";

            int sao = Convert.ToInt32(soSaoObj);
            var sb = new StringBuilder();
            sb.Append("<div class='inline-flex items-center gap-0.5' title='" + sao + " / 5 sao'>");
            for (int i = 1; i <= 5; i++)
            {
                if (i <= sao)
                    sb.Append("<span class='material-symbols-outlined text-[18px] text-amber-500 star-filled'>star</span>");
                else
                    sb.Append("<span class='material-symbols-outlined text-[18px] text-outline-variant'>star</span>");
            }
            sb.Append("<span class='ml-1 text-xs font-bold text-on-surface tabular-nums'>" + sao + "/5</span>");
            sb.Append("</div>");
            return sb.ToString();
        }

        // ==================== TẢI DỮ LIỆU ====================
        private void LoadThongKe()
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT
                    COUNT(*) AS Tong,
                    SUM(CASE WHEN TrangThai = N'HienThi' THEN 1 ELSE 0 END) AS DangHienThi,
                    SUM(CASE WHEN TrangThai = N'An' THEN 1 ELSE 0 END) AS DangAn,
                    AVG(CASE WHEN TrangThai = N'HienThi' THEN CAST(SoSao AS DECIMAL(5,2)) END) AS DiemTB
                FROM dbo.DanhGia", conn))
            {
                conn.Open();
                using (var rd = cmd.ExecuteReader())
                {
                    if (rd.Read())
                    {
                        Lit_TongDanhGia.Text = (rd["Tong"] == DBNull.Value ? 0 : Convert.ToInt32(rd["Tong"])).ToString();
                        Lit_DangHienThi.Text = (rd["DangHienThi"] == DBNull.Value ? 0 : Convert.ToInt32(rd["DangHienThi"])).ToString();
                        Lit_DangAn.Text = (rd["DangAn"] == DBNull.Value ? 0 : Convert.ToInt32(rd["DangAn"])).ToString();
                        Lit_DiemTB.Text = rd["DiemTB"] == DBNull.Value
                            ? "0,0"
                            : Convert.ToDecimal(rd["DiemTB"]).ToString("0.0", CultureInfo.GetCultureInfo("vi-VN"));
                    }
                }
            }
        }

        private void LoadDanhSachDanhGia()
        {
            string tuKhoa = (Txt_TimKiem.Text ?? "").Trim();
            string trangThai = (Ddl_LocTrangThai.SelectedValue ?? "").Trim();
            string locSaoStr = (Ddl_LocSao.SelectedValue ?? "").Trim();

            int locSao = -1; // -1: tất cả, 0: chỉ bình luận (SoSao IS NULL), 1..5: số sao tương ứng
            if (!string.IsNullOrEmpty(locSaoStr))
                int.TryParse(locSaoStr, out locSao);

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT g.MaDanhGia, g.MaDonHang, g.TenKhachHang, g.SoSao, g.NoiDung, g.ThoiGian, g.TrangThai,
                       g.PhanHoi, g.ThoiGianPhanHoi,
                       b.TenBan, b.KhuVuc,
                       COALESCE(tk.HoTen, N'Quản trị viên') AS TenAdminPhanHoi
                FROM dbo.DanhGia g
                INNER JOIN dbo.DonHang d ON d.MaDonHang = g.MaDonHang
                INNER JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
                INNER JOIN dbo.Ban b ON b.MaBan = p.MaBan
                LEFT JOIN dbo.TaiKhoan tk ON tk.MaTaiKhoan = g.MaAdminPhanHoi
                WHERE (@TrangThai = N'' OR g.TrangThai = @TrangThai)
                  AND (
                        @LocSao = -1
                        OR (@LocSao = 0 AND g.SoSao IS NULL)
                        OR (@LocSao BETWEEN 1 AND 5 AND g.SoSao = @LocSao)
                  )
                  AND (
                        @TuKhoa = N''
                        OR ISNULL(g.TenKhachHang, N'') LIKE N'%' + @TuKhoa + N'%'
                        OR ISNULL(g.NoiDung, N'') LIKE N'%' + @TuKhoa + N'%'
                        OR ISNULL(g.PhanHoi, N'') LIKE N'%' + @TuKhoa + N'%'
                        OR b.TenBan LIKE N'%' + @TuKhoa + N'%'
                        OR CAST(g.MaDonHang AS NVARCHAR(20)) LIKE N'%' + REPLACE(@TuKhoa, N'#', N'') + N'%'
                  )
                ORDER BY g.ThoiGian DESC, g.MaDanhGia DESC", conn))
            {
                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 20).Value = trangThai;
                cmd.Parameters.Add("@LocSao", SqlDbType.Int).Value = locSao;
                cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 150).Value = tuKhoa;

                using (var da = new SqlDataAdapter(cmd))
                {
                    var dt = new DataTable();
                    da.Fill(dt);
                    Gv_DanhGia.DataSource = dt;
                    Gv_DanhGia.DataBind();
                    Lit_KetQuaLoc.Text = dt.Rows.Count.ToString();
                }
            }
        }

        // ==================== LỌC & TÌM KIẾM ====================
        protected void BoLoc_Changed(object sender, EventArgs e)
        {
            LoadDanhSachDanhGia();
        }

        protected void Btn_TimKiem_Click(object sender, EventArgs e)
        {
            LoadDanhSachDanhGia();
        }

        protected void Btn_DatLaiLoc_Click(object sender, EventArgs e)
        {
            Txt_TimKiem.Text = "";
            if (Ddl_LocSao.Items.Count > 0) Ddl_LocSao.SelectedIndex = 0;
            if (Ddl_LocTrangThai.Items.Count > 0) Ddl_LocTrangThai.SelectedIndex = 0;
            LoadDanhSachDanhGia();
        }

        // ==================== THAO TÁC TRÊN ĐÁNH GIÁ (XEM / ẨN-HIỆN / XÓA) ====================
        protected void Gv_DanhGia_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int maDanhGia;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maDanhGia) || maDanhGia <= 0)
                return;

            if (e.CommandName == "XemChiTiet")
            {
                MoModalChiTiet(maDanhGia);
            }
            else if (e.CommandName == "AnHien")
            {
                ChuyenTrangThaiAnHien(maDanhGia);
            }
            else if (e.CommandName == "XoaDanhGia")
            {
                XoaDanhGia(maDanhGia);
            }
        }

        private void MoModalChiTiet(int maDanhGia)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT g.MaDanhGia, g.MaDonHang, g.TenKhachHang, g.SoSao, g.NoiDung, g.ThoiGian, g.TrangThai, g.PhanHoi,
                       b.TenBan, b.KhuVuc
                FROM dbo.DanhGia g
                INNER JOIN dbo.DonHang d ON d.MaDonHang = g.MaDonHang
                INNER JOIN dbo.PhienBan p ON p.MaPhien = d.MaPhien
                INNER JOIN dbo.Ban b ON b.MaBan = p.MaBan
                WHERE g.MaDanhGia = @MaDG", conn))
            {
                cmd.Parameters.Add("@MaDG", SqlDbType.Int).Value = maDanhGia;
                conn.Open();
                using (var rd = cmd.ExecuteReader())
                {
                    if (!rd.Read())
                    {
                        Alert("Không tìm thấy đánh giá này!");
                        LoadThongKe();
                        LoadDanhSachDanhGia();
                        return;
                    }

                    Hf_MaDanhGia.Value = rd["MaDanhGia"].ToString();
                    Lit_CtMaDanhGia.Text = rd["MaDanhGia"].ToString();
                    Lit_CtTenKhach.Text = rd["TenKhachHang"] == DBNull.Value || string.IsNullOrWhiteSpace(rd["TenKhachHang"].ToString())
                        ? "Khách hàng"
                        : Server.HtmlEncode(rd["TenKhachHang"].ToString());
                    Lit_CtMaDon.Text = rd["MaDonHang"].ToString();
                    Lit_CtBan.Text = Server.HtmlEncode(rd["TenBan"] + " • " + rd["KhuVuc"]);
                    Lit_CtThoiGian.Text = string.Format("{0:dd/MM/yyyy HH:mm:ss}", rd["ThoiGian"]);
                    Lit_CtTrangThai.Text = Convert.ToString(rd["TrangThai"]) == "HienThi" ? "Đang hiển thị" : "Đang ẩn";
                    Lit_CtSao.Text = RenderSaoHtml(rd["SoSao"]);
                    Lit_CtNoiDung.Text = rd["NoiDung"] == DBNull.Value || string.IsNullOrWhiteSpace(rd["NoiDung"].ToString())
                        ? "<span class='italic text-on-surface-variant/70'>(Không có nội dung bình luận)</span>"
                        : Server.HtmlEncode(rd["NoiDung"].ToString());
                    Txt_PhanHoi.Text = rd["PhanHoi"] == DBNull.Value ? "" : rd["PhanHoi"].ToString();

                    Pnl_ModalChiTiet.Visible = true;
                }
            }
        }

        private void ChuyenTrangThaiAnHien(int maDanhGia)
        {
            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();

                    // Kiểm tra trạng thái hiện tại trong CSDL (theo luồng UC015)
                    string trangThaiHienTai = null;
                    using (var cmdGet = new SqlCommand("SELECT TrangThai FROM dbo.DanhGia WHERE MaDanhGia = @MaDG", conn))
                    {
                        cmdGet.Parameters.Add("@MaDG", SqlDbType.Int).Value = maDanhGia;
                        object res = cmdGet.ExecuteScalar();
                        if (res != null && res != DBNull.Value)
                            trangThaiHienTai = Convert.ToString(res).Trim();
                    }

                    if (trangThaiHienTai == null)
                    {
                        Alert("Đánh giá không tồn tại hoặc đã bị xóa!");
                        LoadThongKe();
                        LoadDanhSachDanhGia();
                        return;
                    }

                    string trangThaiMoi = string.Equals(trangThaiHienTai, "HienThi", StringComparison.OrdinalIgnoreCase)
                        ? "An"
                        : "HienThi";

                    using (var cmdUpd = new SqlCommand("UPDATE dbo.DanhGia SET TrangThai = @TrangThai WHERE MaDanhGia = @MaDG", conn))
                    {
                        cmdUpd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 20).Value = trangThaiMoi;
                        cmdUpd.Parameters.Add("@MaDG", SqlDbType.Int).Value = maDanhGia;
                        cmdUpd.ExecuteNonQuery();
                    }
                }

                LoadThongKe();
                LoadDanhSachDanhGia();
            }
            catch (SqlException ex)
            {
                Alert("Lỗi cập nhật trạng thái đánh giá: " + ex.Message);
            }
        }

        private void XoaDanhGia(int maDanhGia)
        {
            try
            {
                int affected;
                using (var conn = new SqlConnection(ConnectionString))
                using (var cmd = new SqlCommand("DELETE FROM dbo.DanhGia WHERE MaDanhGia = @MaDG", conn))
                {
                    cmd.Parameters.Add("@MaDG", SqlDbType.Int).Value = maDanhGia;
                    conn.Open();
                    affected = cmd.ExecuteNonQuery();
                }

                if (affected == 0)
                    Alert("Đánh giá không tồn tại hoặc đã bị xóa trước đó.");

                LoadThongKe();
                LoadDanhSachDanhGia();
            }
            catch (SqlException ex)
            {
                Alert("Lỗi khi xóa đánh giá: " + ex.Message);
            }
        }

        // ==================== LƯU PHẢN HỒI ADMIN ====================
        protected void Btn_LuuPhanHoi_Click(object sender, EventArgs e)
        {
            int maDanhGia;
            if (!int.TryParse(Hf_MaDanhGia.Value, out maDanhGia) || maDanhGia <= 0)
                return;

            string phanHoi = (Txt_PhanHoi.Text ?? "").Trim();
            if (phanHoi.Length > 500)
            {
                Alert("Phản hồi tối đa 500 ký tự!");
                return;
            }

            try
            {
                object maAdmin = Session["MaTaiKhoan"] ?? (object)DBNull.Value;
                bool coPhanHoi = phanHoi.Length > 0;

                using (var conn = new SqlConnection(ConnectionString))
                using (var cmd = new SqlCommand(@"
                    UPDATE dbo.DanhGia
                    SET PhanHoi = @PhanHoi,
                        ThoiGianPhanHoi = CASE WHEN @PhanHoi IS NULL THEN NULL ELSE CURRENT_TIMESTAMP END,
                        MaAdminPhanHoi = CASE WHEN @PhanHoi IS NULL THEN NULL ELSE @MaAdmin END
                    WHERE MaDanhGia = @MaDG", conn))
                {
                    cmd.Parameters.Add("@PhanHoi", SqlDbType.NVarChar, 500).Value = coPhanHoi ? (object)phanHoi : DBNull.Value;
                    cmd.Parameters.Add("@MaAdmin", SqlDbType.Int).Value = maAdmin;
                    cmd.Parameters.Add("@MaDG", SqlDbType.Int).Value = maDanhGia;
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                Pnl_ModalChiTiet.Visible = false;
                LoadThongKe();
                LoadDanhSachDanhGia();
                Alert(coPhanHoi ? "Đã lưu phản hồi thành công!" : "Đã gỡ phản hồi khỏi đánh giá.");
            }
            catch (SqlException ex)
            {
                Alert("Lỗi khi lưu phản hồi: " + ex.Message);
            }
        }

        protected void Btn_DongModal_Click(object sender, EventArgs e)
        {
            Pnl_ModalChiTiet.Visible = false;
        }

        private void Alert(string message)
        {
            string safe = (message ?? "").Replace("\\", "\\\\").Replace("'", "\\'").Replace("\r", "").Replace("\n", " ");
            ScriptManager.RegisterStartupScript(this, GetType(), "alert_" + Guid.NewGuid().ToString("N"), "alert('" + safe + "');", true);
        }
    }
}

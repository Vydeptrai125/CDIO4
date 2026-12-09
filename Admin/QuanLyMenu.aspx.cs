using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace BunDauQR.Admin
{
    public partial class QuanLyMenu : System.Web.UI.Page
    {
        private const int MaxImageBytes = 5 * 1024 * 1024; // 5MB
        private static readonly HashSet<string> AllowedExtensions = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            ".jpg", ".jpeg", ".png", ".webp", ".gif"
        };

        private string ConnectionString => XuLy.ConnStr;

        protected void Page_Load(object sender, EventArgs e)
        {
            // TODO: Bật lại kiểm tra phân quyền đăng nhập Admin khi hoàn thiện chức năng đăng nhập
            // if (!KiemTraQuyenAdmin())
            // {
            //     Response.Redirect("~/KH/Menu.aspx", false);
            //     Context.ApplicationInstance.CompleteRequest();
            //     return;
            // }

            XuLy.DamBaoCauTrucTopping();

            if (Form != null)
                Form.Enctype = "multipart/form-data";

            if (!IsPostBack)
            {
                LoadDanhMucDropdowns();
                LoadThongKe();
                LoadDanhSachMonAn();
            }
        }

        private bool KiemTraQuyenAdmin()
        {
            var master = Master as AdminMaster;
            if (master != null)
                return master.KiemTraQuyenAdmin();

            bool daDangNhap = Session["TenDangNhap"] != null || Session["Admin"] != null;
            if (!daDangNhap)
                return false;

            string vaiTro = Convert.ToString(Session["VaiTro"] ?? "").Trim();
            return string.IsNullOrEmpty(vaiTro) || vaiTro.Equals("Admin", StringComparison.OrdinalIgnoreCase);
        }

        // ==================== HIỂN THỊ ẢNH ====================
        protected string LayDuongDanAnh(object hinhAnhObj)
        {
            string fallback = "data:image/svg+xml;utf8," + Server.UrlEncode(
                "<svg xmlns='http://www.w3.org/2000/svg' width='200' height='200' viewBox='0 0 200 200'>" +
                "<rect width='200' height='200' fill='#f6f3f2'/>" +
                "<text x='50%' y='50%' dominant-baseline='middle' text-anchor='middle' fill='#850024' font-family='sans-serif' font-size='16' font-weight='bold'>Chưa có ảnh</text>" +
                "</svg>");

            string img = hinhAnhObj == null || hinhAnhObj == DBNull.Value ? "" : hinhAnhObj.ToString().Trim();
            if (string.IsNullOrEmpty(img))
                return fallback;

            if (img.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                img.StartsWith("https://", StringComparison.OrdinalIgnoreCase) ||
                img.StartsWith("data:", StringComparison.OrdinalIgnoreCase))
                return img;

            string virtualPath = (img.StartsWith("~/") || img.StartsWith("/")) ? img : "~/Images/MonAn/" + img;
            try
            {
                if (File.Exists(Server.MapPath(virtualPath)))
                    return ResolveUrl(virtualPath);

                string fileName = Path.GetFileName(img.Replace('\\', '/'));
                string altImg = "~/img/" + fileName;
                if (File.Exists(Server.MapPath(altImg)))
                    return ResolveUrl(altImg);

                string altMonAn = "~/Images/MonAn/" + fileName;
                if (File.Exists(Server.MapPath(altMonAn)))
                    return ResolveUrl(altMonAn);
            }
            catch
            {
                return fallback;
            }

            return fallback;
        }

        // ==================== TẢI DỮ LIỆU ====================
        private void LoadDanhMucDropdowns()
        {
            string selectedFilter = Ddl_LocDanhMuc.SelectedValue;
            string selectedForm = Ddl_DanhMuc.SelectedValue;

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand("SELECT MaDanhMuc, TenDanhMuc FROM DanhMuc ORDER BY MaDanhMuc ASC", conn))
            using (var da = new SqlDataAdapter(cmd))
            {
                var dt = new DataTable();
                da.Fill(dt);

                Ddl_LocDanhMuc.DataSource = dt;
                Ddl_LocDanhMuc.DataTextField = "TenDanhMuc";
                Ddl_LocDanhMuc.DataValueField = "MaDanhMuc";
                Ddl_LocDanhMuc.DataBind();
                Ddl_LocDanhMuc.Items.Insert(0, new ListItem("-- Tất cả danh mục --", "0"));

                if (!string.IsNullOrEmpty(selectedFilter) && Ddl_LocDanhMuc.Items.FindByValue(selectedFilter) != null)
                    Ddl_LocDanhMuc.SelectedValue = selectedFilter;

                Ddl_DanhMuc.DataSource = dt;
                Ddl_DanhMuc.DataTextField = "TenDanhMuc";
                Ddl_DanhMuc.DataValueField = "MaDanhMuc";
                Ddl_DanhMuc.DataBind();

                if (!string.IsNullOrEmpty(selectedForm) && Ddl_DanhMuc.Items.FindByValue(selectedForm) != null)
                    Ddl_DanhMuc.SelectedValue = selectedForm;
            }
        }

        private void LoadThongKe()
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT
                    COUNT(*) AS TongMon,
                    SUM(CASE WHEN HetMon = 0 THEN 1 ELSE 0 END) AS ConMon,
                    SUM(CASE WHEN HetMon = 1 THEN 1 ELSE 0 END) AS HetMon
                FROM MonAn
                WHERE DaXoa = 0", conn))
            {
                conn.Open();
                using (var rd = cmd.ExecuteReader())
                {
                    if (rd.Read())
                    {
                        Lit_TongMon.Text = (rd["TongMon"] == DBNull.Value ? 0 : Convert.ToInt32(rd["TongMon"])).ToString();
                        Lit_ConMon.Text = (rd["ConMon"] == DBNull.Value ? 0 : Convert.ToInt32(rd["ConMon"])).ToString();
                        Lit_HetMon.Text = (rd["HetMon"] == DBNull.Value ? 0 : Convert.ToInt32(rd["HetMon"])).ToString();
                    }
                }
            }
        }

        private void LoadDanhSachMonAn()
        {
            int maDanhMuc = 0;
            int.TryParse(Ddl_LocDanhMuc.SelectedValue, out maDanhMuc);

            string tuKhoa = (Txt_TimKiem.Text ?? "").Trim();
            string trangThaiStr = Ddl_LocTrangThai.SelectedValue;
            object hetMonParam = DBNull.Value;
            if (trangThaiStr == "0") hetMonParam = false;
            else if (trangThaiStr == "1") hetMonParam = true;

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT m.MaMon, m.MaDanhMuc, d.TenDanhMuc, m.TenMon, m.Gia, m.HetMon, m.MaTopping,
                       CASE WHEN m.MaTopping IS NULL THEN m.HinhAnh ELSE t.HinhAnh END AS HinhAnh
                FROM MonAn m
                INNER JOIN DanhMuc d ON m.MaDanhMuc = d.MaDanhMuc
                LEFT JOIN Topping t ON t.MaTopping = m.MaTopping
                WHERE m.DaXoa = 0
                  AND (@MaDanhMuc = 0 OR m.MaDanhMuc = @MaDanhMuc)
                  AND (@TuKhoa = N'' OR m.TenMon LIKE N'%' + @TuKhoa + N'%')
                  AND (@HetMon IS NULL OR m.HetMon = @HetMon)
                ORDER BY m.MaDanhMuc ASC, m.MaMon DESC", conn))
            {
                cmd.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDanhMuc;
                cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 150).Value = tuKhoa;
                cmd.Parameters.Add("@HetMon", SqlDbType.Bit).Value = hetMonParam;

                using (var da = new SqlDataAdapter(cmd))
                {
                    var dt = new DataTable();
                    da.Fill(dt);
                    Gv_MonAn.DataSource = dt;
                    Gv_MonAn.DataBind();
                    Lit_KetQuaLoc.Text = dt.Rows.Count.ToString();
                }
            }
        }

        // ==================== BỘ LỌC & TÌM KIẾM ====================
        protected void BoLoc_Changed(object sender, EventArgs e)
        {
            LoadDanhSachMonAn();
        }

        protected void Btn_TimKiem_Click(object sender, EventArgs e)
        {
            LoadDanhSachMonAn();
        }

        protected void Btn_DatLaiLoc_Click(object sender, EventArgs e)
        {
            Txt_TimKiem.Text = "";
            if (Ddl_LocDanhMuc.Items.Count > 0) Ddl_LocDanhMuc.SelectedIndex = 0;
            if (Ddl_LocTrangThai.Items.Count > 0) Ddl_LocTrangThai.SelectedIndex = 0;
            LoadDanhSachMonAn();
        }

        // ==================== MỞ / ĐÓNG MODAL ====================
        protected void Btn_MoModalThem_Click(object sender, EventArgs e)
        {
            LoadDanhMucDropdowns();
            DatLaiFormModal();

            if (Ddl_LocDanhMuc.SelectedValue != "0" && Ddl_DanhMuc.Items.FindByValue(Ddl_LocDanhMuc.SelectedValue) != null)
                Ddl_DanhMuc.SelectedValue = Ddl_LocDanhMuc.SelectedValue;

            Lit_TieuDeModal.Text = "Thêm Món Ăn Mới";
            Lit_NutLuu.Text = "Thêm món ăn";
            Pnl_ModalMon.Visible = true;
            Txt_TenMon.Focus();
        }

        protected void Btn_DongModal_Click(object sender, EventArgs e)
        {
            DatLaiFormModal();
            Pnl_ModalMon.Visible = false;
        }

        private void DatLaiFormModal()
        {
            Hf_MaMon.Value = "";
            Hf_HinhAnhCu.Value = "";
            Txt_TenMon.Text = "";
            Txt_Gia.Text = "";
            Ddl_TrangThai.SelectedValue = "0";
            Pnl_AnhHienTai.Visible = false;
            Pnl_ModalError.Visible = false;
            Lit_ModalError.Text = "";
        }

        // ==================== THAO TÁC TRÊN BẢNG ====================
        protected void Gv_MonAn_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int maMon;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maMon) || maMon <= 0)
                return;

            if (e.CommandName == "SuaMon")
            {
                MoModalSua(maMon);
            }
            else if (e.CommandName == "XoaMon")
            {
                XoaMemMon(maMon);
            }
            else if (e.CommandName == "DoiTrangThai")
            {
                ChuyenTrangThaiMon(maMon);
            }
        }

        private void MoModalSua(int maMon)
        {
            LoadDanhMucDropdowns();
            DatLaiFormModal();

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(@"
                SELECT m.MaMon, m.MaDanhMuc, m.TenMon, m.Gia, m.HetMon,
                       CASE WHEN m.MaTopping IS NULL THEN m.HinhAnh ELSE t.HinhAnh END AS HinhAnh
                FROM MonAn m
                LEFT JOIN Topping t ON t.MaTopping = m.MaTopping
                WHERE m.MaMon = @MaMon AND m.DaXoa = 0", conn))
            {
                cmd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                conn.Open();
                using (var rd = cmd.ExecuteReader())
                {
                    if (!rd.Read())
                    {
                        HienThongBao("Không tìm thấy món ăn hoặc món đã bị xóa.", false);
                        LoadThongKe();
                        LoadDanhSachMonAn();
                        return;
                    }

                    Hf_MaMon.Value = rd["MaMon"].ToString();
                    Txt_TenMon.Text = Convert.ToString(rd["TenMon"]);
                    Txt_Gia.Text = Convert.ToDecimal(rd["Gia"]).ToString("0", CultureInfo.InvariantCulture);

                    string maDm = rd["MaDanhMuc"].ToString();
                    if (Ddl_DanhMuc.Items.FindByValue(maDm) != null)
                        Ddl_DanhMuc.SelectedValue = maDm;

                    bool hetMon = Convert.ToBoolean(rd["HetMon"]);
                    Ddl_TrangThai.SelectedValue = hetMon ? "1" : "0";

                    string hinhAnh = rd["HinhAnh"] == DBNull.Value ? "" : rd["HinhAnh"].ToString().Trim();
                    Hf_HinhAnhCu.Value = hinhAnh;

                    if (!string.IsNullOrEmpty(hinhAnh))
                    {
                        Pnl_AnhHienTai.Visible = true;
                        Img_AnhHienTai.ImageUrl = LayDuongDanAnh(hinhAnh);
                        Lit_TenAnhHienTai.Text = Server.HtmlEncode(hinhAnh);
                    }
                }
            }

            Lit_TieuDeModal.Text = "Chỉnh Sửa Thông Tin Món Ăn";
            Lit_NutLuu.Text = "Lưu cập nhật";
            Pnl_ModalMon.Visible = true;
            Txt_TenMon.Focus();
        }

        private void ChuyenTrangThaiMon(int maMon)
        {
            try
            {
                int affected;
                using (var conn = new SqlConnection(ConnectionString))
                using (var cmd = new SqlCommand(@"
                    UPDATE MonAn
                    SET HetMon = CASE WHEN HetMon = 1 THEN 0 ELSE 1 END
                    WHERE MaMon = @MaMon AND DaXoa = 0", conn))
                {
                    cmd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                    conn.Open();
                    affected = cmd.ExecuteNonQuery();
                }

                if (affected > 0)
                    HienThongBao("Đã cập nhật trạng thái món ăn thành công.", true);
                else
                    HienThongBao("Không tìm thấy món ăn để cập nhật trạng thái.", false);

                LoadThongKe();
                LoadDanhSachMonAn();
            }
            catch (SqlException ex)
            {
                HienThongBao("Lỗi cập nhật trạng thái: " + ex.Message, false);
            }
        }

        private void XoaMemMon(int maMon)
        {
            try
            {
                int affected;
                using (var conn = new SqlConnection(ConnectionString))
                using (var cmd = new SqlCommand("UPDATE MonAn SET DaXoa = 1 WHERE MaMon = @MaMon AND DaXoa = 0", conn))
                {
                    cmd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                    conn.Open();
                    affected = cmd.ExecuteNonQuery();
                }

                if (affected > 0)
                    Pnl_ThongBao.Visible = false;
                else
                    HienThongBao("Món ăn không tồn tại hoặc đã được xóa trước đó.", false);

                LoadThongKe();
                LoadDanhSachMonAn();
            }
            catch (SqlException ex)
            {
                HienThongBao("Lỗi khi xóa món ăn: " + ex.Message, false);
            }
        }

        // ==================== THÊM / CẬP NHẬT MÓN ====================
        protected void Btn_LuuMon_Click(object sender, EventArgs e)
        {
            Pnl_ModalMon.Visible = true;
            Pnl_ModalError.Visible = false;

            int maMon = 0;
            bool laCapNhat = int.TryParse(Hf_MaMon.Value, out maMon) && maMon > 0;

            string tenMon = (Txt_TenMon.Text ?? "").Trim();
            if (string.IsNullOrEmpty(tenMon))
            {
                HienLoiModal("Vui lòng nhập tên món ăn.");
                Txt_TenMon.Focus();
                return;
            }
            if (tenMon.Length > 150)
            {
                HienLoiModal("Tên món ăn tối đa 150 ký tự.");
                Txt_TenMon.Focus();
                return;
            }

            int maDanhMuc;
            if (!int.TryParse(Ddl_DanhMuc.SelectedValue, out maDanhMuc) || maDanhMuc <= 0)
            {
                HienLoiModal("Vui lòng chọn danh mục hợp lệ.");
                return;
            }

            decimal gia;
            string rawGia = (Txt_Gia.Text ?? "").Trim();
            if (!decimal.TryParse(rawGia, NumberStyles.Number, CultureInfo.InvariantCulture, out gia) || gia <= 0 || gia > 999999999999m)
            {
                HienLoiModal("Giá bán phải là số hợp lệ lớn hơn 0.");
                Txt_Gia.Focus();
                return;
            }
            gia = Math.Round(gia, 0, MidpointRounding.AwayFromZero);

            bool hetMon = Ddl_TrangThai.SelectedValue == "1";

            // Xử lý file upload ảnh (nếu có chọn)
            string hinhAnhLuu = string.IsNullOrWhiteSpace(Hf_HinhAnhCu.Value) ? null : Hf_HinhAnhCu.Value.Trim();
            if (Fu_HinhAnh.HasFile)
            {
                string ext = Path.GetExtension(Fu_HinhAnh.FileName ?? "");
                if (string.IsNullOrEmpty(ext) || !AllowedExtensions.Contains(ext))
                {
                    HienLoiModal("Định dạng ảnh không hợp lệ. Chỉ chấp nhận JPG, JPEG, PNG, WEBP hoặc GIF.");
                    return;
                }
                if (Fu_HinhAnh.PostedFile == null || Fu_HinhAnh.PostedFile.ContentLength <= 0 || Fu_HinhAnh.PostedFile.ContentLength > MaxImageBytes)
                {
                    HienLoiModal("Dung lượng ảnh không hợp lệ (tối đa 5MB).");
                    return;
                }

                try
                {
                    string folder = Server.MapPath("~/Images/MonAn/");
                    if (!Directory.Exists(folder))
                        Directory.CreateDirectory(folder);

                    string fileName = "mon_" + DateTime.Now.Ticks + ext.ToLowerInvariant();
                    Fu_HinhAnh.SaveAs(Path.Combine(folder, fileName));
                    hinhAnhLuu = fileName;
                }
                catch (Exception ex)
                {
                    HienLoiModal("Không thể lưu file ảnh tải lên: " + ex.Message);
                    return;
                }
            }

            try
            {
                using (var conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();

                    // Kiểm tra danh mục tồn tại
                    using (var cmdCheckDm = new SqlCommand("SELECT COUNT(1) FROM DanhMuc WHERE MaDanhMuc = @MaDanhMuc", conn))
                    {
                        cmdCheckDm.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDanhMuc;
                        if (Convert.ToInt32(cmdCheckDm.ExecuteScalar()) == 0)
                        {
                            HienLoiModal("Danh mục đã chọn không còn tồn tại.");
                            return;
                        }
                    }

                    // Kiểm tra trùng tên món trong các món chưa xóa (DaXoa = 0)
                    string sqlCheckTrung = @"
                        SELECT COUNT(1)
                        FROM MonAn
                        WHERE DaXoa = 0
                          AND LOWER(LTRIM(RTRIM(TenMon))) = LOWER(@TenMon)" +
                        (laCapNhat ? " AND MaMon <> @MaMon" : "");

                    using (var cmdTrung = new SqlCommand(sqlCheckTrung, conn))
                    {
                        cmdTrung.Parameters.Add("@TenMon", SqlDbType.NVarChar, 150).Value = tenMon;
                        if (laCapNhat)
                            cmdTrung.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;

                        if (Convert.ToInt32(cmdTrung.ExecuteScalar()) > 0)
                        {
                            HienLoiModal("Tên món \"" + tenMon + "\" đã tồn tại trong thực đơn. Vui lòng nhập tên khác.");
                            Txt_TenMon.Focus();
                            return;
                        }
                    }

                    if (!laCapNhat)
                    {
                        using (var cmdIns = new SqlCommand(@"
                            INSERT INTO MonAn (MaDanhMuc, TenMon, Gia, HinhAnh, HetMon, DaXoa)
                            VALUES (@MaDanhMuc, @TenMon, @Gia, @HinhAnh, @HetMon, 0)", conn))
                        {
                            cmdIns.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDanhMuc;
                            cmdIns.Parameters.Add("@TenMon", SqlDbType.NVarChar, 150).Value = tenMon;
                            cmdIns.Parameters.Add("@Gia", SqlDbType.Decimal).Value = gia;
                            cmdIns.Parameters.Add("@HinhAnh", SqlDbType.NVarChar, 255).Value = (object)hinhAnhLuu ?? DBNull.Value;
                            cmdIns.Parameters.Add("@HetMon", SqlDbType.Bit).Value = hetMon;
                            cmdIns.ExecuteNonQuery();
                        }

                        DatLaiFormModal();
                        Pnl_ModalMon.Visible = false;
                        LoadThongKe();
                        LoadDanhSachMonAn();
                        HienThongBao("Đã thêm món \"" + tenMon + "\" vào thực đơn thành công.", true);
                    }
                    else
                    {
                        using (var tx = conn.BeginTransaction())
                        {
                            try
                            {
                                object maToppingObj = null;
                                using (var cmdGetTp = new SqlCommand("SELECT MaTopping FROM MonAn WHERE MaMon = @MaMon AND DaXoa = 0", conn, tx))
                                {
                                    cmdGetTp.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                                    maToppingObj = cmdGetTp.ExecuteScalar();
                                }

                                if (maToppingObj == null)
                                {
                                    tx.Rollback();
                                    HienLoiModal("Món ăn không còn tồn tại hoặc đã bị xóa.");
                                    return;
                                }

                                using (var cmdUpd = new SqlCommand(@"
                                    UPDATE MonAn
                                    SET MaDanhMuc = @MaDanhMuc,
                                        TenMon = @TenMon,
                                        Gia = @Gia,
                                        HinhAnh = CASE WHEN MaTopping IS NULL THEN @HinhAnh ELSE HinhAnh END,
                                        HetMon = @HetMon
                                    WHERE MaMon = @MaMon AND DaXoa = 0", conn, tx))
                                {
                                    cmdUpd.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDanhMuc;
                                    cmdUpd.Parameters.Add("@TenMon", SqlDbType.NVarChar, 150).Value = tenMon;
                                    cmdUpd.Parameters.Add("@Gia", SqlDbType.Decimal).Value = gia;
                                    cmdUpd.Parameters.Add("@HinhAnh", SqlDbType.NVarChar, 255).Value = (object)hinhAnhLuu ?? DBNull.Value;
                                    cmdUpd.Parameters.Add("@HetMon", SqlDbType.Bit).Value = hetMon;
                                    cmdUpd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                                    cmdUpd.ExecuteNonQuery();
                                }

                                // Tên, giá và ảnh topping được lưu trong bảng Topping.
                                if (maToppingObj != DBNull.Value)
                                {
                                    string tenTopping = tenMon.Length > 100 ? tenMon.Substring(0, 100) : tenMon;
                                    using (var cmdUpdTp = new SqlCommand(@"
                                        UPDATE Topping
                                        SET TenTopping = @TenTopping, Gia = @Gia, HinhAnh = @HinhAnh
                                        WHERE MaTopping = @MaTopping", conn, tx))
                                    {
                                        cmdUpdTp.Parameters.Add("@TenTopping", SqlDbType.NVarChar, 100).Value = tenTopping;
                                        cmdUpdTp.Parameters.Add("@Gia", SqlDbType.Decimal).Value = gia;
                                        cmdUpdTp.Parameters.Add("@HinhAnh", SqlDbType.NVarChar, 255).Value = (object)hinhAnhLuu ?? DBNull.Value;
                                        cmdUpdTp.Parameters.Add("@MaTopping", SqlDbType.Int).Value = Convert.ToInt32(maToppingObj);
                                        cmdUpdTp.ExecuteNonQuery();
                                    }
                                }

                                tx.Commit();
                            }
                            catch
                            {
                                tx.Rollback();
                                throw;
                            }
                        }

                        DatLaiFormModal();
                        Pnl_ModalMon.Visible = false;
                        LoadThongKe();
                        LoadDanhSachMonAn();
                        HienThongBao("Đã cập nhật món \"" + tenMon + "\" thành công.", true);
                    }
                }
            }
            catch (SqlException ex)
            {
                HienLoiModal("Lỗi cơ sở dữ liệu: " + ex.Message);
            }
        }

        // ==================== THÔNG BÁO ====================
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

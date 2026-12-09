using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace BunDauQR.Admin
{
    public partial class QuanLyDanhMuc : System.Web.UI.Page
    {
        private string ConnectionString => XuLy.ConnStr;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Form != null)
                Form.Enctype = "multipart/form-data";

            // TODO: Bật lại kiểm tra phân quyền đăng nhập Admin khi hoàn thiện chức năng đăng nhập
            // if (Session["TenDangNhap"] == null && Session["Admin"] == null)
            // {
            //     Response.Redirect("~/KH/Menu.aspx", false);
            //     Context.ApplicationInstance.CompleteRequest();
            //     return;
            // }

            if (!IsPostBack)
            {
                Pnl_ModalMon.Visible = false;
                LamMoiForm();
                LamMoiFormMon();
                LoadDanhSach();
                LoadDropdownDanhMuc();
                LoadDanhSachMonAn();
            }
        }

        protected string LayDuongDanAnh(object hinhAnhObj)
        {
            string fallback = "data:image/svg+xml;utf8," + Server.UrlEncode(
                "<svg xmlns='http://www.w3.org/2000/svg' width='200' height='200' viewBox='0 0 200 200'>" +
                "<rect width='200' height='200' fill='#f6f1ef'/>" +
                "<text x='50%' y='50%' dominant-baseline='middle' text-anchor='middle' fill='#850024' font-family='sans-serif' font-size='15' font-weight='bold'>Chưa có ảnh</text>" +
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

        private void LoadDanhSach()
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"
                    SELECT dm.MaDanhMuc, dm.TenDanhMuc, COUNT(m.MaMon) AS SoMon
                    FROM DanhMuc dm
                    LEFT JOIN MonAn m ON dm.MaDanhMuc = m.MaDanhMuc AND m.DaXoa = 0
                    GROUP BY dm.MaDanhMuc, dm.TenDanhMuc
                    ORDER BY dm.MaDanhMuc ASC";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    Gv_DanhSachDanhMuc.DataSource = dt;
                    Gv_DanhSachDanhMuc.DataBind();
                    Lit_TongDM.Text = dt.Rows.Count.ToString();
                }
            }
        }

        private void LoadDropdownDanhMuc()
        {
            string selectedForm = Ddl_DanhMucMon.SelectedValue;
            string selectedFilter = Ddl_LocDanhMuc.SelectedValue;

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = "SELECT MaDanhMuc, TenDanhMuc FROM DanhMuc ORDER BY MaDanhMuc ASC";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    Ddl_DanhMucMon.DataSource = dt;
                    Ddl_DanhMucMon.DataTextField = "TenDanhMuc";
                    Ddl_DanhMucMon.DataValueField = "MaDanhMuc";
                    Ddl_DanhMucMon.DataBind();

                    if (!string.IsNullOrEmpty(selectedForm) && Ddl_DanhMucMon.Items.FindByValue(selectedForm) != null)
                        Ddl_DanhMucMon.SelectedValue = selectedForm;

                    Ddl_LocDanhMuc.DataSource = dt;
                    Ddl_LocDanhMuc.DataTextField = "TenDanhMuc";
                    Ddl_LocDanhMuc.DataValueField = "MaDanhMuc";
                    Ddl_LocDanhMuc.DataBind();
                    Ddl_LocDanhMuc.Items.Insert(0, new ListItem("-- Tất cả danh mục --", "0"));

                    if (!string.IsNullOrEmpty(selectedFilter) && Ddl_LocDanhMuc.Items.FindByValue(selectedFilter) != null)
                        Ddl_LocDanhMuc.SelectedValue = selectedFilter;
                }
            }
        }

        protected void Btn_ThemDanhMuc_Click(object sender, EventArgs e)
        {
            Pnl_ModalMon.Visible = false;
            string tenDM = Txt_TenDanhMuc.Text.Trim();
            if (string.IsNullOrEmpty(tenDM))
            {
                Alert("Vui lòng nhập tên danh mục!");
                Txt_TenDanhMuc.Focus();
                return;
            }

            try
            {
                int newId = 0;
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string query = "INSERT INTO DanhMuc (TenDanhMuc) VALUES (@TenDanhMuc); SELECT CAST(SCOPE_IDENTITY() AS INT);";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.Add("@TenDanhMuc", SqlDbType.NVarChar, 100).Value = tenDM;
                        conn.Open();
                        object res = cmd.ExecuteScalar();
                        if (res != null && res != DBNull.Value) newId = Convert.ToInt32(res);
                    }
                }

                LamMoiForm();
                LoadDanhSach();
                LoadDropdownDanhMuc();

                if (newId > 0 && Ddl_DanhMucMon.Items.FindByValue(newId.ToString()) != null)
                {
                    Ddl_DanhMucMon.SelectedValue = newId.ToString();
                }

                Alert("Đã thêm danh mục mới! Nhấn nút + Món ở dòng danh mục để thêm món ăn.");
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                Alert("Tên danh mục này đã tồn tại!");
            }
            catch (SqlException ex)
            {
                Alert("Lỗi cơ sở dữ liệu: " + ex.Message);
            }
        }

        protected void Btn_CapNhat_Click(object sender, EventArgs e)
        {
            Pnl_ModalMon.Visible = false;
            int maDM;
            if (!int.TryParse(Txt_MaDanhMuc.Text.Trim(), out maDM))
            {
                Alert("Không xác định được mã danh mục cần sửa!");
                return;
            }

            string tenDM = Txt_TenDanhMuc.Text.Trim();
            if (string.IsNullOrEmpty(tenDM))
            {
                Alert("Tên danh mục không được để trống!");
                Txt_TenDanhMuc.Focus();
                return;
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string query = "UPDATE DanhMuc SET TenDanhMuc = @TenDanhMuc WHERE MaDanhMuc = @MaDanhMuc";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.Add("@TenDanhMuc", SqlDbType.NVarChar, 100).Value = tenDM;
                        cmd.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDM;
                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }

                LamMoiForm();
                LoadDanhSach();
                LoadDropdownDanhMuc();
                LoadDanhSachMonAn();
                Alert("Đã cập nhật danh mục thành công!");
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                Alert("Tên danh mục này đã tồn tại!");
            }
            catch (SqlException ex)
            {
                Alert("Lỗi cập nhật: " + ex.Message);
            }
        }

        protected void Btn_LamMoi_Click(object sender, EventArgs e)
        {
            Pnl_ModalMon.Visible = false;
            LamMoiForm();
        }

        private void LamMoiForm()
        {
            Txt_MaDanhMuc.Text = "";
            Txt_TenDanhMuc.Text = "";
            Txt_MaDanhMuc.Enabled = false;
            Btn_ThemDanhMuc.Visible = true;
            Btn_CapNhat.Visible = false;
        }

        protected void Gv_DanhSachDanhMuc_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ThemMonVaoDM")
            {
                string maDM = Convert.ToString(e.CommandArgument);
                LamMoiFormMon();
                Lit_TieuDeModalMon.Text = "Thêm Món Ăn Vào Danh Mục";
                if (Ddl_DanhMucMon.Items.FindByValue(maDM) != null)
                    Ddl_DanhMucMon.SelectedValue = maDM;
                if (Ddl_LocDanhMuc.Items.FindByValue(maDM) != null)
                    Ddl_LocDanhMuc.SelectedValue = maDM;
                LoadDanhSachMonAn();
                Pnl_ModalMon.Visible = true;
                Txt_TenMon.Focus();
            }
            else if (e.CommandName == "Sua")
            {
                Pnl_ModalMon.Visible = false;
                int index;
                if (!int.TryParse(Convert.ToString(e.CommandArgument), out index)) return;
                if (index < 0 || index >= Gv_DanhSachDanhMuc.Rows.Count) return;

                GridViewRow row = Gv_DanhSachDanhMuc.Rows[index];
                Txt_MaDanhMuc.Text = Gv_DanhSachDanhMuc.DataKeys[index].Value.ToString();

                Label lblTen = row.FindControl("LblTenDM") as Label;
                if (lblTen != null)
                    Txt_TenDanhMuc.Text = lblTen.Text;

                Btn_ThemDanhMuc.Visible = false;
                Btn_CapNhat.Visible = true;
                Txt_TenDanhMuc.Focus();
            }
            else if (e.CommandName == "Xoa")
            {
                Pnl_ModalMon.Visible = false;
                int maDM;
                if (!int.TryParse(Convert.ToString(e.CommandArgument), out maDM)) return;

                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    try
                    {
                        using (SqlCommand cmdCheck = new SqlCommand(
                            "SELECT COUNT(1) FROM MonAn WHERE MaDanhMuc = @MaDanhMuc AND ISNULL(DaXoa, 0) = 0", conn))
                        {
                            cmdCheck.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDM;
                            int soMonHoatDong = Convert.ToInt32(cmdCheck.ExecuteScalar());
                            if (soMonHoatDong > 0)
                            {
                                Alert("Không thể xóa! Danh mục này đang có món ăn đang hiển thị.");
                                return;
                            }
                        }

                        using (SqlCommand cmdDelSoft = new SqlCommand(
                            "DELETE FROM MonAn WHERE MaDanhMuc = @MaDanhMuc AND DaXoa = 1", conn))
                        {
                            cmdDelSoft.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDM;
                            cmdDelSoft.ExecuteNonQuery();
                        }

                        using (SqlCommand cmd = new SqlCommand("DELETE FROM DanhMuc WHERE MaDanhMuc = @MaDanhMuc", conn))
                        {
                            cmd.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDM;
                            cmd.ExecuteNonQuery();
                            Alert("Đã xóa danh mục thành công!");
                        }
                    }
                    catch (SqlException ex) when (ex.Number == 547)
                    {
                        Alert("Không thể xóa danh mục vì đang có dữ liệu liên kết (món ăn hoặc hóa đơn) tham chiếu tới danh mục này.");
                    }
                    catch (SqlException ex)
                    {
                        Alert("Lỗi khi xóa: " + ex.Message);
                    }
                }

                LamMoiForm();
                LoadDanhSach();
                LoadDropdownDanhMuc();
                LoadDanhSachMonAn();
            }
        }

        protected void Btn_MoFormThemMon_Click(object sender, EventArgs e)
        {
            LamMoiFormMon();
            Lit_TieuDeModalMon.Text = "Thêm Món Ăn Vào Danh Mục";
            if (Ddl_LocDanhMuc.SelectedValue != "0" && Ddl_DanhMucMon.Items.FindByValue(Ddl_LocDanhMuc.SelectedValue) != null)
            {
                Ddl_DanhMucMon.SelectedValue = Ddl_LocDanhMuc.SelectedValue;
            }
            Pnl_ModalMon.Visible = true;
            Txt_TenMon.Focus();
        }

        protected void Btn_DongModalMon_Click(object sender, EventArgs e)
        {
            LamMoiFormMon();
            Pnl_ModalMon.Visible = false;
        }

        private void LoadDanhSachMonAn()
        {
            int maDMFilter = 0;
            int.TryParse(Ddl_LocDanhMuc.SelectedValue, out maDMFilter);

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"
                    SELECT m.MaMon, m.MaDanhMuc, dm.TenDanhMuc, m.TenMon, m.Gia,
                           COALESCE(NULLIF(LTRIM(RTRIM(m.HinhAnh)), N''), t.HinhAnh) AS HinhAnh, m.HetMon
                    FROM MonAn m
                    INNER JOIN DanhMuc dm ON m.MaDanhMuc = dm.MaDanhMuc
                    LEFT JOIN Topping t ON t.MaTopping = m.MaTopping
                    WHERE m.DaXoa = 0 AND (@MaDanhMuc = 0 OR m.MaDanhMuc = @MaDanhMuc)
                    ORDER BY m.MaDanhMuc ASC, m.MaMon DESC";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDMFilter;
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        Gv_DanhSachMonAn.DataSource = dt;
                        Gv_DanhSachMonAn.DataBind();
                        Lit_TongMon.Text = dt.Rows.Count.ToString();
                    }
                }
            }
        }

        protected void Ddl_LocDanhMuc_SelectedIndexChanged(object sender, EventArgs e)
        {
            Pnl_ModalMon.Visible = false;
            LoadDanhSachMonAn();
        }

        protected void Btn_ThemMon_Click(object sender, EventArgs e)
        {
            Pnl_ModalMon.Visible = true;
            int maDM;
            if (!int.TryParse(Ddl_DanhMucMon.SelectedValue, out maDM) || maDM <= 0)
            {
                Alert("Vui lòng chọn danh mục cho món ăn!");
                return;
            }

            string tenMon = Txt_TenMon.Text.Trim();
            if (string.IsNullOrEmpty(tenMon))
            {
                Alert("Vui lòng nhập tên món ăn!");
                Txt_TenMon.Focus();
                return;
            }

            decimal gia;
            if (!decimal.TryParse(Txt_GiaMon.Text.Trim(), out gia) || gia < 0)
            {
                Alert("Vui lòng nhập giá bán hợp lệ!");
                Txt_GiaMon.Focus();
                return;
            }

            string hinhAnh = LuuHoacLayAnhMon("");

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string query = @"
                        INSERT INTO MonAn (MaDanhMuc, TenMon, Gia, HinhAnh, HetMon, DaXoa)
                        VALUES (@MaDanhMuc, @TenMon, @Gia, @HinhAnh, @HetMon, 0)";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDM;
                        cmd.Parameters.Add("@TenMon", SqlDbType.NVarChar, 150).Value = tenMon;
                        cmd.Parameters.Add("@Gia", SqlDbType.Decimal).Value = gia;
                        cmd.Parameters.Add("@HinhAnh", SqlDbType.NVarChar, 255).Value = (object)hinhAnh ?? DBNull.Value;
                        cmd.Parameters.Add("@HetMon", SqlDbType.Bit).Value = Chk_HetMon.Checked;
                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }

                LamMoiFormMon();
                LoadDanhSach();
                LoadDanhSachMonAn();
                Pnl_ModalMon.Visible = false;
                Alert("Đã thêm món ăn mới vào danh mục thành công!");
            }
            catch (SqlException ex)
            {
                Alert("Lỗi thêm món ăn: " + ex.Message);
            }
        }

        protected void Btn_CapNhatMon_Click(object sender, EventArgs e)
        {
            Pnl_ModalMon.Visible = true;
            int maMon;
            if (!int.TryParse(Hf_MaMon.Value, out maMon) || maMon <= 0)
            {
                Alert("Không xác định được món ăn cần cập nhật!");
                return;
            }

            int maDM;
            if (!int.TryParse(Ddl_DanhMucMon.SelectedValue, out maDM) || maDM <= 0)
            {
                Alert("Vui lòng chọn danh mục!");
                return;
            }

            string tenMon = Txt_TenMon.Text.Trim();
            if (string.IsNullOrEmpty(tenMon))
            {
                Alert("Tên món ăn không được để trống!");
                Txt_TenMon.Focus();
                return;
            }

            decimal gia;
            if (!decimal.TryParse(Txt_GiaMon.Text.Trim(), out gia) || gia < 0)
            {
                Alert("Giá bán không hợp lệ!");
                Txt_GiaMon.Focus();
                return;
            }

            string hinhAnh = LuuHoacLayAnhMon(Hf_HinhAnhCu.Value);

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string query = @"
                        UPDATE MonAn
                        SET MaDanhMuc = @MaDanhMuc,
                            TenMon = @TenMon,
                            Gia = @Gia,
                            HinhAnh = @HinhAnh,
                            HetMon = @HetMon
                        WHERE MaMon = @MaMon";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.Add("@MaDanhMuc", SqlDbType.Int).Value = maDM;
                        cmd.Parameters.Add("@TenMon", SqlDbType.NVarChar, 150).Value = tenMon;
                        cmd.Parameters.Add("@Gia", SqlDbType.Decimal).Value = gia;
                        cmd.Parameters.Add("@HinhAnh", SqlDbType.NVarChar, 255).Value = (object)hinhAnh ?? DBNull.Value;
                        cmd.Parameters.Add("@HetMon", SqlDbType.Bit).Value = Chk_HetMon.Checked;
                        cmd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }

                LamMoiFormMon();
                LoadDanhSach();
                LoadDanhSachMonAn();
                Pnl_ModalMon.Visible = false;
                Alert("Đã cập nhật món ăn thành công!");
            }
            catch (SqlException ex)
            {
                Alert("Lỗi cập nhật món ăn: " + ex.Message);
            }
        }

        protected void Btn_LamMoiMon_Click(object sender, EventArgs e)
        {
            Pnl_ModalMon.Visible = true;
            LamMoiFormMon();
        }

        private void LamMoiFormMon()
        {
            Hf_MaMon.Value = "";
            Hf_HinhAnhCu.Value = "";
            Txt_TenMon.Text = "";
            Txt_GiaMon.Text = "";
            Txt_UrlHinhAnh.Text = "";
            Chk_HetMon.Checked = false;
            Btn_ThemMon.Visible = true;
            Btn_CapNhatMon.Visible = false;
            Lit_TieuDeModalMon.Text = "Thêm Món Ăn Vào Danh Mục";
        }

        protected void Gv_DanhSachMonAn_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int maMon;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maMon)) return;

            if (e.CommandName == "SuaMon")
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string query = "SELECT MaMon, MaDanhMuc, TenMon, Gia, HinhAnh, HetMon FROM MonAn WHERE MaMon = @MaMon";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                        conn.Open();
                        using (SqlDataReader rd = cmd.ExecuteReader())
                        {
                            if (rd.Read())
                            {
                                Hf_MaMon.Value = rd["MaMon"].ToString();
                                string dmVal = rd["MaDanhMuc"].ToString();
                                if (Ddl_DanhMucMon.Items.FindByValue(dmVal) != null)
                                    Ddl_DanhMucMon.SelectedValue = dmVal;

                                Txt_TenMon.Text = rd["TenMon"].ToString();
                                Txt_GiaMon.Text = Convert.ToDecimal(rd["Gia"]).ToString("0");
                                string img = rd["HinhAnh"] == DBNull.Value ? "" : rd["HinhAnh"].ToString();
                                Hf_HinhAnhCu.Value = img;
                                Txt_UrlHinhAnh.Text = img;
                                Chk_HetMon.Checked = Convert.ToBoolean(rd["HetMon"]);

                                Lit_TieuDeModalMon.Text = "Chỉnh Sửa Thông Tin Món Ăn";
                                Btn_ThemMon.Visible = false;
                                Btn_CapNhatMon.Visible = true;
                                Pnl_ModalMon.Visible = true;
                                Txt_TenMon.Focus();
                            }
                        }
                    }
                }
            }
            else if (e.CommandName == "XoaMon")
            {
                Pnl_ModalMon.Visible = false;
                try
                {
                    using (SqlConnection conn = new SqlConnection(ConnectionString))
                    {
                        string query = "UPDATE MonAn SET DaXoa = 1 WHERE MaMon = @MaMon";
                        using (SqlCommand cmd = new SqlCommand(query, conn))
                        {
                            cmd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                            conn.Open();
                            cmd.ExecuteNonQuery();
                        }
                    }

                    LamMoiFormMon();
                    LoadDanhSach();
                    LoadDanhSachMonAn();
                    Alert("Đã xóa món ăn khỏi thực đơn!");
                }
                catch (SqlException ex)
                {
                    Alert("Lỗi khi xóa món ăn: " + ex.Message);
                }
            }
        }

        private string LuuHoacLayAnhMon(string anhHienTai)
        {
            if (Fu_HinhAnhMon.HasFile)
            {
                string ext = Path.GetExtension(Fu_HinhAnhMon.FileName).ToLower();
                if (ext == ".jpg" || ext == ".jpeg" || ext == ".png" || ext == ".webp" || ext == ".gif")
                {
                    string folder = Server.MapPath("~/Images/MonAn/");
                    if (!Directory.Exists(folder))
                        Directory.CreateDirectory(folder);

                    string fileName = "mon_" + DateTime.Now.Ticks + ext;
                    Fu_HinhAnhMon.SaveAs(Path.Combine(folder, fileName));
                    return ResolveUrl("~/Images/MonAn/" + fileName);
                }
            }

            string urlNhap = Txt_UrlHinhAnh.Text.Trim();
            if (!string.IsNullOrEmpty(urlNhap))
                return urlNhap;

            return string.IsNullOrEmpty(anhHienTai) ? null : anhHienTai;
        }

        private void Alert(string message)
        {
            string safe = message.Replace("\\", "\\\\").Replace("'", "\\'").Replace("\r", "").Replace("\n", " ");
            ScriptManager.RegisterStartupScript(this, GetType(), Guid.NewGuid().ToString(), $"alert('{safe}');", true);
        }
    }
}

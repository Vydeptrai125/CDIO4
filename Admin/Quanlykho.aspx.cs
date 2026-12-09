using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace BunDauQR.Admin
{
    public partial class QuanLyKho : System.Web.UI.Page
    {
        private string ConnectionString => XuLy.ConnStr;

        private static SqlParameter ParamDecimal(string name, decimal? value, byte precision = 18, byte scale = 3)
        {
            return new SqlParameter(name, SqlDbType.Decimal)
            {
                Precision = precision,
                Scale = scale,
                Value = value.HasValue ? (object)value.Value : DBNull.Value
            };
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadAll();
                LoadCauHinhEmail();

                int maNhapNhanh;
                if (int.TryParse(Request.QueryString["nhap"], out maNhapNhanh) && maNhapNhanh > 0)
                    DienFormNhapNhanh(maNhapNhanh);
            }
        }

        private void DienFormNhapNhanh(int maNL)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand("SELECT MaNguyenLieu, TenNguyenLieu, DonViTinh FROM NguyenLieu WHERE MaNguyenLieu = @MaNL", conn))
            {
                cmd.Parameters.Add("@MaNL", SqlDbType.Int).Value = maNL;
                conn.Open();
                using (SqlDataReader rd = cmd.ExecuteReader())
                {
                    if (rd.Read())
                    {
                        Hf_MaNguyenLieu.Value = rd["MaNguyenLieu"].ToString();
                        Txt_TenNguyenLieu.Text = rd["TenNguyenLieu"].ToString();
                        Txt_DonViTinh.Text = rd["DonViTinh"].ToString();
                        Ddl_LoaiDieuChinh.SelectedValue = "Nhap";
                        Txt_LyDo.Text = "Nhập bổ sung theo cảnh báo tồn kho";
                        Txt_SoLuong.Focus();
                    }
                }
            }
        }

        private void LoadCauHinhEmail()
        {
            var cfg = CanhBaoKhoService.LayCauHinhEmail();
            Txt_EmailNhan.Text = cfg.EmailNhan ?? "";
            Txt_SmtpUser.Text = cfg.SmtpUser ?? "";
            Chk_TuDongEmail.Checked = cfg.TuDongGui;
        }

        protected void Btn_LuuEmail_Click(object sender, EventArgs e)
        {
            CanhBaoKhoService.LuuCauHinhEmail(Txt_EmailNhan.Text, Txt_SmtpUser.Text, Txt_SmtpPass.Text, Chk_TuDongEmail.Checked);
            Txt_SmtpPass.Text = "";
            Alert("Đã lưu cài đặt Email nhận cảnh báo tồn kho!");
        }

        protected void Btn_GuiThuEmail_Click(object sender, EventArgs e)
        {
            CanhBaoKhoService.LuuCauHinhEmail(Txt_EmailNhan.Text, Txt_SmtpUser.Text, Txt_SmtpPass.Text, Chk_TuDongEmail.Checked);
            Txt_SmtpPass.Text = "";
            string msg;
            CanhBaoKhoService.GuiEmailCanhBao(XuLy.LayNguyenLieuSapHet(), "Kiểm tra gửi Email cảnh báo tồn kho từ trang Quản lý kho", out msg, true);
            Alert(msg);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object LayThongBaoKho()
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Admin))
                return new { ok = false };
            return new
            {
                ok = true,
                nguyenLieuSapHet = XuLy.LayNguyenLieuSapHet(),
                yeuCauTuBep = CanhBaoKhoService.LayYeuCauTuBep()
            };
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object XoaThongBaoBep()
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Admin))
                return new { ok = false };
            CanhBaoKhoService.XoaYeuCauDaXem();
            return new
            {
                ok = true,
                nguyenLieuSapHet = XuLy.LayNguyenLieuSapHet(),
                yeuCauTuBep = CanhBaoKhoService.LayYeuCauTuBep()
            };
        }

        private void LoadAll()
        {
            LoadThongKe();
            LoadNguyenLieu();
            LoadDropdownDinhMuc();
            LoadDinhMucKho();
            LoadLichSuKho();
        }

        // ==================== HELPER HIỂN THỊ LOẠI LỊCH SỬ ====================
        protected string LayTenLoaiLichSu(object loaiObj)
        {
            string loai = Convert.ToString(loaiObj ?? "").Trim();
            switch (loai)
            {
                case "NhapKho": return "Nhập kho";
                case "DieuChinh": return "Điều chỉnh";
                case "TruTheoDon": return "Trừ theo đơn";
                default: return loai;
            }
        }

        protected string LayCssLoaiLichSu(object loaiObj)
        {
            string loai = Convert.ToString(loaiObj ?? "").Trim();
            switch (loai)
            {
                case "NhapKho":
                    return "inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-semibold bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200";
                case "DieuChinh":
                    return "inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-semibold bg-amber-50 text-amber-800 ring-1 ring-amber-200";
                case "TruTheoDon":
                    return "inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-semibold bg-primary-soft text-primary ring-1 ring-primary/15";
                default:
                    return "inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-semibold bg-surface-container-low text-on-surface-variant";
            }
        }

        // ==================== TẢI DỮ LIỆU ====================
        protected bool LaSapHet(object tonObj, object dvtObj)
        {
            decimal ton = tonObj == null || tonObj == DBNull.Value ? 0m : Convert.ToDecimal(tonObj);
            return ton <= XuLy.NguongCanhBaoTon(Convert.ToString(dvtObj ?? ""));
        }

        private void LoadThongKe()
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                Lit_TongNVL.Text = LaySoNguyen(conn, "SELECT COUNT(*) FROM NguyenLieu").ToString();
                Lit_SapHet.Text = XuLy.LayNguyenLieuSapHet().Count.ToString("00");
                Lit_TongPhieu.Text = LaySoNguyen(conn, "SELECT COUNT(*) FROM LichSuKho").ToString();
            }
        }

        private void LoadNguyenLieu()
        {
            string tuKhoa = Txt_TimKiem.Text.Trim();

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string sql = @"
                    SELECT MaNguyenLieu, TenNguyenLieu, DonViTinh, SoLuongTon
                    FROM NguyenLieu
                    WHERE (@TuKhoa = N'' OR TenNguyenLieu LIKE N'%' + @TuKhoa + N'%')
                    ORDER BY SoLuongTon ASC, MaNguyenLieu ASC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 150).Value = tuKhoa;
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        Gv_NguyenLieu.DataSource = dt;
                        Gv_NguyenLieu.DataBind();
                    }
                }
            }
        }

        private sealed class DinhMucChiTietVm
        {
            public int MaNguyenLieu { get; set; }
            public string TenNguyenLieu { get; set; }
            public string DonViTinh { get; set; }
            public decimal SoLuong { get; set; }
            public decimal SoLuongTon { get; set; }
            public bool Thieu => SoLuongTon < SoLuong;
        }

        private sealed class DinhMucMonVm
        {
            public int MaMon { get; set; }
            public string TenMon { get; set; }
            public List<DinhMucChiTietVm> NguyenLieu { get; set; }
            public int SoNguyenLieu => NguyenLieu.Count;
            public int SoThieu => NguyenLieu.Count(x => x.Thieu);
            public bool DuNguyenLieu => SoThieu == 0;
            public int SoPhanUocTinh
            {
                get
                {
                    if (NguyenLieu == null || NguyenLieu.Count == 0) return 0;
                    int min = int.MaxValue;
                    foreach (var nl in NguyenLieu)
                    {
                        if (nl.SoLuong <= 0) continue;
                        int phan = (int)Math.Floor(nl.SoLuongTon / nl.SoLuong);
                        if (phan < min) min = phan;
                    }
                    return min == int.MaxValue ? 0 : Math.Max(0, min);
                }
            }
        }

        private void LoadDropdownDinhMuc()
        {
            string chonMon = Ddl_MonAnDinhMuc.SelectedValue;

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                using (SqlDataAdapter daMon = new SqlDataAdapter(
                    "SELECT MaMon, TenMon FROM MonAn WHERE ISNULL(DaXoa, 0) = 0 ORDER BY MaDanhMuc ASC, MaMon ASC", conn))
                {
                    DataTable dtMon = new DataTable();
                    daMon.Fill(dtMon);
                    Ddl_MonAnDinhMuc.DataSource = dtMon;
                    Ddl_MonAnDinhMuc.DataTextField = "TenMon";
                    Ddl_MonAnDinhMuc.DataValueField = "MaMon";
                    Ddl_MonAnDinhMuc.DataBind();

                    if (!string.IsNullOrEmpty(chonMon) && Ddl_MonAnDinhMuc.Items.FindByValue(chonMon) != null)
                        Ddl_MonAnDinhMuc.SelectedValue = chonMon;
                }
            }

            LoadChonNguyenLieuChoMon();
        }

        private void LoadChonNguyenLieuChoMon()
        {
            int maMon = 0;
            int.TryParse(Ddl_MonAnDinhMuc.SelectedValue, out maMon);

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string sql = @"
                    SELECT nl.MaNguyenLieu, nl.TenNguyenLieu, nl.DonViTinh, nl.SoLuongTon,
                           dk.SoLuong AS DinhLuong
                    FROM NguyenLieu nl
                    LEFT JOIN DinhMucKho dk ON dk.MaNguyenLieu = nl.MaNguyenLieu AND dk.MaMon = @MaMon
                    ORDER BY CASE WHEN dk.SoLuong IS NOT NULL THEN 0 ELSE 1 END, nl.TenNguyenLieu ASC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        int soDaChon = 0;
                        var rows = new List<object>();
                        foreach (DataRow r in dt.Rows)
                        {
                            bool daChon = r["DinhLuong"] != DBNull.Value;
                            if (daChon) soDaChon++;
                            string dlText = daChon
                                ? Convert.ToDecimal(r["DinhLuong"]).ToString("0.###", CultureInfo.InvariantCulture)
                                : "";
                            rows.Add(new
                            {
                                MaNguyenLieu = Convert.ToInt32(r["MaNguyenLieu"]),
                                TenNguyenLieu = Convert.ToString(r["TenNguyenLieu"]),
                                DonViTinh = Convert.ToString(r["DonViTinh"]),
                                SoLuongTon = Convert.ToDecimal(r["SoLuongTon"]),
                                DaChon = daChon,
                                DinhLuongText = dlText
                            });
                        }

                        Lit_SoNLDaChon.Text = soDaChon.ToString();
                        Rpt_ChonNguyenLieu.DataSource = rows;
                        Rpt_ChonNguyenLieu.DataBind();
                    }
                }
            }
        }

        protected void Ddl_MonAnDinhMuc_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadChonNguyenLieuChoMon();
        }

        private void LoadDinhMucKho()
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string sql = @"
                    SELECT dk.MaMon, dk.MaNguyenLieu, dk.SoLuong,
                           m.TenMon, nl.TenNguyenLieu, nl.DonViTinh, nl.SoLuongTon
                    FROM DinhMucKho dk
                    INNER JOIN MonAn m ON dk.MaMon = m.MaMon
                    INNER JOIN NguyenLieu nl ON dk.MaNguyenLieu = nl.MaNguyenLieu
                    WHERE ISNULL(m.DaXoa, 0) = 0
                    ORDER BY m.MaDanhMuc ASC, m.MaMon ASC, nl.TenNguyenLieu ASC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    var nhom = new List<DinhMucMonVm>();
                    var map = new Dictionary<int, DinhMucMonVm>();
                    foreach (DataRow r in dt.Rows)
                    {
                        int maMon = Convert.ToInt32(r["MaMon"]);
                        DinhMucMonVm mon;
                        if (!map.TryGetValue(maMon, out mon))
                        {
                            mon = new DinhMucMonVm
                            {
                                MaMon = maMon,
                                TenMon = Convert.ToString(r["TenMon"]),
                                NguyenLieu = new List<DinhMucChiTietVm>()
                            };
                            map[maMon] = mon;
                            nhom.Add(mon);
                        }
                        mon.NguyenLieu.Add(new DinhMucChiTietVm
                        {
                            MaNguyenLieu = Convert.ToInt32(r["MaNguyenLieu"]),
                            TenNguyenLieu = Convert.ToString(r["TenNguyenLieu"]),
                            DonViTinh = Convert.ToString(r["DonViTinh"]),
                            SoLuong = Convert.ToDecimal(r["SoLuong"]),
                            SoLuongTon = Convert.ToDecimal(r["SoLuongTon"])
                        });
                    }

                    Lit_SoMonCoDinhMuc.Text = nhom.Count.ToString();
                    Rpt_DinhMucTheoMon.DataSource = nhom;
                    Rpt_DinhMucTheoMon.DataBind();
                    Ph_EmptyDinhMuc.Visible = nhom.Count == 0;
                }
            }
        }

        private void LoadLichSuKho()
        {
            string tuKhoa = (Txt_TimLichSu.Text ?? "").Trim();
            string loaiLoc = (Ddl_LocLoaiLichSu.SelectedValue ?? "").Trim();

            DateTime tuNgayVal, denNgayVal;
            bool coTuNgay = DateTime.TryParseExact((Txt_TuNgay.Text ?? "").Trim(), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out tuNgayVal);
            bool coDenNgay = DateTime.TryParseExact((Txt_DenNgay.Text ?? "").Trim(), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out denNgayVal);

            if (coTuNgay && coDenNgay && tuNgayVal > denNgayVal)
            {
                Alert("Ngày bắt đầu không được lớn hơn ngày kết thúc!");
                return;
            }

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string sql = @"
                    SELECT TOP 100
                           ls.MaLichSu, ls.LoaiDieuChinh, ls.SoLuongThayDoi, ls.TonSau, ls.DonGia, ls.LyDo, ls.ThoiGian,
                           nl.TenNguyenLieu, nl.DonViTinh,
                           COALESCE(tk.HoTen, N'Quản trị viên') AS NguoiThucHien
                    FROM LichSuKho ls
                    INNER JOIN NguyenLieu nl ON ls.MaNguyenLieu = nl.MaNguyenLieu
                    LEFT JOIN TaiKhoan tk ON ls.MaTaiKhoan = tk.MaTaiKhoan
                    WHERE (@TuKhoa = N'' OR nl.TenNguyenLieu LIKE N'%' + @TuKhoa + N'%' OR ISNULL(ls.LyDo, N'') LIKE N'%' + @TuKhoa + N'%')
                      AND (@Loai = N'' OR ls.LoaiDieuChinh = @Loai)
                      AND (@TuNgay IS NULL OR ls.ThoiGian >= @TuNgay)
                      AND (@DenNgay IS NULL OR ls.ThoiGian < @DenNgay)
                    ORDER BY ls.MaLichSu DESC";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 150).Value = tuKhoa;
                    cmd.Parameters.Add("@Loai", SqlDbType.NVarChar, 20).Value = loaiLoc;
                    cmd.Parameters.Add("@TuNgay", SqlDbType.DateTime).Value = coTuNgay ? (object)tuNgayVal.Date : DBNull.Value;
                    cmd.Parameters.Add("@DenNgay", SqlDbType.DateTime).Value = coDenNgay ? (object)denNgayVal.Date.AddDays(1) : DBNull.Value;

                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        Gv_LichSuKho.DataSource = dt;
                        Gv_LichSuKho.DataBind();
                        Lit_KetQuaLichSu.Text = dt.Rows.Count.ToString();
                    }
                }
            }
        }

        // ==================== TÌM KIẾM & THAO TÁC NGUYÊN LIỆU ====================
        protected void Txt_TimKiem_TextChanged(object sender, EventArgs e)
        {
            LoadNguyenLieu();
        }

        protected void Gv_NguyenLieu_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int maNL;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maNL) || maNL <= 0) return;

            if (e.CommandName == "ChonNVL")
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string sql = "SELECT MaNguyenLieu, TenNguyenLieu, DonViTinh FROM NguyenLieu WHERE MaNguyenLieu = @MaNL";
                    using (SqlCommand cmd = new SqlCommand(sql, conn))
                    {
                        cmd.Parameters.Add("@MaNL", SqlDbType.Int).Value = maNL;
                        conn.Open();
                        using (SqlDataReader rd = cmd.ExecuteReader())
                        {
                            if (rd.Read())
                            {
                                Hf_MaNguyenLieu.Value = rd["MaNguyenLieu"].ToString();
                                Txt_TenNguyenLieu.Text = rd["TenNguyenLieu"].ToString();
                                Txt_DonViTinh.Text = rd["DonViTinh"].ToString();
                                Txt_SoLuong.Focus();
                            }
                        }
                    }
                }
            }
            else if (e.CommandName == "XoaNVL")
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("DELETE FROM NguyenLieu WHERE MaNguyenLieu = @MaNL", conn))
                    {
                        cmd.Parameters.Add("@MaNL", SqlDbType.Int).Value = maNL;
                        try
                        {
                            conn.Open();
                            cmd.ExecuteNonQuery();
                            LoadAll();
                            Alert("Đã xóa nguyên liệu!");
                        }
                        catch (SqlException ex) when (ex.Number == 547)
                        {
                            Alert("Không thể xóa nguyên liệu đang được dùng trong định mức món hoặc lịch sử kho!");
                        }
                        catch (SqlException ex)
                        {
                            Alert("Lỗi khi xóa: " + ex.Message);
                        }
                    }
                }
            }
        }

        // ==================== NHẬP KHO & CẬP NHẬT TỒN KHO (UC12.1 & UC12.2) ====================
        protected void Btn_ThucHien_Click(object sender, EventArgs e)
        {
            string tenNL = (Txt_TenNguyenLieu.Text ?? "").Trim();
            string dvt = (Txt_DonViTinh.Text ?? "").Trim();
            string loai = Ddl_LoaiDieuChinh.SelectedValue;
            string lyDo = (Txt_LyDo.Text ?? "").Trim();

            if (string.IsNullOrEmpty(tenNL))
            {
                Alert("Vui lòng nhập tên nguyên liệu!");
                Txt_TenNguyenLieu.Focus();
                return;
            }
            if (tenNL.Length > 150)
            {
                Alert("Tên nguyên liệu tối đa 150 ký tự!");
                Txt_TenNguyenLieu.Focus();
                return;
            }
            if (string.IsNullOrEmpty(dvt))
            {
                Alert("Vui lòng nhập đơn vị tính!");
                Txt_DonViTinh.Focus();
                return;
            }
            if (dvt.Length > 20)
            {
                Alert("Đơn vị tính tối đa 20 ký tự!");
                Txt_DonViTinh.Focus();
                return;
            }

            decimal soLuongNhap;
            string rawSoLuong = (Txt_SoLuong.Text ?? "").Trim().Replace(',', '.');
            if (!decimal.TryParse(rawSoLuong, NumberStyles.Number, CultureInfo.InvariantCulture, out soLuongNhap))
            {
                Alert("Vui lòng nhập số lượng hợp lệ!");
                Txt_SoLuong.Focus();
                return;
            }

            // Kiểm kê cho phép đặt tồn về 0; Nhập và Xuất bắt buộc > 0
            if (loai == "KiemKe")
            {
                if (soLuongNhap < 0)
                {
                    Alert("Số lượng tồn thực tế không được nhỏ hơn 0!");
                    Txt_SoLuong.Focus();
                    return;
                }
            }
            else if (soLuongNhap <= 0)
            {
                Alert("Số lượng nhập/xuất phải lớn hơn 0!");
                Txt_SoLuong.Focus();
                return;
            }

            soLuongNhap = Math.Round(soLuongNhap, 3, MidpointRounding.AwayFromZero);
            if (loai != "KiemKe" && soLuongNhap == 0)
            {
                Alert("Số lượng nhập/xuất tối thiểu là 0,001.");
                Txt_SoLuong.Focus();
                return;
            }

            // Đơn giá (tùy chọn, dùng cho UC12.1 Nhập kho)
            decimal? donGia = null;
            string rawDonGia = (Txt_DonGia.Text ?? "").Trim();
            if (!string.IsNullOrEmpty(rawDonGia))
            {
                decimal dg;
                if (!decimal.TryParse(rawDonGia, NumberStyles.Number, CultureInfo.InvariantCulture, out dg) || dg < 0)
                {
                    Alert("Đơn giá nhập phải là số không âm!");
                    Txt_DonGia.Focus();
                    return;
                }
                donGia = Math.Round(dg, 0, MidpointRounding.AwayFromZero);
            }

            int maChon = 0;
            int.TryParse(Hf_MaNguyenLieu.Value, out maChon);

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (SqlTransaction tx = conn.BeginTransaction())
                {
                    try
                    {
                        XuLy.KhoaCapNhatKho(conn, tx);
                        int maNL = 0;
                        decimal tonHienTai = 0m;
                        string donViHienTai = null;

                        // Ưu tiên tìm theo Hf_MaNguyenLieu nếu người dùng vừa bấm "Điều chỉnh"
                        if (maChon > 0)
                        {
                            using (SqlCommand cmdById = new SqlCommand(
                                "SELECT MaNguyenLieu, SoLuongTon, DonViTinh FROM NguyenLieu WITH (UPDLOCK, HOLDLOCK) WHERE MaNguyenLieu = @MaNL", conn, tx))
                            {
                                cmdById.Parameters.Add("@MaNL", SqlDbType.Int).Value = maChon;
                                using (SqlDataReader rd = cmdById.ExecuteReader())
                                {
                                    if (rd.Read())
                                    {
                                        maNL = Convert.ToInt32(rd["MaNguyenLieu"]);
                                        tonHienTai = rd["SoLuongTon"] != DBNull.Value ? Convert.ToDecimal(rd["SoLuongTon"]) : 0m;
                                        donViHienTai = Convert.ToString(rd["DonViTinh"]);
                                    }
                                }
                            }
                        }

                        // Nếu không có mã chọn, tìm theo tên nguyên liệu
                        if (maNL == 0)
                        {
                            using (SqlCommand cmdFind = new SqlCommand(
                                "SELECT TOP 1 MaNguyenLieu, SoLuongTon, DonViTinh FROM NguyenLieu WITH (UPDLOCK, HOLDLOCK) WHERE LOWER(LTRIM(RTRIM(TenNguyenLieu))) = LOWER(@Ten)", conn, tx))
                            {
                                cmdFind.Parameters.Add("@Ten", SqlDbType.NVarChar, 150).Value = tenNL;
                                using (SqlDataReader rd = cmdFind.ExecuteReader())
                                {
                                    if (rd.Read())
                                    {
                                        maNL = Convert.ToInt32(rd["MaNguyenLieu"]);
                                        tonHienTai = rd["SoLuongTon"] != DBNull.Value ? Convert.ToDecimal(rd["SoLuongTon"]) : 0m;
                                        donViHienTai = Convert.ToString(rd["DonViTinh"]);
                                    }
                                }
                            }
                        }

                        if (maNL != 0 && !string.Equals(donViHienTai.Trim(), dvt, StringComparison.OrdinalIgnoreCase))
                        {
                            tx.Rollback();
                            Alert("Nguyên liệu đang dùng đơn vị " + donViHienTai + ". Hãy quy đổi số lượng về đơn vị này.");
                            return;
                        }

                        if (maNL == 0)
                        {
                            if (loai == "Xuat")
                            {
                                tx.Rollback();
                                Alert("Nguyên liệu chưa có trong kho để xuất!");
                                return;
                            }

                            using (SqlCommand cmdIns = new SqlCommand(
                                @"INSERT INTO NguyenLieu (TenNguyenLieu, DonViTinh, SoLuongTon)
                                  VALUES (@Ten, @DVT, @Ton);
                                  SELECT CAST(SCOPE_IDENTITY() AS INT);", conn, tx))
                            {
                                cmdIns.Parameters.Add("@Ten", SqlDbType.NVarChar, 150).Value = tenNL;
                                cmdIns.Parameters.Add("@DVT", SqlDbType.NVarChar, 20).Value = dvt;
                                cmdIns.Parameters.Add(ParamDecimal("@Ton", soLuongNhap, 18, 3));
                                maNL = Convert.ToInt32(cmdIns.ExecuteScalar());
                            }

                            string loaiDb = loai == "Nhap" ? "NhapKho" : "DieuChinh";
                            GhiLichSu(conn, tx, maNL, loaiDb, soLuongNhap, soLuongNhap,
                                loai == "Nhap" ? donGia : null,
                                string.IsNullOrEmpty(lyDo) ? "Tạo mới nguyên liệu & nhập tồn đầu" : lyDo);
                        }
                        else
                        {
                            // Kiểm tra trùng tên với nguyên liệu khác nếu người dùng sửa tên khi đang chọn theo MaNL
                            using (SqlCommand cmdDup = new SqlCommand(
                                "SELECT COUNT(1) FROM NguyenLieu WHERE LOWER(LTRIM(RTRIM(TenNguyenLieu))) = LOWER(@Ten) AND MaNguyenLieu <> @MaNL", conn, tx))
                            {
                                cmdDup.Parameters.Add("@Ten", SqlDbType.NVarChar, 150).Value = tenNL;
                                cmdDup.Parameters.Add("@MaNL", SqlDbType.Int).Value = maNL;
                                if (Convert.ToInt32(cmdDup.ExecuteScalar()) > 0)
                                {
                                    tx.Rollback();
                                    Alert("Tên nguyên liệu đã trùng với một nguyên liệu khác trong kho!");
                                    return;
                                }
                            }

                            decimal tonSau = tonHienTai;
                            decimal chenhLech = 0m;
                            string loaiDb = "DieuChinh";
                            string lyDoMacDinh = "Điều chỉnh tồn kho";

                            if (loai == "Nhap")
                            {
                                chenhLech = soLuongNhap;
                                tonSau = tonHienTai + soLuongNhap;
                                loaiDb = "NhapKho";
                                lyDoMacDinh = "Nhập kho nguyên liệu";
                            }
                            else if (loai == "Xuat")
                            {
                                if (soLuongNhap > tonHienTai)
                                {
                                    tx.Rollback();
                                    Alert("Số lượng xuất vượt quá tồn kho hiện tại!");
                                    return;
                                }
                                chenhLech = -soLuongNhap;
                                tonSau = tonHienTai - soLuongNhap;
                                loaiDb = "DieuChinh";
                                lyDoMacDinh = "Xuất kho sử dụng";
                            }
                            else if (loai == "KiemKe")
                            {
                                chenhLech = soLuongNhap - tonHienTai;
                                tonSau = soLuongNhap;
                                loaiDb = "DieuChinh";
                                lyDoMacDinh = "Kiểm kê tồn kho thực tế";
                            }

                            using (SqlCommand cmdUpd = new SqlCommand(
                                "UPDATE NguyenLieu SET TenNguyenLieu = @Ten, DonViTinh = @DVT, SoLuongTon = @Ton WHERE MaNguyenLieu = @MaNL", conn, tx))
                            {
                                cmdUpd.Parameters.Add("@Ten", SqlDbType.NVarChar, 150).Value = tenNL;
                                cmdUpd.Parameters.Add("@DVT", SqlDbType.NVarChar, 20).Value = dvt;
                                cmdUpd.Parameters.Add(ParamDecimal("@Ton", tonSau, 18, 3));
                                cmdUpd.Parameters.Add("@MaNL", SqlDbType.Int).Value = maNL;
                                cmdUpd.ExecuteNonQuery();
                            }

                            if (loai == "Xuat")
                                XuLy.KiemTraTonGiuNguyenLieu(conn, tx, maNL);

                            GhiLichSu(conn, tx, maNL, loaiDb, chenhLech, tonSau,
                                loai == "Nhap" ? donGia : null,
                                string.IsNullOrEmpty(lyDo) ? lyDoMacDinh : lyDo);
                        }

                        // Tự động đồng bộ trạng thái Còn món / Hết món trên Menu theo định mức kho

                        tx.Commit();
                    }
                    catch (Exception ex)
                    {
                        tx.Rollback();
                        Alert("Lỗi thao tác kho: " + ex.Message);
                        return;
                    }
                }
            }

            ResetForm();
            LoadAll();
            Alert(loai == "Nhap" ? "Lập phiếu nhập kho thành công!" : "Cập nhật tồn kho thành công!");
        }

        // ==================== ĐỊNH MỨC KHO (CHỌN HÀNG LOẠT THEO MÓN) ====================
        protected void Btn_LuuDinhMuc_Click(object sender, EventArgs e)
        {
            int maMon;
            if (!int.TryParse(Ddl_MonAnDinhMuc.SelectedValue, out maMon) || maMon <= 0)
            {
                Alert("Vui lòng chọn món ăn!");
                return;
            }

            var danhSachChon = new Dictionary<int, decimal>();
            foreach (RepeaterItem item in Rpt_ChonNguyenLieu.Items)
            {
                var hf = item.FindControl("Hf_MaNL") as HiddenField;
                var chk = item.FindControl("Chk_Chon") as CheckBox;
                var txt = item.FindControl("Txt_DinhLuong") as TextBox;
                if (hf == null || chk == null || txt == null || !chk.Checked) continue;

                int maNL;
                if (!int.TryParse(hf.Value, out maNL) || maNL <= 0) continue;

                decimal soLuong;
                string raw = (txt.Text ?? "").Trim().Replace(',', '.');
                if (!decimal.TryParse(raw, NumberStyles.Number, CultureInfo.InvariantCulture, out soLuong) || soLuong <= 0)
                {
                    Alert("Vui lòng nhập định lượng lớn hơn 0 cho tất cả nguyên liệu đã tích chọn!");
                    txt.Focus();
                    return;
                }
                soLuong = Math.Round(soLuong, 3, MidpointRounding.AwayFromZero);
                if (soLuong <= 0)
                {
                    Alert("Định lượng tối thiểu là 0,001!");
                    txt.Focus();
                    return;
                }
                danhSachChon[maNL] = soLuong;
            }

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (SqlTransaction tx = conn.BeginTransaction())
                {
                    try
                    {
                        XuLy.KhoaCapNhatKho(conn, tx);

                        var maNLCu = new HashSet<int>();
                        using (SqlCommand cmdOld = new SqlCommand("SELECT MaNguyenLieu FROM DinhMucKho WHERE MaMon = @MaMon", conn, tx))
                        {
                            cmdOld.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                            using (SqlDataReader rd = cmdOld.ExecuteReader())
                            {
                                while (rd.Read()) maNLCu.Add(rd.GetInt32(0));
                            }
                        }

                        // Xóa các nguyên liệu đã bỏ tích
                        foreach (int oldNL in maNLCu)
                        {
                            if (danhSachChon.ContainsKey(oldNL)) continue;
                            using (SqlCommand cmdDel = new SqlCommand(
                                "DELETE FROM DinhMucKho WHERE MaMon = @MaMon AND MaNguyenLieu = @MaNL", conn, tx))
                            {
                                cmdDel.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                                cmdDel.Parameters.Add("@MaNL", SqlDbType.Int).Value = oldNL;
                                cmdDel.ExecuteNonQuery();
                            }
                        }

                        // Thêm mới hoặc cập nhật các nguyên liệu đã tích chọn
                        const string upsertSql = @"
                            IF EXISTS (SELECT 1 FROM DinhMucKho WHERE MaMon = @MaMon AND MaNguyenLieu = @MaNL)
                                UPDATE DinhMucKho SET SoLuong = @SoLuong WHERE MaMon = @MaMon AND MaNguyenLieu = @MaNL
                            ELSE
                                INSERT INTO DinhMucKho (MaMon, MaNguyenLieu, SoLuong) VALUES (@MaMon, @MaNL, @SoLuong)";

                        foreach (var kv in danhSachChon)
                        {
                            using (SqlCommand cmdUp = new SqlCommand(upsertSql, conn, tx))
                            {
                                cmdUp.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                                cmdUp.Parameters.Add("@MaNL", SqlDbType.Int).Value = kv.Key;
                                cmdUp.Parameters.Add(ParamDecimal("@SoLuong", kv.Value, 18, 3));
                                cmdUp.ExecuteNonQuery();
                            }
                            XuLy.KiemTraTonGiuNguyenLieu(conn, tx, kv.Key);
                        }

                        tx.Commit();
                    }
                    catch (Exception ex)
                    {
                        tx.Rollback();
                        Alert("Lỗi lưu định mức: " + ex.Message);
                        return;
                    }
                }
            }

            LoadChonNguyenLieuChoMon();
            LoadDinhMucKho();
            Alert(danhSachChon.Count > 0
                ? "Đã lưu " + danhSachChon.Count + " định mức nguyên liệu cho món!"
                : "Đã gỡ toàn bộ định mức của món này!");
        }

        protected void Rpt_DinhMucTheoMon_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int maMon;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maMon) || maMon <= 0) return;

            if (e.CommandName == "SuaMon")
            {
                string val = maMon.ToString();
                if (Ddl_MonAnDinhMuc.Items.FindByValue(val) != null)
                {
                    Ddl_MonAnDinhMuc.SelectedValue = val;
                    LoadChonNguyenLieuChoMon();
                    ScriptManager.RegisterStartupScript(this, GetType(), "scrollDinhMuc",
                        "var el=document.getElementById('dinh-muc-mon');if(el)el.scrollIntoView({behavior:'smooth',block:'start'});", true);
                }
            }
            else if (e.CommandName == "XoaMon")
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    using (SqlTransaction tx = conn.BeginTransaction())
                    {
                        try
                        {
                            XuLy.KhoaCapNhatKho(conn, tx);
                            using (SqlCommand cmd = new SqlCommand("DELETE FROM DinhMucKho WHERE MaMon = @MaMon", conn, tx))
                            {
                                cmd.Parameters.Add("@MaMon", SqlDbType.Int).Value = maMon;
                                cmd.ExecuteNonQuery();
                            }
                            tx.Commit();
                        }
                        catch (Exception ex)
                        {
                            tx.Rollback();
                            Alert("Lỗi xóa định mức: " + ex.Message);
                            return;
                        }
                    }
                }

                LoadChonNguyenLieuChoMon();
                LoadDinhMucKho();
                Alert("Đã xóa toàn bộ định mức nguyên liệu của món!");
            }
        }

        // ==================== LỊCH SỬ KHO: LỌC & XEM CHI TIẾT (UC12.3) ====================
        protected void Btn_LocLichSu_Click(object sender, EventArgs e)
        {
            LoadLichSuKho();
        }

        protected void Btn_DatLaiLichSu_Click(object sender, EventArgs e)
        {
            Txt_TimLichSu.Text = "";
            if (Ddl_LocLoaiLichSu.Items.Count > 0) Ddl_LocLoaiLichSu.SelectedIndex = 0;
            Txt_TuNgay.Text = "";
            Txt_DenNgay.Text = "";
            LoadLichSuKho();
        }

        protected void Gv_LichSuKho_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "XemChiTiet") return;

            long maLichSu;
            if (!long.TryParse(Convert.ToString(e.CommandArgument), out maLichSu) || maLichSu <= 0)
                return;

            using (SqlConnection conn = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT ls.MaLichSu, ls.LoaiDieuChinh, ls.SoLuongThayDoi, ls.TonSau, ls.DonGia, ls.LyDo, ls.ThoiGian,
                       nl.TenNguyenLieu, nl.DonViTinh,
                       COALESCE(tk.HoTen, N'Quản trị viên') AS NguoiThucHien
                FROM LichSuKho ls
                INNER JOIN NguyenLieu nl ON ls.MaNguyenLieu = nl.MaNguyenLieu
                LEFT JOIN TaiKhoan tk ON ls.MaTaiKhoan = tk.MaTaiKhoan
                WHERE ls.MaLichSu = @MaLS", conn))
            {
                cmd.Parameters.Add("@MaLS", SqlDbType.BigInt).Value = maLichSu;
                conn.Open();
                using (SqlDataReader rd = cmd.ExecuteReader())
                {
                    if (!rd.Read())
                    {
                        Alert("Không tìm thấy bản ghi lịch sử kho!");
                        return;
                    }

                    string dvt = Convert.ToString(rd["DonViTinh"]);
                    decimal thayDoi = Convert.ToDecimal(rd["SoLuongThayDoi"]);
                    decimal tonSau = Convert.ToDecimal(rd["TonSau"]);

                    Lit_CtMaPhieu.Text = rd["MaLichSu"].ToString();
                    Lit_CtThoiGian.Text = string.Format("{0:dd/MM/yyyy HH:mm:ss}", rd["ThoiGian"]);
                    Lit_CtLoai.Text = Server.HtmlEncode(LayTenLoaiLichSu(rd["LoaiDieuChinh"]));
                    Lit_CtNguyenLieu.Text = Server.HtmlEncode(Convert.ToString(rd["TenNguyenLieu"]));
                    Lit_CtNguoiThucHien.Text = Server.HtmlEncode(Convert.ToString(rd["NguoiThucHien"]));
                    Lit_CtThayDoi.Text = Server.HtmlEncode(string.Format("{0:+0.###;-0.###;0} {1}", thayDoi, dvt));
                    Lit_CtTonSau.Text = Server.HtmlEncode(string.Format("{0:0.###} {1}", tonSau, dvt));
                    Lit_CtDonGia.Text = rd["DonGia"] == DBNull.Value
                        ? "Không áp dụng"
                        : string.Format(CultureInfo.GetCultureInfo("vi-VN"), "{0:N0} đ / {1}", rd["DonGia"], Server.HtmlEncode(dvt));
                    Lit_CtLyDo.Text = rd["LyDo"] == DBNull.Value || string.IsNullOrWhiteSpace(rd["LyDo"].ToString())
                        ? "Không có ghi chú"
                        : Server.HtmlEncode(rd["LyDo"].ToString());

                    Pnl_ModalChiTietKho.Visible = true;
                }
            }
        }

        protected void Btn_DongChiTiet_Click(object sender, EventArgs e)
        {
            Pnl_ModalChiTietKho.Visible = false;
        }

        // ==================== GHI LỊCH SỬ KHO ====================
        private void GhiLichSu(SqlConnection conn, SqlTransaction tx, int maNL, string loaiDb, decimal thayDoi, decimal tonSau, decimal? donGia, string lyDo)
        {
            object maTK = Session["MaTaiKhoan"] ?? (object)DBNull.Value;

            string sql = @"
                INSERT INTO LichSuKho (MaNguyenLieu, LoaiDieuChinh, SoLuongThayDoi, TonSau, DonGia, LyDo, ThoiGian, MaTaiKhoan)
                VALUES (@MaNL, @Loai, @ThayDoi, @TonSau, @DonGia, @LyDo, CURRENT_TIMESTAMP, @MaTK)";

            using (SqlCommand cmd = new SqlCommand(sql, conn, tx))
            {
                cmd.Parameters.Add("@MaNL", SqlDbType.Int).Value = maNL;
                cmd.Parameters.Add("@Loai", SqlDbType.NVarChar, 20).Value = loaiDb;
                cmd.Parameters.Add(ParamDecimal("@ThayDoi", thayDoi, 18, 3));
                cmd.Parameters.Add(ParamDecimal("@TonSau", tonSau, 18, 3));
                cmd.Parameters.Add(ParamDecimal("@DonGia", donGia, 18, 0));
                cmd.Parameters.Add("@LyDo", SqlDbType.NVarChar, 200).Value = lyDo;
                cmd.Parameters.Add("@MaTK", SqlDbType.Int).Value = maTK;
                cmd.ExecuteNonQuery();
            }
        }

        protected void Btn_LamMoi_Click(object sender, EventArgs e)
        {
            ResetForm();
        }

        private void ResetForm()
        {
            Hf_MaNguyenLieu.Value = "";
            Txt_TenNguyenLieu.Text = "";
            Txt_DonViTinh.Text = "";
            Txt_SoLuong.Text = "";
            Txt_DonGia.Text = "";
            Txt_LyDo.Text = "";
            Ddl_LoaiDieuChinh.SelectedValue = "Nhap";
        }

        private int LaySoNguyen(SqlConnection conn, string sql)
        {
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                object val = cmd.ExecuteScalar();
                return val != null && val != DBNull.Value ? Convert.ToInt32(val) : 0;
            }
        }

        private void Alert(string message)
        {
            string safe = (message ?? "").Replace("\\", "\\\\").Replace("'", "\\'").Replace("\r", "").Replace("\n", " ");
            ScriptManager.RegisterStartupScript(this, GetType(), "toast_" + Guid.NewGuid().ToString("N"),
                "if(window.showKhoToast){showKhoToast('" + safe + "');}else{alert('" + safe + "');}", true);
        }
    }
}

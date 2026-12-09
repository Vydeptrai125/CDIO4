using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace BunDauQR.NhanVien
{
    public partial class DangNhap : Page
    {
        protected Panel pnlLoiDangNhap;
        protected Literal litLoiDangNhap;
        protected TextBox txtTenDangNhap;
        protected TextBox txtMatKhau;

        protected void Page_Init(object sender, EventArgs e)
        {
            Session["TrangDangNhapDaMo"] = true;
            ViewStateUserKey = Session.SessionID;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetNoStore();

            var trangLamViec = PhanQuyen.TrangLamViec(PhanQuyen.VaiTro(Session));
            if (!IsPostBack && trangLamViec != null)
            {
                Response.Redirect(trangLamViec, false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void btnXacNhanDangNhap_Click(object sender, EventArgs e)
        {
            string user = txtTenDangNhap.Text.Trim();
            string pass = txtMatKhau.Text;

            if (string.IsNullOrEmpty(user) || string.IsNullOrWhiteSpace(pass))
            {
                HienLoiDangNhap("Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.");
                return;
            }

            if (user.Length > 50)
            {
                HienLoiDangNhap("Tên đăng nhập hoặc mật khẩu không chính xác.");
                return;
            }

            string diaChi = Request.UserHostAddress;
            if (!XacThucMatKhau.ChoThuDangNhap(diaChi, user))
            {
                HienLoiDangNhap("Bạn đã thử đăng nhập quá nhiều lần. Vui lòng thử lại sau.");
                return;
            }

            string connStr = XuLy.ConnStr;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string sql = @"SELECT TOP 1 MaTaiKhoan, TenDangNhap, HoTen, VaiTro, MatKhauHash
                       FROM dbo.TaiKhoan
                       WHERE TenDangNhap = @User";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.Add("@User", SqlDbType.NVarChar, 50).Value = user;

                    conn.Open();
                    using (SqlDataReader rd = cmd.ExecuteReader())
                    {
                        if (!rd.Read() || !XacThucMatKhau.Khop(pass, Convert.ToString(rd["MatKhauHash"])))
                        {
                            HienLoiDangNhap("Tên đăng nhập hoặc mật khẩu không chính xác.");
                            return;
                        }

                        string vaiTro = rd["VaiTro"] != DBNull.Value ? rd["VaiTro"].ToString().Trim() : "";
                        string trangLamViec = PhanQuyen.TrangLamViec(vaiTro);
                        if (trangLamViec == null)
                        {
                            HienLoiDangNhap("Tài khoản chưa được cấp vai trò truy cập.");
                            return;
                        }
                        string hoTen = rd["HoTen"] != DBNull.Value ? rd["HoTen"].ToString().Trim() : user;

                        Session["MaTaiKhoan"] = rd["MaTaiKhoan"];
                        Session["TenDangNhap"] = rd["TenDangNhap"].ToString().Trim();
                        Session["HoTen"] = hoTen;
                        Session["VaiTro"] = vaiTro;
                        if (vaiTro == PhanQuyen.Admin)
                            Session["Admin"] = Session["TenDangNhap"];
                        else
                            Session.Remove("Admin");

                        XacThucMatKhau.DangNhapThanhCong(diaChi, user);
                        pnlLoiDangNhap.Visible = false;
                        txtMatKhau.Text = string.Empty;

                        var cookie = FormsAuthentication.GetAuthCookie(Session["TenDangNhap"].ToString(), false);
                        cookie.Secure = cookie.Secure || Request.IsSecureConnection
                            || DiaChiCongKhai.DocDiaChiGoc() != null;
                        Response.Cookies.Add(cookie);
                        Response.Redirect(trangLamViec, false);
                        Context.ApplicationInstance.CompleteRequest();
                        return;
                    }
                }
            }
        }

        private void HienLoiDangNhap(string thongBao)
        {
            pnlLoiDangNhap.Visible = true;
            litLoiDangNhap.Text = thongBao;
        }
    }
}

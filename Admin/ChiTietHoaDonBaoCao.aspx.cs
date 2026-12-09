using System;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;

namespace BunDauQR.Admin
{
    public partial class ChiTietHoaDonBaoCao : TrangBaoCaoAdmin
    {
        protected HoaDonBaoCao HoaDon;
        protected string Loi;
        protected decimal TienHang;
        protected bool DaThanhToan { get { return HoaDon.TrangThai == "DaThanhToan"; } }
        private bool TuQuanLyThanhToan { get { return Request.QueryString["scope"] == "payment"; } }

        protected override bool CoQuyen(string vaiTro)
        {
            return TuQuanLyThanhToan ? QuanLyThanhToan.CoQuyenThuNgan(vaiTro) : base.CoQuyen(vaiTro);
        }

        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);
            long ma;
            try
            {
                if (long.TryParse(Request.QueryString["id"], NumberStyles.None, BatBien, out ma) && ma > 0)
                    HoaDon = BaoCaoDuLieu.DocHoaDon(ma, TuQuanLyThanhToan);
                if (HoaDon == null)
                {
                    Response.StatusCode = 404;
                    Response.TrySkipIisCustomErrors = true;
                    Loi = TuQuanLyThanhToan ? "Không tìm thấy hóa đơn." : "Không tìm thấy hóa đơn đã thanh toán.";
                    return;
                }
                TienHang = HoaDon.Mon.Sum(mon => mon.ThanhTien);
            }
            catch (Exception ex) when (ex is SqlException || ex is InvalidOperationException)
            {
                GhiLoi(ex);
                Loi = "Không thể tải chi tiết hóa đơn. Vui lòng thử lại sau.";
            }
        }
    }
}

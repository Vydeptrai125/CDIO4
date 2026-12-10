using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;

namespace BunDauQR.nhanVienPhucVu
{
    public partial class ChoPhucVu : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var master = Master as DashboardNhanVien;
            if (master != null)
            {
                master.PageTitle = "Món chờ phục vụ";
                master.PageSubTitle = "Nhận thông báo món hoàn thành từ bếp và xác nhận đã phục vụ";
            }
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static ChoPhucVuResponseDto LayDanhSachChoPhucVu()
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.NhanVien))
                return PhanQuyen.TuChoiApi<ChoPhucVuResponseDto>();
            return PhucVuService.LayDanhSachChoPhucVu();
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacPhucVuDto XacNhanPhucVu(long maChiTiet)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.NhanVien))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacPhucVuDto>();
            return PhucVuService.XacNhanPhucVu(maChiTiet);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacPhucVuDto XacNhanPhucVuNhieu(long[] maChiTiets)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.NhanVien))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacPhucVuDto>();
            return PhucVuService.XacNhanPhucVuNhieu(maChiTiets);
        }
    }
}

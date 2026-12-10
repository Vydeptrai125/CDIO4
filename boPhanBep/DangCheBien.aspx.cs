using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;

namespace BunDauQR.boPhanBep
{
    public partial class DangCheBien : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var master = Master as DashboardBep;
            if (master != null)
            {
                master.PageTitle = "Đang chế biến";
                master.PageSubTitle = "Theo dõi các món đang nấu và báo hoàn thành cho nhân viên phục vụ";
            }
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static DanhSachMonTrangThaiResponseDto LayDangCheBien()
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<DanhSachMonTrangThaiResponseDto>();
            return BepService.LayDanhSachMonTheoTrangThai("DangCheBien");
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacBepDto BaoHoanThanh(long maChiTiet)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacBepDto>();
            return BepService.BaoHoanThanh(maChiTiet, Convert.ToInt32(HttpContext.Current.Session["MaTaiKhoan"]));
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacBepDto BaoHoanThanhNhieu(long[] maChiTiets)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacBepDto>();
            return BepService.BaoHoanThanhNhieu(maChiTiets, Convert.ToInt32(HttpContext.Current.Session["MaTaiKhoan"]));
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacBepDto HuyMon(long maChiTiet, string lyDo)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacBepDto>();
            return BepService.HuyChiTietMon(maChiTiet, lyDo, true);
        }
    }
}

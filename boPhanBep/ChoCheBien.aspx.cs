using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;

namespace BunDauQR.boPhanBep
{
    public partial class ChoCheBien : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var master = Master as DashboardBep;
            if (master != null)
            {
                master.PageTitle = "Chờ chế biến";
                master.PageSubTitle = "Nhận món để bắt đầu chế biến hoặc báo hết món";
            }
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static DanhSachMonTrangThaiResponseDto LayChoCheBien()
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<DanhSachMonTrangThaiResponseDto>();
            return BepService.LayDanhSachMonTheoTrangThai("ChoCheBien");
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacBepDto BatDauCheBien(long maChiTiet)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacBepDto>();
            return BepService.BatDauCheBien(maChiTiet);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacBepDto BatDauCheBienNhieu(long[] maChiTiets)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacBepDto>();
            return BepService.BatDauCheBienNhieu(maChiTiets);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacBepDto BaoHetMon(int maMon)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacBepDto>();
            return BepService.BaoHetMon(maMon);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacBepDto HuyMon(long maChiTiet, string lyDo)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacBepDto>();
            return BepService.HuyChiTietMon(maChiTiet, lyDo, false);
        }
    }
}

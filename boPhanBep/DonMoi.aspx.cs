using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;

namespace BunDauQR.boPhanBep
{
    public partial class DonMoi : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var master = Master as DashboardBep;
            if (master != null)
            {
                master.PageTitle = "Đơn mới";
                master.PageSubTitle = "Nhận thông báo đơn mới và xem chi tiết món khách vừa đặt";
            }
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static DonMoiResponseDto LayDonMoi()
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.Bep))
                return PhanQuyen.TuChoiApi<DonMoiResponseDto>();
            return BepService.LayDanhSachDonMoi();
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object BaoAdminNhapGap(string ghiChu)
        {
            var session = HttpContext.Current.Session;
            if (!PhanQuyen.ChoPhep(session, PhanQuyen.Bep))
                return new { ok = false, thongBao = "Không có quyền thực hiện." };

            string nguoiGui = Convert.ToString(session["HoTen"] ?? session["TenDangNhap"] ?? "Bộ phận Bếp");
            string emailMsg;
            CanhBaoKhoService.TaoYeuCauTuBep(nguoiGui, ghiChu, out emailMsg);
            return new
            {
                ok = true,
                thongBao = "Đã gửi thông báo nhập hàng gấp lên Admin!" + (emailMsg.Contains("thành công") ? " (Đã gửi Email)" : "")
            };
        }
    }
}

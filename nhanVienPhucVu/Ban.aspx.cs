using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;

namespace BunDauQR.nhanVienPhucVu
{
    public partial class Ban : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var master = Master as DashboardNhanVien;
            if (master != null)
            {
                master.PageTitle = "Bàn & dọn bàn";
                master.PageSubTitle = "Theo dõi tình trạng bàn và dọn bàn sau khi khách thanh toán";
            }
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static DanhSachBanResponseDto LayDanhSachBan()
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.NhanVien))
                return PhanQuyen.TuChoiApi<DanhSachBanResponseDto>();
            return PhucVuService.LayDanhSachBan();
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacPhucVuDto DonBan(int maBan, string maPhien)
        {
            var session = HttpContext.Current.Session;
            if (!PhanQuyen.ChoPhep(session, PhanQuyen.NhanVien))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacPhucVuDto>();
            Guid phien;
            if (maBan <= 0 || !Guid.TryParse(maPhien, out phien))
                return new KetQuaThaoTacPhucVuDto { thongBao = "Phiên bàn không hợp lệ. Vui lòng làm mới danh sách." };
            return PhucVuService.DonBan(maBan, phien, Convert.ToInt32(session["MaTaiKhoan"]));
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacPhucVuDto DonTatCaBanDaXong()
        {
            var session = HttpContext.Current.Session;
            if (!PhanQuyen.ChoPhep(session, PhanQuyen.NhanVien))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacPhucVuDto>();
            return PhucVuService.DonTatCaBanDaXong(Convert.ToInt32(session["MaTaiKhoan"]));
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacPhucVuDto DoiBan(int maBanCu, string maPhien, int maBanMoi)
        {
            var session = HttpContext.Current.Session;
            if (!PhanQuyen.ChoPhep(session, PhanQuyen.NhanVien))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacPhucVuDto>();
            Guid phien;
            if (maBanCu <= 0 || maBanMoi <= 0 || !Guid.TryParse(maPhien, out phien))
                return new KetQuaThaoTacPhucVuDto { thongBao = "Thông tin bàn hoặc phiên không hợp lệ." };
            return PhucVuService.DoiBan(maBanCu, phien, maBanMoi);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static KetQuaThaoTacPhucVuDto MoGoiMon(int maBan)
        {
            if (!PhanQuyen.ChoPhep(HttpContext.Current.Session, PhanQuyen.NhanVien))
                return PhanQuyen.TuChoiApi<KetQuaThaoTacPhucVuDto>();
            return PhucVuService.MoGoiMon(maBan);
        }
    }
}

<%@ Page Title="Quản lý thanh toán" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="false"
    CodeBehind="QuanLyThanhToan.aspx.cs" Inherits="BunDauQR.Admin.QuanLyThanhToan" %>
<%@ Import Namespace="System.Linq" %>

<asp:Content ID="PaymentHead" ContentPlaceHolderID="head" runat="server">
    <style>
        .payment-admin .pay-panel { background: #fff; border: 1px solid #e5d8d4; border-radius: 1rem; padding: 1.25rem; }
        .payment-admin .pay-field { border: 1px solid #e5d8d4; border-radius: .65rem; padding: .5rem .65rem; min-height: 2.5rem; }
        .payment-admin .pay-link { display: inline-block; padding: .4rem .65rem; border-radius: .65rem; background: #fff1f3; color: #5c0016; font-weight: 700; font-size: .8125rem; }
        .payment-admin .pay-link:hover { background: #ffdada; }
        .payment-admin :is(a,button,input,select):focus-visible { outline: 2px solid #850024; outline-offset: 2px; }
        .payment-admin .pay-money { font-variant-numeric: tabular-nums; overflow-wrap: anywhere; }
        .payment-admin .pay-receipt { display: block; width: 100%; height: min(32rem, 65vh); border: 1px solid #e5d8d4; border-radius: .75rem; }
        .staff-invoices .pay-panel, .staff-invoices .pay-field, .staff-invoices .pay-receipt { border-color: #e6e8ea; }
        .staff-invoices .pay-panel { box-shadow: 0 1px 2px rgba(0, 0, 0, .05); }
        .staff-invoices .pay-field { background: #fff; }
        .staff-invoices .text-on-surface-variant { color: #574144; }
        .staff-invoices .text-primary { color: #881337; }
        .staff-invoices .bg-surface-container-low { background: #f2f4f6; }
        .staff-invoices .divide-outline-variant > :not([hidden]) ~ :not([hidden]) { border-color: #e6e8ea; }
        .staff-invoices .bg-primary-container { background: #881337; }
        .staff-invoices .bg-primary-container:hover { background: #640023; }
    </style>
</asp:Content>

<asp:Content ID="PaymentBreadcrumb" ContentPlaceHolderID="BreadcrumbContent" runat="server">
    <%: GiaoDienPhucVu ? "Quản lý hóa đơn" : "Quản lý thanh toán" %>
</asp:Content>

<asp:Content ID="PaymentBody" ContentPlaceHolderID="MainContent" runat="server">
    <div class="payment-admin flex flex-col gap-6 <%: GiaoDienPhucVu ? "staff-invoices w-full" : "max-w-7xl mx-auto" %>">
        <% if (!GiaoDienPhucVu) { %>
        <section class="rounded-2xl bg-gradient-to-r from-primary via-[#75001d] to-primary-container px-6 py-6 sm:px-8 text-white shadow-card">
            <div class="flex items-center gap-4">
                <span class="material-symbols-outlined grid place-items-center w-12 h-12 shrink-0 rounded-2xl bg-white/15" aria-hidden="true">payments</span>
                <div>
                    <h1 class="font-display font-extrabold text-xl sm:text-2xl">Quản lý thanh toán</h1>
                    <p class="mt-1 text-sm text-white/80">Xem hóa đơn, xác nhận thu tiền và làm trống bàn.</p>
                </div>
            </div>
        </section>
        <% } %>

        <% if (Loi != null) { %><p role="alert" class="rounded-xl bg-red-50 p-4 text-sm text-red-800"><%: Loi %></p><% } %>
        <% if (ThongBao != null) { %><p role="status" class="rounded-xl bg-emerald-50 p-4 text-sm text-emerald-800"><%: ThongBao %></p><% } %>
        <% if (DuLieu != null) { %>
            <section class="grid grid-cols-2 sm:grid-cols-4 gap-4" aria-label="Tổng quan hóa đơn">
                <div class="pay-panel shadow-card"><h2 class="text-sm text-on-surface-variant">Tổng hóa đơn</h2><p class="mt-1 text-2xl font-extrabold"><%: So(DuLieu.SoCho + DuLieu.SoDaTra) %></p></div>
                <div class="pay-panel shadow-card"><h2 class="text-sm text-on-surface-variant">Chờ thanh toán</h2><p class="mt-1 text-2xl font-extrabold text-amber-800"><%: So(DuLieu.SoCho) %></p></div>
                <div class="pay-panel shadow-card"><h2 class="text-sm text-on-surface-variant">Đã thanh toán</h2><p class="mt-1 text-2xl font-extrabold text-emerald-800"><%: So(DuLieu.SoDaTra) %></p></div>
                <div class="pay-panel shadow-card <%: DuLieu.SoCanHoan > 0 ? "border-red-300 bg-red-50/40" : "" %>">
                    <h2 class="text-sm <%: DuLieu.SoCanHoan > 0 ? "text-red-800 font-bold" : "text-on-surface-variant" %>">Cần hoàn tiền</h2>
                    <p class="mt-1 text-2xl font-extrabold <%: DuLieu.SoCanHoan > 0 ? "text-red-700" : "text-on-surface-variant" %>"><%: So(DuLieu.SoCanHoan) %></p>
                </div>
            </section>

            <section class="pay-panel shadow-card" aria-labelledby="payment-list-title">
                <div class="flex flex-wrap justify-between items-center gap-3">
                    <h2 id="payment-list-title" class="font-display font-extrabold">Danh sách hóa đơn</h2>
                    <a href="<%: LienKet(0, Trang) %>" class="pay-link">Làm mới</a>
                </div>
                <div class="flex flex-wrap items-end gap-3 mt-4">
                    <label class="grid gap-1 text-xs font-semibold">Mã hóa đơn hoặc tên bàn
                        <input class="pay-field text-sm max-w-full" type="search" name="searchText" maxlength="50" value="<%: Tim %>" placeholder="HD-1 hoặc Bàn 01" />
                    </label>
                    <label class="grid gap-1 text-xs font-semibold">Trạng thái
                        <select class="pay-field text-sm" name="searchStatus">
                            <option value="all" <%= Loc == "all" ? "selected" : "" %>>Tất cả</option>
                            <option value="ChoThanhToan" <%= Loc == "ChoThanhToan" ? "selected" : "" %>>Chờ thanh toán</option>
                            <option value="DaThanhToan" <%= Loc == "DaThanhToan" ? "selected" : "" %>>Đã thanh toán</option>
                            <option value="CanHoanTien" <%= Loc == "CanHoanTien" ? "selected" : "" %>>Cần hoàn tiền</option>
                        </select>
                    </label>
                    <button type="submit" name="paymentSearch" value="1" class="rounded-xl bg-primary-container hover:bg-primary px-4 py-2.5 text-sm font-bold text-white">Tìm hóa đơn</button>
                </div>

                <% if (DuLieu.DanhSach.Count == 0) { %>
                    <p class="py-8 text-center text-sm text-on-surface-variant">Không có hóa đơn phù hợp.</p>
                <% } else { %>
                    <div class="overflow-x-auto mt-4" role="region" aria-label="Bảng hóa đơn" tabindex="0">
                        <table class="w-full min-w-[690px] text-sm text-left">
                            <thead class="bg-surface-container-low text-on-surface-variant">
                                <tr>
                                    <th scope="col" class="p-3">Mã hóa đơn</th><th scope="col" class="p-3">Bàn</th>
                                    <th scope="col" class="p-3">Thời gian tạo</th><th scope="col" class="p-3 text-right">Tổng tiền</th>
                                    <th scope="col" class="p-3">Phương thức</th><th scope="col" class="p-3">Trạng thái</th><th scope="col" class="p-3">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-outline-variant">
                            <% foreach (var dong in DuLieu.DanhSach) {
                                   bool canHoan = dong.TienCanHoan > 0; %>
                                <tr class="<%: canHoan ? "bg-amber-50/60" : "" %>">
                                    <td class="p-3 font-bold text-primary whitespace-nowrap">
                                        <a class="hover:underline" href="<%: LienKet(dong.Ma, Trang) %>">HD-<%: dong.Ma %></a>
                                    </td><td class="p-3"><%: dong.Ban %></td>
                                    <td class="p-3 whitespace-nowrap"><%: NgayGio(dong.NgayTao) %></td>
                                    <td class="p-3 text-right font-bold whitespace-nowrap"><%: Tien(dong.Tong) %></td>
                                    <td class="p-3"><%: TenPhuongThuc(dong.PhuongThuc) %></td>
                                    <td class="p-3">
                                        <div class="flex flex-wrap items-center gap-1.5">
                                            <span class="inline-block rounded-lg px-2 py-1 text-xs font-bold <%: dong.TrangThai == "DaThanhToan" ? "bg-emerald-50 text-emerald-800" : "bg-amber-50 text-amber-800" %>"><%: TenTrangThai(dong.TrangThai) %></span>
                                            <% if (canHoan) { %>
                                                <span class="inline-flex items-center gap-1 rounded-lg bg-red-100 px-2 py-1 text-xs font-bold text-red-800">
                                                    <span class="w-1.5 h-1.5 rounded-full bg-red-600 animate-pulse"></span>
                                                    Cần hoàn <%: Tien(dong.TienCanHoan) %>
                                                </span>
                                            <% } %>
                                        </div>
                                    </td>
                                    <td class="p-3 whitespace-nowrap"><a class="pay-link <%: canHoan ? "!bg-red-600 !text-white hover:!bg-red-700" : "" %>" href="<%: LienKet(dong.Ma, Trang) %>" aria-label="<%: (canHoan ? "Hoàn tiền HD-" : dong.TrangThai == "ChoThanhToan" && dong.PhienMo ? "Thanh toán HD-" : "Xem HD-") + dong.Ma %>"><%: canHoan ? "Hoàn tiền" : (dong.TrangThai == "ChoThanhToan" && dong.PhienMo ? "Thanh toán" : "Xem") %></a>
                                        <a class="pay-link" href="<%: LienKetIn(dong.Ma) %>" target="_blank" rel="noopener" aria-label="In HD-<%: dong.Ma %>">In</a></td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
                <% if (Trang > 1 || DuLieu.ConTrang) { %>
                    <nav aria-label="Trang hóa đơn" class="flex items-center gap-2 pt-4 text-xs">
                        <% if (Trang > 1) { %><a href="<%: LienKet(0, Trang - 1) %>" class="pay-link">Trang trước</a><% } %>
                        <span>Trang <%: So(Trang) %></span>
                        <% if (DuLieu.ConTrang && Trang < int.MaxValue) { %><a href="<%: LienKet(0, Trang + 1) %>" class="pay-link">Trang sau</a><% } %>
                    </nav>
                <% } %>
            </section>

            <% if (DuLieu.HoaDon != null) {
                   var don = DuLieu.HoaDon;
                   bool cho = don.TrangThai == "ChoThanhToan";
                   bool chuyenKhoan = don.PhuongThuc == "ChuyenKhoan";
                   bool dangCoLuot = DuLieu.CacKhoan.Any(k => k.TrangThai == "ChoThanhToan" && !k.QuaHan);
                   decimal conLai = Math.Max(0, don.Tong - DuLieu.DaDoiSoat); %>
                <section id="chi-tiet-hoa-don" class="pay-panel shadow-card scroll-mt-24" aria-labelledby="payment-detail-title">
                    <div class="flex flex-wrap justify-between items-center gap-3">
                        <div>
                            <h2 id="payment-detail-title" class="font-display font-extrabold">Chi tiết hóa đơn HD-<%: don.Ma %></h2>
                            <p class="text-sm text-on-surface-variant mt-1"><%: don.Ban %> · <%: TenTrangThai(don.TrangThai) %></p>
                        </div>
                        <a class="pay-link" href="<%: LienKet(0, Trang) %>">Đóng chi tiết</a>
                    </div>

                    <input type="hidden" name="paymentToken" value="<%: Token %>" />
                    <input type="hidden" name="paymentTotal" value="<%: don.Tong.ToString("0", BatBien) %>" />

                    <div class="grid grid-cols-1 xl:grid-cols-2 gap-5 mt-4">
                        <div class="min-w-0">
                            <p id="pay-receipt-error" class="mb-2 text-sm" role="status" hidden>
                                Khung không tải được hóa đơn.
                                <a class="underline" href="<%: LienKetIn(don.Ma) %>" target="_blank" rel="noopener">Mở hóa đơn ở tab mới</a>
                            </p>
                            <iframe class="pay-receipt" title="Nội dung hóa đơn HD-<%: don.Ma %>" src="<%: LienKetIn(don.Ma) %>"></iframe>
                        </div>
                        <section class="min-w-0" aria-labelledby="invoice-payment-title">
                            <h3 id="invoice-payment-title" class="mb-3 font-extrabold">Thanh toán</h3>
                            <% if (cho && don.PhienMo && don.Tong == 0) { %>
                                <button type="submit" name="paymentAction" value="zero" class="pay-link"
                                    data-payment-confirm="Xác nhận hóa đơn này có tổng 0 đ?">Xác nhận hóa đơn 0 đ</button>
                            <% } else if (chuyenKhoan) { %>
                                <h4 class="font-bold">Xác nhận thanh toán online</h4>
                                <p class="text-sm mt-1 pay-money">Đã xác nhận <%: Tien(DuLieu.DaDoiSoat) %><% if (cho) { %> · Còn phải thu <%: Tien(conLai) %><% } %></p>
                                <% if (DuLieu.DaDoiSoat > don.Tong) {
                                       decimal soTienHoan = DuLieu.DaDoiSoat - don.Tong; %>
                                    <div class="mt-2 rounded-xl border border-red-300 bg-red-50 p-3.5 text-xs text-red-900">
                                        <p class="font-bold text-sm">Cần hoàn lại khách: <%: Tien(soTienHoan) %></p>
                                        <p class="mt-0.5">Đã thu <%: Tien(DuLieu.DaDoiSoat) %> · Giá trị hóa đơn sau hủy món còn <%: Tien(don.Tong) %>.</p>
                                        <button type="submit" name="paymentAction" value="refund"
                                            data-payment-confirm="Xác nhận bạn đã hoàn lại <%: Tien(soTienHoan) %> cho khách của hóa đơn HD-<%: don.Ma %>?"
                                            class="mt-2.5 inline-flex items-center rounded-lg bg-red-600 hover:bg-red-700 px-3.5 py-2 text-xs font-bold text-white">
                                            Xác nhận đã hoàn tiền (<%: Tien(soTienHoan) %>)
                                        </button>
                                    </div>
                                <% } %>
                                <% if (cho) { %><p class="text-xs text-on-surface-variant mt-1">Đối chiếu mã yêu cầu, hóa đơn và số tiền. Mỗi yêu cầu chỉ xác nhận một lần.</p><% } %>
                                <% if (DuLieu.CacKhoan.Count == 0) { %><p class="text-sm text-on-surface-variant mt-4">Chưa có lượt đối soát cho hóa đơn này.</p><% } %>
                                <ul class="mt-3 divide-y divide-outline-variant">
                                <% foreach (var khoan in DuLieu.CacKhoan) { %>
                                    <li class="py-3">
                                        <p class="text-sm font-bold break-all"><%: khoan.Ma %></p>
                                        <p class="text-xs text-on-surface-variant"><%: TenTrangThaiKhoan(khoan) %> · <%: Tien(khoan.SoTien) %>
                                        <% if (khoan.TrangThai == "ChoThanhToan" || khoan.TrangThai == "HetHan") { %> · Hạn <%: NgayGio(khoan.HetHan) %><% } %></p>
                                        <% if (cho && don.PhienMo && (khoan.TrangThai == "ChoThanhToan" || khoan.TrangThai == "HetHan")
                                               && (!khoan.Ma.StartsWith("ON-", StringComparison.Ordinal) || (!khoan.QuaHan && khoan.TrangThai == "ChoThanhToan"))) { %>
                                            <% if (khoan.Ma.StartsWith("ON-", StringComparison.Ordinal) && khoan.SoTien > 0 && khoan.SoTien <= conLai) { %>
                                                <button type="submit" name="paymentAction" value="full:<%: khoan.Ma %>" class="pay-link mt-2"
                                                    data-payment-confirm="Xác nhận đủ <%: Tien(khoan.SoTien) %> cho yêu cầu này?">Xác nhận đủ <%: Tien(khoan.SoTien) %></button>
                                            <% } %>
                                            <div class="flex flex-wrap items-end gap-2 mt-2">
                                                <label class="grid gap-1 text-xs font-semibold">Số tiền xác nhận (đ)
                                                    <input name="amount-<%: khoan.Ma %>" type="text" inputmode="numeric" maxlength="18"
                                                        value="<%: khoan.Ma.StartsWith("ON-", StringComparison.Ordinal) ? khoan.SoTien.ToString("0", BatBien) : "" %>" class="pay-field text-sm w-36" />
                                                </label>
                                                <button type="submit" name="paymentAction" value="transfer:<%: khoan.Ma %>" class="pay-link"
                                                    data-payment-confirm="Xác nhận thanh toán theo số tiền vừa nhập?">Xác nhận thanh toán online</button>
                                            </div>
                                        <% } %>
                                    </li>
                                <% } %>
                                </ul>
                                <% if (cho && don.PhienMo && !dangCoLuot && conLai > 0) { %>
                                    <button type="submit" name="paymentAction" value="retry" class="pay-link mt-3"
                                        data-payment-confirm="Tạo lượt đối soát cho số tiền còn thiếu?">Tạo lượt đối soát mới</button>
                                <% } %>
                            <% } else if (cho && don.PhienMo && (don.PhuongThuc == "TienMat" || don.PhuongThuc == null)) { %>
                                <h4 class="font-bold">Thu tiền mặt</h4>
                                <p class="text-sm mt-1 pay-money">Số tiền cần thu <%: Tien(don.Tong) %></p>
                                <div class="mt-3 flex flex-wrap items-center gap-2">
                                    <button type="submit" name="paymentAction" value="cash"
                                        data-payment-confirm="Xác nhận đã thu đủ <%: Tien(don.Tong) %> cho hóa đơn này?"
                                        class="rounded-xl bg-primary-container hover:bg-primary px-4 py-2.5 text-sm font-bold text-white">Xác nhận thu tiền mặt</button>
                                    <button type="submit" name="paymentAction" value="cash_close"
                                        data-payment-confirm="Xác nhận thu đủ <%: Tien(don.Tong) %> và dọn trống <%: don.Ban %> luôn?"
                                        class="rounded-xl bg-emerald-700 hover:bg-emerald-800 px-4 py-2.5 text-sm font-bold text-white">Thu tiền &amp; Dọn bàn luôn</button>
                                </div>
                                <% if (don.PhuongThuc == null) { %>
                                    <button type="submit" name="paymentAction" value="retry" class="pay-link mt-3"
                                        data-payment-confirm="Ghi nhận phương thức thanh toán online cho hóa đơn này?">Ghi nhận thanh toán online</button>
                                <% } %>
                            <% } else if (cho && don.PhuongThuc == null) { %>
                                <p class="text-sm text-amber-800">Hóa đơn chưa ghi nhận phương thức thanh toán.</p>
                            <% } %>

                            <% if (GiaoDienPhucVu && don.PhienMo) { %>
                                <a class="pay-link mt-4" href="<%: ResolveUrl("~/nhanVienPhucVu/Ban.aspx") %>">Mở Bàn &amp; dọn bàn</a>
                            <% } else if (!don.PhienMo) { %>
                                <p class="mt-4 text-sm text-on-surface-variant">Phiên bàn đã đóng.</p>
                            <% } else if (!cho && DuLieu.ConDonMo) { %>
                                <p class="mt-4 text-sm text-on-surface-variant">Bàn còn đơn chưa thanh toán.</p>
                            <% } else if (!cho && DuLieu.ConMonChuaPhucVu) { %>
                                <p class="mt-4 text-sm text-on-surface-variant">Bàn còn món chưa phục vụ.</p>
                            <% } else if (!cho) { %>
                                <button type="submit" name="paymentAction" value="close" class="pay-link mt-4"
                                    data-payment-confirm="Đóng phiên và làm trống bàn <%: don.Ban %>?">Làm trống bàn</button>
                            <% } %>
                        </section>
                    </div>
                </section>
            <% } %>
        <% } %>
    </div>
    <script>
        const receiptFrame = document.querySelector(".pay-receipt");
        if (receiptFrame) {
            const receiptError = document.getElementById("pay-receipt-error");
            const checkReceipt = () => {
                const receiptDocument = receiptFrame.contentDocument;
                receiptError.hidden = Boolean(receiptDocument && receiptDocument.querySelector("[data-receipt-ready]"));
            };
            receiptFrame.addEventListener("load", checkReceipt);
            window.addEventListener("load", checkReceipt, { once: true });
        }

        document.querySelectorAll("[data-payment-confirm]").forEach(button => {
            button.addEventListener("click", event => {
                if (!window.confirm(button.dataset.paymentConfirm)) event.preventDefault();
            });
        });
    </script>
</asp:Content>

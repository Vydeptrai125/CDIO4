<%@ Page Title="Thanh Toán" Language="C#" MasterPageFile="~/KH/GDC.Master" AutoEventWireup="true" CodeBehind="ThanhToan.aspx.cs" Inherits="BunDauQR.KH.ThanhToan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<div class="flex flex-col w-full">

    <% if (!DangTraCuu) { %>
    <!-- Thanh trên cùng -->
    <div class="py-space-md flex flex-wrap items-center justify-between gap-space-md">
        <div class="flex items-center gap-space-sm">
            <a href='<%= ResolveUrl("~/KH/GioHang.aspx") %>' class="flex items-center gap-1 text-on-surface-variant hover:text-primary transition-colors font-label-md text-label-md">
                <span class="material-symbols-outlined text-[18px]">arrow_back</span>
                <%= BunDauQR.KH.NgonNguKH.T("Quay lại giỏ hàng", "Back to cart") %>
            </a>
            <span class="text-outline-variant font-label-sm">/</span>
            <span class="px-2 py-0.5 rounded-full bg-secondary-fixed text-on-secondary-fixed font-label-sm text-label-sm"><%= BunDauQR.KH.NgonNguKH.T("Gửi món và chọn cách trả", "Send order &amp; choose payment") %></span>
        </div>
    </div>
    <% } %>

    <asp:Panel ID="pnlTraCuuYeuCau" runat="server" Visible="false" CssClass="max-w-lg w-full mx-auto mt-6 p-5 rounded-2xl bg-white shadow-sm">
        <h1 class="text-xl font-bold text-primary"><%= BunDauQR.KH.NgonNguKH.T("Yêu cầu thanh toán online", "Online payment request") %></h1>
        <p class="mt-3 font-semibold" role="status"><%: TrangThaiTraCuu %></p>
        <% if (MaTraCuu != null) { %>
            <dl class="mt-4 space-y-2">
                <dt class="text-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Mã yêu cầu", "Request code") %></dt>
                <dd class="break-all font-mono"><%: MaTraCuu %></dd>
                <dt class="text-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Số tiền", "Amount") %></dt>
                <dd class="text-lg font-bold"><%: TienTraCuu %></dd>
                <% if (HanTraCuu != null) { %>
                    <dt class="text-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Thời gian còn lại khi cập nhật", "Time remaining at last refresh") %></dt>
                    <dd><%: HanTraCuu %></dd>
                <% } %>
            </dl>
            <p class="mt-4 text-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Đưa mã yêu cầu cho nhân viên để đối chiếu.", "Show this request code to staff for verification.") %></p>
            <a class="mt-2 inline-flex min-h-11 items-center font-bold text-primary underline"
               href='<%: ResolveUrl("~/KH/ThanhToan.aspx?yeuCau=" + Uri.EscapeDataString(MaTraCuu)) %>'><%= BunDauQR.KH.NgonNguKH.T("Cập nhật trạng thái", "Refresh status") %></a>
            <% if (UrlXuLyYeuCau != null) { %>
                <a class="mt-2 flex min-h-11 items-center font-bold text-primary underline"
                   href='<%: UrlXuLyYeuCau %>'><%= BunDauQR.KH.NgonNguKH.T("Mở hóa đơn để xác nhận", "Open bill to confirm") %></a>
            <% } %>
        <% } %>
    </asp:Panel>

    <asp:Panel ID="pnlMsg" runat="server" Visible="false" CssClass="mb-space-md" role="alert"><asp:Literal ID="litMsg" runat="server" /></asp:Panel>
    <asp:Panel ID="pnlXacNhanBan" runat="server" Visible="false" CssClass="max-w-lg rounded-2xl border border-outline-variant bg-white p-4 mb-6">
        <h2 class="font-bold text-primary text-lg"><%= BunDauQR.KH.NgonNguKH.T("Xác nhận bạn đang ngồi tại bàn", "Confirm you are seated at this table") %></h2>
        <p class="mt-1 mb-3 text-sm"><%= BunDauQR.KH.NgonNguKH.T("Nhờ nhân viên mở phiên gọi món rồi nhập mã xác nhận của bàn. Mã thay đổi theo mỗi lượt khách.", "Ask a staff member to open your table session and enter the table code. The code changes for each guest group.") %></p>
        <label for="<%= txtMaXacNhanBan.ClientID %>" class="block text-sm font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Mã xác nhận", "Confirmation code") %></label>
        <div class="flex flex-wrap gap-2 mt-1">
            <asp:TextBox ID="txtMaXacNhanBan" runat="server" autocomplete="off" MaxLength="8" CssClass="min-h-11 border rounded-lg px-3 font-mono uppercase" />
            <asp:Button ID="btnXacNhanBan" runat="server" OnClick="btnXacNhanBan_Click" Text="Xác nhận bàn" CssClass="min-h-11 rounded-lg cursor-pointer bg-primary-container text-white px-4 font-semibold" />
        </div>
    </asp:Panel>
    <% if (HoaDonDaGui == null && LuotTrenThietBi.Length > 0) { %>
        <a class="inline-flex items-center min-h-11 font-bold text-primary underline" href='<%: ResolveUrl(UrlLuotGoi(LuotTrenThietBi[0])) %>'><%= BunDauQR.KH.NgonNguKH.T("Xem các lượt đã gửi trên thiết bị này", "View orders sent from this device") %></a>
    <% } %>

    <!-- ===== GIỎ TRỐNG ===== -->
    <asp:Panel ID="pnlEmpty" runat="server" CssClass="flex flex-col items-center justify-center py-20 text-center bg-surface-container-lowest rounded-2xl p-space-lg shadow-sm mb-space-xl">
        <span class="material-symbols-outlined text-[48px] text-on-surface-variant/40 mb-2">receipt_long</span>
        <h3 class="font-headline-sm text-headline-sm text-on-surface font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Chưa có món nào cần thanh toán", "No items to check out") %></h3>
        <p class="font-body-md text-body-md text-on-surface-variant max-w-sm mt-1"><%= BunDauQR.KH.NgonNguKH.T("Hãy quay lại thực đơn để chọn món trước nhé!", "Go back to the menu to choose your dishes first!") %></p>
        <a href='<%= ResolveUrl("~/KH/Menu.aspx") %>' class="mt-4 px-space-md py-2.5 rounded-xl bg-primary-container text-on-primary hover:bg-primary font-label-lg text-label-lg font-semibold transition-colors"><%= BunDauQR.KH.NgonNguKH.T("Xem thực đơn", "Browse menu") %></a>
    </asp:Panel>

    <!-- ===== ĐÃ GỬI BẾP ===== -->
    <asp:Panel ID="pnlDone" runat="server" CssClass="max-w-xl mx-auto w-full mb-space-xl">
        <div class="bg-surface-container-lowest rounded-2xl p-space-lg shadow-md flex flex-col items-center text-center gap-space-sm">
            <div class="w-16 h-16 rounded-full bg-tertiary-fixed flex items-center justify-center text-tertiary-container shadow-sm">
                <span class="material-symbols-outlined text-[32px]">soup_kitchen</span>
            </div>
            <h2 id="doneHeading" class="font-headline-md text-headline-md text-primary font-semibold"><%: DonDaHuy ? BunDauQR.KH.NgonNguKH.T("Đơn đã hủy", "Order cancelled") : BunDauQR.KH.NgonNguKH.T("Đã gửi món tới bếp", "Order sent to kitchen") %></h2>
            <strong id="doneStatusBadge" class="rounded-full bg-surface-container px-3 py-1.5 text-primary"><%: TrangThaiThanhToan %></strong>
            <p class="font-body-md text-body-md text-on-surface-variant"><asp:Literal ID="litDoneNote" runat="server" /></p>
            <div class="w-full mt-space-sm p-space-md rounded-xl bg-surface-container flex flex-col gap-2 font-body-md text-body-md">
                <div class="flex justify-between"><span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Mã đơn", "Order #") %></span><span class="font-semibold text-on-surface">#<asp:Literal ID="litDoneMa" runat="server" /></span></div>
                <div class="flex justify-between"><span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Bàn", "Table") %></span><span id="doneTableText" class="font-semibold text-on-surface"><asp:Literal ID="litDoneBan" runat="server" /></span></div>
                <div class="flex justify-between"><span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Phương thức", "Method") %></span><span class="font-semibold text-on-surface"><asp:Literal ID="litDonePT" runat="server" /></span></div>
                <div class="flex justify-between"><span class="text-on-surface-variant"><asp:Literal ID="litDoneTienLabel" runat="server" /></span><span class="font-title-lg text-title-lg font-bold text-primary"><asp:Literal ID="litDoneTien" runat="server" /></span></div>
                <% if (LuotHienTai != null && !string.IsNullOrEmpty(LuotHienTai.MaYeuCauOnline)) { %>
                    <div class="text-left text-sm"><span class="block text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Mã yêu cầu thanh toán", "Payment request code") %></span><strong class="break-all"><%: LuotHienTai.MaYeuCauOnline %></strong></div>
                <% } %>
                <% if (HoaDonDaGui != null) { %>
                    <div class="flex justify-between"><span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Tổng hóa đơn", "Total bill") %> #<%: HoaDonDaGui.MaDonHang %></span><strong id="doneTotalBill"><%: BunDauQR.XuLy.Vnd(HoaDonDaGui.TongTien) %></strong></div>
                    <div class="flex justify-between"><span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Còn phải thu", "Balance due") %></span><strong id="doneBalanceDue"><%: BunDauQR.XuLy.Vnd(ConPhaiThu) %></strong></div>
                    <div id="doneRefundBox" class='<%= TienHoanLai > 0 ? "mt-1 rounded-lg bg-amber-50 border border-amber-300 px-3 py-2 text-left text-xs text-amber-900" : "hidden mt-1 rounded-lg bg-amber-50 border border-amber-300 px-3 py-2 text-left text-xs text-amber-900" %>'>
                        <strong><%= BunDauQR.KH.NgonNguKH.T("Cần hoàn lại khách:", "Refund due:") %> <span id="doneRefundAmount"><%: BunDauQR.XuLy.Vnd(TienHoanLai) %></span></strong>
                        <span class="block mt-0.5"><%= BunDauQR.KH.NgonNguKH.T("Vui lòng báo nhân viên để nhận lại tiền chênh lệch sau khi hủy món.", "Please notify staff to receive the refund for cancelled item(s).") %></span>
                    </div>
                    <p class="text-left text-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Các lượt cùng bàn và cùng cách trả có thể được gộp vào một hóa đơn.", "Orders from the same table with the same payment method may be combined into one bill.") %></p>
                <% } %>
            </div>
            <% if (UrlAnhQrThanhToan != null && !DaThanhToan && !DonDaHuy && !HoaDonDaGui.YeuCauOnlineHetHan) { %>
                <div class="w-full rounded-xl border border-outline-variant p-3">
                    <p class="font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Quét QR để xem yêu cầu thanh toán", "Scan QR to view payment request") %></p>
                    <img src='<%: UrlAnhQrThanhToan %>' alt='<%= BunDauQR.KH.NgonNguKH.T("QR tra cứu yêu cầu thanh toán", "Payment request QR code") %>' width="200" height="200"
                         referrerpolicy="no-referrer" class="mx-auto mt-2" />
                    <a class="inline-flex min-h-11 items-center font-semibold text-primary underline"
                       href='<%: UrlTraCuu %>'><%= BunDauQR.KH.NgonNguKH.T("Mở yêu cầu trên điện thoại này", "Open request on this phone") %></a>
                </div>
            <% } %>
            <% if (LuotHienTai != null) { %>
                <div class="w-full text-left">
                    <h3 class="font-bold mb-2"><%= BunDauQR.KH.NgonNguKH.T("Trạng thái các món trong hóa đơn", "Dish status in this order") %></h3>
                    <div class="flex flex-col gap-2">
                        <asp:Repeater ID="rptDoneItems" runat="server" OnItemCommand="rptDoneItems_ItemCommand">
                            <ItemTemplate>
                                <div data-ct='<%# Eval("MaChiTiet") %>' class="js-done-item flex items-center justify-between gap-2 rounded-xl border border-outline-variant/60 bg-surface-container-low px-3 py-2.5 text-sm">
                                    <div class="min-w-0">
                                        <div class="js-dish-title font-semibold text-on-surface <%# Convert.ToString(Eval("TrangThai")) == "DaHuy" ? "line-through opacity-60" : "" %>">
                                            <%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %> × <%# Eval("SoLuong") %>
                                        </div>
                                        <div class="mt-0.5 flex flex-wrap items-center gap-1.5 text-xs">
                                            <span class="js-dish-status px-2 py-0.5 rounded-full font-semibold <%# Convert.ToString(Eval("TrangThai")) == "DaHuy" ? "bg-rose-100 text-rose-700" : Convert.ToString(Eval("TrangThai")) == "DangCheBien" ? "bg-amber-100 text-amber-800" : Convert.ToString(Eval("TrangThai")) == "SanSangPhucVu" ? "bg-sky-100 text-sky-800" : Convert.ToString(Eval("TrangThai")) == "DaPhucVu" ? "bg-emerald-100 text-emerald-800" : "bg-surface-container text-on-surface-variant" %>">
                                                <%#: TenTrangThaiMon(Eval("TrangThai")) %>
                                            </span>
                                            <span class="js-dish-cooking-hint text-[11px] text-on-surface-variant <%# Convert.ToString(Eval("TrangThai")) == "DangCheBien" ? "" : "hidden" %>"><%= BunDauQR.KH.NgonNguKH.T("Gọi nhân viên nếu muốn đổi/hủy", "Ask staff to change/cancel") %></span>
                                        </div>
                                    </div>
                                    <asp:LinkButton ID="btnHuyMonKH" runat="server" CommandName="huy" CommandArgument='<%# Eval("MaChiTiet") %>'
                                        Visible='<%# Convert.ToString(Eval("TrangThai")) == "ChoCheBien" %>' CausesValidation="false"
                                        OnClientClick='<%# BunDauQR.KH.NgonNguKH.T("return confirm(\"Bạn muốn hủy món này? (Bếp chưa chế biến)\");", "return confirm(\"Cancel this dish? (Kitchen has not started cooking)\");") %>'
                                        CssClass="js-dish-cancel-btn shrink-0 px-3 py-1.5 rounded-lg bg-rose-50 hover:bg-rose-600 text-rose-700 hover:text-white border border-rose-200 text-xs font-bold transition-colors">
                                        <%= BunDauQR.KH.NgonNguKH.T("Hủy món", "Cancel") %>
                                    </asp:LinkButton>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>
                <% if (!DonDaHuy) { %>
                    <a class="inline-flex min-h-11 items-center font-semibold text-primary underline" href='<%: ResolveUrl(UrlLuotGoi(LuotHienTai)) %>'><%= BunDauQR.KH.NgonNguKH.T("Cập nhật trạng thái món &amp; hóa đơn", "Refresh dish &amp; bill status") %></a>
                <% } %>
            <% } %>
            <% if (LuotTrenThietBi.Length > 1) { %>
                <details class="w-full text-left border-t border-outline-variant/30 py-2">
                    <summary class="cursor-pointer font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Các lượt đã gửi trên thiết bị này", "Orders sent from this device") %> (<%: LuotTrenThietBi.Length %>)</summary>
                    <ol>
                        <% foreach (var luot in LuotTrenThietBi) { %>
                            <li><a class="inline-flex min-h-11 items-center text-primary underline" href='<%: ResolveUrl(UrlLuotGoi(luot)) %>'><%: string.Join(", ", luot.CacMon) %> · <%: BunDauQR.XuLy.Vnd(luot.TongLuot) %> · <%= BunDauQR.KH.NgonNguKH.T("đơn", "order") %> #<%: luot.MaDon %></a></li>
                        <% } %>
                    </ol>
                </details>
            <% } %>
            <a href='<%= ResolveUrl("~/KH/Menu.aspx?muc=tatca") %>' class="mt-space-sm w-full py-3 rounded-xl bg-primary-container text-on-primary hover:bg-primary font-label-lg text-label-lg font-semibold shadow-md transition-all flex items-center justify-center gap-2">
                <span class="material-symbols-outlined text-[18px]">restaurant_menu</span>
                <span><%= BunDauQR.KH.NgonNguKH.T("Gọi thêm món", "Order more dishes") %></span>
            </a>
            <a href='<%= ResolveUrl("~/KH/Menu.aspx?muc=topping") %>' class="w-full py-3 rounded-xl bg-surface-container text-primary hover:bg-surface-container-high font-label-lg text-label-lg font-semibold transition-colors">
                <%= BunDauQR.KH.NgonNguKH.T("Gọi thêm topping", "Order extra toppings") %>
            </a>
            <% if (HoaDonDaGui != null) { %>
            <a id="doneReviewLink" href='<%: ResolveUrl("~/KH/DanhGia.aspx?don=" + HoaDonDaGui.MaDonHang) %>' class='<%= DaThanhToan ? "w-full py-3 rounded-xl bg-surface-container text-primary hover:bg-surface-container-high font-label-lg text-label-lg font-semibold transition-colors" : "hidden w-full py-3 rounded-xl bg-surface-container text-primary hover:bg-surface-container-high font-label-lg text-label-lg font-semibold transition-colors" %>'>
                <%= BunDauQR.KH.NgonNguKH.T("Đánh giá trải nghiệm", "Rate your experience") %>
            </a>
            <% } %>
        </div>
    </asp:Panel>

    <!-- ===== THANH TOÁN ===== -->
    <asp:Panel ID="pnlPay" runat="server" CssClass="grid grid-cols-1 lg:grid-cols-12 gap-space-lg mb-space-xl">

        <section class="lg:col-span-7 flex flex-col gap-space-lg">
            <!-- Tóm tắt đơn -->
            <div class="bg-surface-container-lowest rounded-xl p-space-lg shadow-sm flex flex-col gap-space-md">
                <div class="flex items-center justify-between">
                    <div class="flex items-center gap-space-xs">
                        <span class="material-symbols-outlined text-primary text-[22px]">receipt_long</span>
                        <h2 class="font-title-lg text-title-lg text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Tóm Tắt Đơn", "Order Summary") %> <asp:Literal ID="litTenBan" runat="server" /></h2>
                    </div>
                    <span class="px-space-sm py-1 bg-surface-container rounded-lg font-label-md text-label-md text-secondary">
                        <asp:Literal ID="litSoMon" runat="server" />
                    </span>
                </div>

                <div class="flex flex-col gap-space-sm">
                    <asp:Repeater ID="rptItems" runat="server">
                        <ItemTemplate>
                            <div class="flex items-center justify-between py-2 px-space-sm rounded-lg bg-surface-container-low hover:bg-surface-container transition-colors gap-3">
                                <div class="flex items-center gap-space-sm min-w-0">
                                    <span class="w-6 h-6 rounded-full bg-primary-fixed text-on-primary-fixed flex items-center justify-center font-label-sm text-label-sm shrink-0"><%# Eval("SoLuong") %></span>
                                    <div class="min-w-0">
                                        <p class="font-title-md text-title-md text-on-surface truncate"><%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %></p>
                                        <p class="font-body-sm text-body-sm text-on-surface-variant truncate"><%#: BunDauQR.KH.NgonNguKH.DichToppingText((string)Eval("ToppingText")) %><%# string.IsNullOrEmpty((string)Eval("ToppingText")) || string.IsNullOrEmpty((string)Eval("GhiChu")) ? "" : " • " %><%#: Eval("GhiChu") %></p>
                                    </div>
                                </div>
                                <span class="font-title-md text-title-md text-primary font-semibold whitespace-nowrap"><%# BunDauQR.XuLy.Vnd(Eval("LineTotal")) %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <asp:Panel ID="pnlLoiNhan" runat="server" Visible="false" CssClass="px-space-sm py-2 rounded-lg bg-surface-container-low flex items-start gap-2 text-on-surface-variant font-body-sm text-body-sm">
                    <span class="material-symbols-outlined text-secondary text-[18px]">room_service</span>
                    <span><%= BunDauQR.KH.NgonNguKH.T("Lời nhắn cho bếp:", "Note for kitchen:") %> <em class="text-on-surface"><asp:Literal ID="litLoiNhan" runat="server" /></em></span>
                </asp:Panel>

                <div class="p-space-md rounded-xl bg-surface-container-high flex flex-col gap-2">
                    <div class="flex justify-between font-body-sm text-body-sm text-on-surface-variant">
                        <span><%= BunDauQR.KH.NgonNguKH.T("Tạm tính", "Subtotal") %></span><span><asp:Literal ID="litSubtotal" runat="server" /></span>
                    </div>
                    <div class="flex justify-between font-body-sm text-body-sm text-on-surface-variant">
                        <span><%= BunDauQR.KH.NgonNguKH.T("Thuế GTGT (VAT ", "VAT (") %><asp:Literal ID="litVatPct" runat="server" />%)</span><span><asp:Literal ID="litVat" runat="server" /></span>
                    </div>
                    <div class="pt-2 flex justify-between items-baseline text-on-surface">
                        <span class="font-title-lg text-title-lg"><%= BunDauQR.KH.NgonNguKH.T("Tổng tiền cần thanh toán", "Total amount due") %></span>
                        <span class="font-headline-md text-headline-md text-primary font-bold"><asp:Literal ID="litTotal" runat="server" /></span>
                    </div>
                </div>
            </div>

            <!-- Chọn phương thức -->
            <div class="bg-surface-container-lowest rounded-xl p-space-lg shadow-sm flex flex-col gap-space-md">
                <div class="flex items-center justify-between">
                    <div class="flex items-center gap-space-xs">
                        <span class="material-symbols-outlined text-primary text-[22px]">account_balance_wallet</span>
                        <h2 class="font-title-lg text-title-lg text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Chọn Phương Thức Thanh Toán", "Choose Payment Method") %></h2>
                    </div>
                    <span class="font-label-sm text-label-sm text-on-surface-variant uppercase"><%= BunDauQR.KH.NgonNguKH.T("Chạm để chọn", "Tap to select") %></span>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-2 gap-space-md">
                    <button type="button" id="btn-select-qr" onclick="setPaymentMethod('qr')" aria-controls="payment-panel-qr" aria-pressed="true" class="group relative text-left p-space-md rounded-xl bg-surface-container transition-all shadow-sm hover:shadow-md cursor-pointer">
                        <div class="flex items-start justify-between">
                            <div class="w-10 h-10 rounded-lg bg-primary-container text-on-primary flex items-center justify-center shadow-sm"><span class="material-symbols-outlined text-[24px]">qr_code_scanner</span></div>
                            <span id="qr-radio-dot" class="w-5 h-5 rounded-full bg-primary flex items-center justify-center text-on-primary shadow-sm"><span class="material-symbols-outlined text-[14px]">check</span></span>
                        </div>
                        <div class="mt-space-md">
                            <div class="flex items-center gap-2">
                                <span class="font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Thanh toán online (VietQR)", "Online Payment (VietQR)") %></span>
                            </div>
                            <p class="font-body-sm text-body-sm text-on-surface-variant mt-1"><%= BunDauQR.KH.NgonNguKH.T("Quét mã VietQR chuyển khoản nhanh, tự động điền số tiền và nội dung.", "Scan VietQR for fast transfer with auto-filled amount and note.") %></p>
                        </div>
                    </button>
                    <button type="button" id="btn-select-cash" onclick="setPaymentMethod('cash')" aria-controls="payment-panel-cash" aria-pressed="false" class="group relative text-left p-space-md rounded-xl bg-surface-container-low transition-all shadow-sm hover:shadow-md cursor-pointer">
                        <div class="flex items-start justify-between">
                            <div class="w-10 h-10 rounded-lg bg-surface-container-highest text-on-surface flex items-center justify-center"><span class="material-symbols-outlined text-[24px]">payments</span></div>
                            <span id="cash-radio-dot" class="w-5 h-5 rounded-full bg-surface-container-highest flex items-center justify-center text-transparent"><span class="material-symbols-outlined text-[14px]">check</span></span>
                        </div>
                        <div class="mt-space-md">
                            <span class="font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Tiền Mặt Tại Bàn", "Cash at Table") %></span>
                            <p class="font-body-sm text-body-sm text-on-surface-variant mt-1"><%= BunDauQR.KH.NgonNguKH.T("Nhân viên giao hóa đơn và thu tiền mặt tại bàn khi mang món ra.", "Staff will bring the bill and collect cash at your table.") %></p>
                        </div>
                    </button>
                </div>
            </div>
        </section>

        <aside class="lg:col-span-5 flex flex-col gap-space-lg">

            <!-- Thanh toán online (VietQR) -->
            <div id="payment-panel-qr" class="hidden bg-surface-container-lowest rounded-xl p-space-lg shadow-md flex-col gap-space-md">
                <div class="flex items-center justify-between gap-2">
                    <h3 class="font-title-lg text-title-lg text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Mã QR chuyển khoản VietQR", "VietQR Bank Transfer") %></h3>
                    <span class="px-2.5 py-1 rounded-full bg-primary-fixed text-on-primary-fixed font-label-md text-label-md font-bold"><%: AmountText %></span>
                </div>

                <!-- Khung mã VietQR + nút tải -->
                <div class="rounded-2xl bg-surface-container-low border border-outline-variant/60 p-4 flex flex-col items-center gap-3">
                    <div class="bg-white rounded-xl p-2.5 shadow-sm border border-outline-variant/40">
                        <img id="vietqr-img" src='<%: VietQrUrl %>'
                             alt='<%= BunDauQR.KH.NgonNguKH.T("Mã QR chuyển khoản VietQR Techcombank", "Techcombank VietQR code") %>'
                             class="w-56 sm:w-64 h-auto rounded-lg block mx-auto" loading="eager" />
                    </div>
                    <button type="button" id="btn-download-qr"
                            onclick="downloadVietQr('<%: VietQrUrl %>', 'VietQR-<%: NoiDungChuyenKhoan.Replace(" ", "-") %>.png')"
                            class="inline-flex items-center justify-center gap-1.5 px-4 py-2 rounded-lg bg-surface-container hover:bg-surface-container-high text-primary font-label-md text-label-md font-semibold transition-colors cursor-pointer">
                        <span class="material-symbols-outlined text-[18px]">download</span>
                        <span><%= BunDauQR.KH.NgonNguKH.T("Tải mã QR", "Download QR") %></span>
                    </button>
                </div>

                <!-- Thông tin ngân hàng -->
                <div class="rounded-xl bg-surface-container-low border border-outline-variant/50 p-space-md flex flex-col gap-2.5 font-body-sm text-body-sm">
                    <div class="flex items-center justify-between gap-2">
                        <span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Ngân hàng", "Bank") %></span>
                        <span class="font-semibold text-on-surface"><%: BankName %></span>
                    </div>
                    <div class="flex items-center justify-between gap-2 pt-2 border-t border-outline-variant/40">
                        <span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Số tài khoản", "Account number") %></span>
                        <div class="flex items-center gap-2">
                            <span class="font-mono font-bold text-on-surface text-[15px] tracking-wide"><%: BankAccountNo %></span>
                            <button type="button" onclick="copyText('<%: BankAccountNo %>', this)"
                                    class="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-surface-container hover:bg-primary-container hover:text-on-primary text-primary font-label-sm text-label-sm font-semibold transition-colors cursor-pointer">
                                <span class="material-symbols-outlined text-[14px]">content_copy</span>
                                <span class="copy-label"><%= BunDauQR.KH.NgonNguKH.T("Sao chép", "Copy") %></span>
                            </button>
                        </div>
                    </div>
                    <div class="flex items-center justify-between gap-2 pt-2 border-t border-outline-variant/40">
                        <span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Chủ tài khoản", "Account holder") %></span>
                        <span class="font-semibold text-on-surface uppercase"><%: BankAccountName %></span>
                    </div>
                    <div class="flex items-center justify-between gap-2 pt-2 border-t border-outline-variant/40">
                        <span class="text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Nội dung CK", "Transfer note") %></span>
                        <div class="flex items-center gap-2">
                            <span class="font-mono font-bold text-primary"><%: NoiDungChuyenKhoan %></span>
                            <button type="button" onclick="copyText('<%: NoiDungChuyenKhoan %>', this)"
                                    class="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-surface-container hover:bg-primary-container hover:text-on-primary text-primary font-label-sm text-label-sm font-semibold transition-colors cursor-pointer">
                                <span class="material-symbols-outlined text-[14px]">content_copy</span>
                                <span class="copy-label"><%= BunDauQR.KH.NgonNguKH.T("Sao chép", "Copy") %></span>
                            </button>
                        </div>
                    </div>
                </div>

                <p class="text-xs text-on-surface-variant text-center">
                    <%= BunDauQR.KH.NgonNguKH.T("Sau khi chuyển khoản thành công, vui lòng nhấn nút bên dưới để xác nhận đơn và gửi bếp.", "After completing the transfer, tap below to confirm payment and send your order to the kitchen.") %>
                </p>

                <asp:LinkButton ID="btnChuyenKhoan" runat="server" OnClick="btnChuyenKhoan_Click"
                    CssClass="w-full py-space-md px-space-lg rounded-xl bg-primary text-on-primary hover:bg-primary-container transition-all flex items-center justify-center gap-2 shadow-md">
                    <span class="material-symbols-outlined text-[20px]">check_circle</span>
                    <span class="font-title-md text-title-md font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Xác nhận đã thanh toán", "Confirm Payment Completed") %></span>
                </asp:LinkButton>
            </div>

            <!-- Panel tiền mặt -->
            <div id="payment-panel-cash" class="hidden bg-surface-container-lowest rounded-xl p-space-lg shadow-md flex-col gap-space-md">
                <div class="flex items-center gap-space-sm text-secondary">
                    <div class="w-10 h-10 rounded-full bg-secondary-fixed flex items-center justify-center"><span class="material-symbols-outlined text-[24px]">payments</span></div>
                    <div>
                        <h3 class="font-title-lg text-title-lg text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Thanh Toán Tiền Mặt Tại Bàn", "Pay Cash at Table") %></h3>
                        <p class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Phục vụ trực tiếp tại", "Served directly at") %> <asp:Literal ID="litBanCash" runat="server" /></p>
                    </div>
                </div>
                <div class="p-space-lg rounded-xl bg-surface-container-low flex flex-col items-center text-center gap-space-sm">
                    <div class="w-16 h-16 rounded-full bg-tertiary-fixed flex items-center justify-center text-tertiary-container shadow-sm"><span class="material-symbols-outlined text-[32px]">soup_kitchen</span></div>
                    <p class="font-body-md text-body-md text-on-surface-variant max-w-sm"><%= BunDauQR.KH.NgonNguKH.T("Xác nhận để gửi món tới bếp. Nhân viên sẽ giao hóa đơn và thu tiền mặt tại bàn khi mang món ra.", "Confirm to send your order to the kitchen. Staff will deliver the bill and collect cash at your table.") %></p>
                    <div class="px-space-md py-1.5 rounded-full bg-surface-container font-label-md text-label-md text-primary font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Số tiền lượt này:", "Amount for this round:") %> <%= AmountText %></div>
                </div>
                <asp:LinkButton ID="btnTienMat" runat="server" OnClick="btnTienMat_Click"
                    CssClass="w-full py-space-md px-space-lg rounded-xl bg-primary text-on-primary hover:bg-primary-container transition-all flex items-center justify-center gap-2 shadow-md">
                    <span class="font-title-md text-title-md font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Gửi món · Trả tại bàn", "Send order · Pay at table") %></span>
                    <span class="material-symbols-outlined text-[18px]">arrow_forward</span>
                </asp:LinkButton>
            </div>
        </aside>
    </asp:Panel>

</div>

<script>
    function setPaymentMethod(method) {
        var qr = document.getElementById('payment-panel-qr'), cash = document.getElementById('payment-panel-cash');
        var bq = document.getElementById('btn-select-qr'), bc = document.getElementById('btn-select-cash');
        var dq = document.getElementById('qr-radio-dot'), dc = document.getElementById('cash-radio-dot');
        if (!qr || !cash) return;
        var isQr = method === 'qr';
        bq.setAttribute('aria-pressed', isQr);
        bc.setAttribute('aria-pressed', !isQr);
        qr.classList.toggle('hidden', !isQr); qr.classList.toggle('flex', isQr);
        cash.classList.toggle('hidden', isQr); cash.classList.toggle('flex', !isQr);
        bq.classList.toggle('bg-surface-container', isQr); bq.classList.toggle('bg-surface-container-low', !isQr);
        bc.classList.toggle('bg-surface-container', !isQr); bc.classList.toggle('bg-surface-container-low', isQr);
        dq.classList.toggle('bg-primary', isQr); dq.classList.toggle('text-on-primary', isQr);
        dq.classList.toggle('bg-surface-container-highest', !isQr); dq.classList.toggle('text-transparent', !isQr);
        dc.classList.toggle('bg-primary', !isQr); dc.classList.toggle('text-on-primary', !isQr);
        dc.classList.toggle('bg-surface-container-highest', isQr); dc.classList.toggle('text-transparent', isQr);
    }

    function copyText(text, btn) {
        var copiedLabel = '<%= BunDauQR.KH.NgonNguKH.T("Đã chép", "Copied") %>';
        var defaultLabel = '<%= BunDauQR.KH.NgonNguKH.T("Sao chép", "Copy") %>';
        var labelEl = btn && btn.querySelector('.copy-label');
        function done() {
            if (!labelEl) return;
            labelEl.textContent = copiedLabel;
            clearTimeout(btn._copyTimer);
            btn._copyTimer = setTimeout(function () { labelEl.textContent = defaultLabel; }, 2000);
        }
        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(text).then(done).catch(function () { fallbackCopy(text, done); });
        } else {
            fallbackCopy(text, done);
        }
    }

    function fallbackCopy(text, onDone) {
        var ta = document.createElement('textarea');
        ta.value = text;
        ta.style.position = 'fixed';
        ta.style.opacity = '0';
        document.body.appendChild(ta);
        ta.select();
        try { document.execCommand('copy'); onDone(); } catch (e) { }
        document.body.removeChild(ta);
    }

    function downloadVietQr(url, filename) {
        if (!url) return;
        fetch(url)
            .then(function (r) { if (!r.ok) throw new Error('QR fetch failed'); return r.blob(); })
            .then(function (blob) {
                var a = document.createElement('a');
                var objUrl = URL.createObjectURL(blob);
                a.href = objUrl;
                a.download = filename || 'VietQR.png';
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
                setTimeout(function () { URL.revokeObjectURL(objUrl); }, 2000);
            })
            .catch(function () {
                window.open(url, '_blank', 'noopener');
            });
    }

    setPaymentMethod('<%= DangChonTienMat ? "cash" : "qr" %>');

    <% if (HoaDonDaGui != null) { %>
    (function () {
        var pollUrl = '<%= ResolveUrl("~/KH/ThanhToan.aspx/LayTrangThaiDon") %>';
        var maDon = <%= HoaDonDaGui.MaDonHang %>;
        var cancelHeading = '<%= BunDauQR.KH.NgonNguKH.T("Đơn đã hủy", "Order cancelled") %>';
        var sentHeading = '<%= BunDauQR.KH.NgonNguKH.T("Đã gửi món tới bếp", "Order sent to kitchen") %>';

        function statusClass(tt) {
            if (tt === 'DaHuy') return 'js-dish-status px-2 py-0.5 rounded-full font-semibold bg-rose-100 text-rose-700';
            if (tt === 'DangCheBien') return 'js-dish-status px-2 py-0.5 rounded-full font-semibold bg-amber-100 text-amber-800';
            if (tt === 'SanSangPhucVu') return 'js-dish-status px-2 py-0.5 rounded-full font-semibold bg-sky-100 text-sky-800';
            if (tt === 'DaPhucVu') return 'js-dish-status px-2 py-0.5 rounded-full font-semibold bg-emerald-100 text-emerald-800';
            return 'js-dish-status px-2 py-0.5 rounded-full font-semibold bg-surface-container text-on-surface-variant';
        }

        function applyStatus(d) {
            if (!d || !d.ok) return;
            var h = document.getElementById('doneHeading');
            if (h) h.textContent = d.donDaHuy ? cancelHeading : sentHeading;
            var badge = document.getElementById('doneStatusBadge');
            if (badge) badge.textContent = d.trangThaiLabel;
            var tbl = document.getElementById('doneTableText');
            if (tbl && d.tenBan) tbl.textContent = d.tenBan;
            var tot = document.getElementById('doneTotalBill');
            if (tot) tot.textContent = d.tongTien;
            var bal = document.getElementById('doneBalanceDue');
            if (bal) bal.textContent = d.conPhaiThu;

            var refBox = document.getElementById('doneRefundBox');
            var refAmt = document.getElementById('doneRefundAmount');
            if (refBox && refAmt) {
                refAmt.textContent = d.hoanLaiText;
                refBox.classList.toggle('hidden', !(d.hoanLai > 0));
            }

            var rev = document.getElementById('doneReviewLink');
            if (rev) rev.classList.toggle('hidden', !d.daThanhToan);

            (d.items || []).forEach(function (it) {
                var row = document.querySelector('.js-done-item[data-ct="' + it.maChiTiet + '"]');
                if (!row) return;
                var title = row.querySelector('.js-dish-title');
                if (title) {
                    title.classList.toggle('line-through', it.trangThai === 'DaHuy');
                    title.classList.toggle('opacity-60', it.trangThai === 'DaHuy');
                }
                var st = row.querySelector('.js-dish-status');
                if (st) {
                    st.textContent = it.trangThaiLabel;
                    st.className = statusClass(it.trangThai);
                }
                var hint = row.querySelector('.js-dish-cooking-hint');
                if (hint) hint.classList.toggle('hidden', it.trangThai !== 'DangCheBien');
                var btn = row.querySelector('.js-dish-cancel-btn');
                if (btn && it.trangThai !== 'ChoCheBien') btn.style.display = 'none';
            });

            if (d.daXongHet && timer) {
                clearInterval(timer);
                timer = null;
            }
        }

        function poll() {
            if (document.hidden) return;
            fetch(pollUrl, {
                method: 'POST',
                credentials: 'same-origin',
                headers: { 'Content-Type': 'application/json; charset=utf-8' },
                body: JSON.stringify({ maDon: maDon })
            })
            .then(function (r) { return r.json(); })
            .then(function (res) { if (res && res.d) applyStatus(res.d); })
            .catch(function () { });
        }

        var timer = setInterval(poll, 5000);
        document.addEventListener('visibilitychange', function () {
            if (!document.hidden && timer) poll();
        });
    })();
    <% } %>
</script>
</asp:Content>

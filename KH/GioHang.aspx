<%@ Page Title="Giỏ Hàng" Language="C#" MasterPageFile="~/KH/GDC.Master" AutoEventWireup="true" CodeBehind="GioHang.aspx.cs" Inherits="BunDauQR.KH.GioHang" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<div class="flex flex-col w-full py-space-md">

    <!-- Các bước -->
    <div class="flex items-center justify-between py-space-sm mb-space-md">
        <div class="flex items-center gap-space-sm flex-wrap">
            <span class="inline-flex items-center justify-center w-7 h-7 rounded-full bg-primary-container text-on-primary font-label-md text-label-md">1</span>
            <span class="font-title-md text-title-md text-primary font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Giỏ Hàng &amp; Xác Nhận Món", "Cart &amp; Order Review") %></span>
            <span class="material-symbols-outlined text-[18px] text-outline">chevron_right</span>
            <span class="inline-flex items-center justify-center w-7 h-7 rounded-full bg-surface-container text-on-surface-variant font-label-md text-label-md">2</span>
            <span class="font-title-md text-title-md text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Phương Thức Thanh Toán", "Payment Method") %></span>
            <span class="material-symbols-outlined text-[18px] text-outline">chevron_right</span>
            <span class="inline-flex items-center justify-center w-7 h-7 rounded-full bg-surface-container text-on-surface-variant font-label-md text-label-md">3</span>
            <span class="font-title-md text-title-md text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Bếp Lên Món", "Kitchen Prep") %></span>
        </div>
        <div class="hidden md:flex items-center gap-2 px-space-md py-1.5 rounded-full bg-surface-container text-secondary">
            <span class="material-symbols-outlined text-[18px]" style="font-variation-settings: 'FILL' 1;">timer</span>
            <span class="font-label-md text-label-md"><%= BunDauQR.KH.NgonNguKH.T("Thời gian ước tính:", "Est. prep time:") %> <strong><%= BunDauQR.KH.NgonNguKH.T("12 - 15 phút", "12 - 15 mins") %></strong></span>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-gutter items-start">

        <!-- ===== CỘT TRÁI: DANH SÁCH MÓN ===== -->
        <section class="lg:col-span-8 flex flex-col gap-space-lg">
            <div class="flex items-center justify-between pb-space-xs">
                <div>
                    <h1 class="font-headline-md text-headline-md text-primary tracking-tight"><%= BunDauQR.KH.NgonNguKH.T("Chi Tiết Đơn Gọi Món", "Order Details") %></h1>
                    <p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5"><%= BunDauQR.KH.NgonNguKH.T("Kiểm tra số lượng, ghi chú và yêu cầu chế biến trước khi gửi bếp", "Review quantities, notes, and special requests before sending to the kitchen") %></p>
                </div>
                <span class="px-space-md py-1 bg-surface-container-high text-on-surface font-label-md text-label-md rounded-full whitespace-nowrap">
                    <asp:Literal ID="litSoMon" runat="server" />
                </span>
            </div>

            <asp:Panel ID="pnlMsg" runat="server" Visible="false"><asp:Literal ID="litMsg" runat="server" /></asp:Panel>

            <!-- Giỏ trống -->
            <asp:Panel ID="pnlEmpty" runat="server" CssClass="flex flex-col items-center justify-center py-16 text-center bg-surface-container-lowest rounded-2xl p-space-lg shadow-sm">
                <span class="material-symbols-outlined text-[48px] text-on-surface-variant/40 mb-2">shopping_cart</span>
                <h3 class="font-headline-sm text-headline-sm text-on-surface font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Giỏ hàng đang trống", "Your cart is empty") %></h3>
                <p class="font-body-md text-body-md text-on-surface-variant max-w-sm mt-1"><%= BunDauQR.KH.NgonNguKH.T("Hãy quay lại thực đơn để chọn những món bún đậu thật ngon nhé!", "Head back to the menu to pick your favorite Bun Dau dishes!") %></p>
                <a href='<%= ResolveUrl("~/KH/Menu.aspx") %>' class="mt-4 px-space-md py-2.5 rounded-xl bg-primary-container text-on-primary hover:bg-primary font-label-lg text-label-lg font-semibold transition-colors"><%= BunDauQR.KH.NgonNguKH.T("Xem thực đơn", "Browse menu") %></a>
            </asp:Panel>

            <asp:Panel ID="pnlCart" runat="server" CssClass="flex flex-col gap-space-lg">
                <div class="flex flex-col gap-space-md">
                    <asp:Repeater ID="rptItems" runat="server" OnItemCommand="rptItems_ItemCommand">
                        <ItemTemplate>
                            <article class="bg-surface-container-lowest rounded-xl p-space-md shadow-sm hover:shadow-md transition-all flex flex-col sm:flex-row gap-space-md items-start sm:items-center justify-between">
                                <div class="flex items-start gap-space-md flex-1 min-w-0">
                                    <asp:PlaceHolder runat="server" Visible='<%# !(bool)Eval("LaTopping") %>'>
                                    <div class="relative w-24 h-24 rounded-lg overflow-hidden shrink-0 bg-surface-container">
                                        <img src='<%# BunDauQR.XuLy.UrlAnh(Eval("HinhAnh"), Eval("TenMon")) %>' alt='<%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %>' class="w-full h-full object-cover" />
                                        <span class="absolute top-1 left-1 max-w-[90%] truncate px-1.5 py-0.5 bg-primary-container text-on-primary text-[10px] font-semibold rounded uppercase tracking-wider"><%#: BunDauQR.KH.NgonNguKH.DichDanhMuc(Eval("TenDanhMuc")) %></span>
                                    </div>
                                    </asp:PlaceHolder>

                                    <div class="flex flex-col gap-1 min-w-0 flex-1">
                                        <h2 class="font-title-lg text-title-lg text-primary tracking-tight font-semibold"><%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %></h2>
                                        <div class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Đơn giá:", "Unit price:") %> <strong class="text-on-surface font-semibold"><%# BunDauQR.XuLy.Vnd(Eval("DonGiaFull")) %></strong></div>

                                        <asp:PlaceHolder runat="server" Visible='<%# !string.IsNullOrEmpty((string)Eval("ToppingText")) %>'>
                                            <div class="font-body-sm text-body-sm text-secondary"><%#: BunDauQR.KH.NgonNguKH.DichToppingText((string)Eval("ToppingText")) %></div>
                                        </asp:PlaceHolder>

                                        <!-- Ghi chú -->
                                        <div class="flex items-center gap-space-xs mt-1 bg-surface-container-low px-space-sm py-1 rounded-md text-on-surface-variant text-[13px] w-fit max-w-full">
                                            <span class="material-symbols-outlined text-[16px] text-secondary">tune</span>
                                            <span class="italic text-on-surface truncate"><%#: string.IsNullOrEmpty((string)Eval("GhiChu")) ? BunDauQR.KH.NgonNguKH.T("Chưa có ghi chú", "No note") : (string)Eval("GhiChu") %></span>
                                        </div>
                                        <details class="mt-1">
                                            <summary class="cursor-pointer text-primary hover:underline font-label-sm text-label-sm font-semibold select-none"><%= BunDauQR.KH.NgonNguKH.T("Sửa ghi chú", "Edit note") %></summary>
                                            <div class="flex items-center gap-2 mt-1.5">
                                                <asp:TextBox ID="txtNote" runat="server" MaxLength="150" Text='<%# Eval("GhiChu") %>' placeholder='<%# BunDauQR.KH.NgonNguKH.T("vd: ít cay, nhiều mắm tôm, đá riêng...", "e.g., less spicy, extra shrimp paste, ice on side...") %>'
                                                    CssClass="flex-1 min-w-0 px-3 py-1.5 rounded-lg bg-surface-container text-on-surface font-body-sm text-body-sm focus:outline-none focus:ring-1 focus:ring-primary"></asp:TextBox>
                                                <asp:LinkButton ID="btnSaveNote" runat="server" CommandName="savenote"
                                                    CssClass="px-3 py-1.5 rounded-lg bg-primary-container text-on-primary hover:bg-primary font-label-md text-label-md font-semibold transition-all"><%= BunDauQR.KH.NgonNguKH.T("Lưu", "Save") %></asp:LinkButton>
                                            </div>
                                        </details>
                                    </div>
                                </div>

                                <!-- Số lượng + thành tiền + xóa -->
                                <div class="flex items-center justify-between sm:justify-end gap-space-lg w-full sm:w-auto pt-2 sm:pt-0">
                                    <div class="flex items-center bg-surface-container rounded-lg p-0.5 shadow-inner">
                                        <asp:LinkButton ID="btnMinus" runat="server" CommandName="dec" ToolTip='<%# BunDauQR.KH.NgonNguKH.T("Giảm số lượng", "Decrease quantity") %>'
                                            CssClass="w-8 h-8 rounded flex items-center justify-center text-on-surface-variant hover:bg-surface-container-lowest hover:text-primary transition-all active:scale-95">
                                            <span class="material-symbols-outlined text-[16px]">remove</span>
                                        </asp:LinkButton>
                                        <span class="w-8 text-center font-title-md text-title-md font-semibold text-on-surface"><%# Eval("SoLuong") %></span>
                                        <asp:LinkButton ID="btnPlus" runat="server" CommandName="inc" ToolTip='<%# BunDauQR.KH.NgonNguKH.T("Tăng số lượng", "Increase quantity") %>'
                                            CssClass="w-8 h-8 rounded flex items-center justify-center text-on-surface-variant hover:bg-surface-container-lowest hover:text-primary transition-all active:scale-95">
                                            <span class="material-symbols-outlined text-[16px]">add</span>
                                        </asp:LinkButton>
                                    </div>
                                    <div class="flex items-center gap-space-md">
                                        <div class="text-right min-w-[90px]">
                                            <div class="font-title-lg text-title-lg font-bold text-primary"><%# BunDauQR.XuLy.Vnd(Eval("LineTotal")) %></div>
                                            <div class="font-label-sm text-label-sm text-on-surface-variant"><%# BunDauQR.KH.NgonNguKH.SoPhan(Convert.ToInt32(Eval("SoLuong"))) %></div>
                                        </div>
                                        <asp:LinkButton ID="btnDelete" runat="server" CommandName="del" ToolTip='<%# BunDauQR.KH.NgonNguKH.T("Xóa món", "Remove item") %>'
                                            CssClass="w-8 h-8 rounded-lg flex items-center justify-center text-on-surface-variant hover:bg-error-container hover:text-error transition-all">
                                            <span class="material-symbols-outlined text-[18px]">delete</span>
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </article>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <!-- Lời nhắn cho bếp -->
                <div class="bg-surface-container-lowest rounded-xl p-space-lg shadow-sm">
                    <div class="flex items-center gap-space-xs text-primary mb-2">
                        <span class="material-symbols-outlined text-[20px]">room_service</span>
                        <label class="font-title-md text-title-md font-semibold" for="<%= txtLoiNhan.ClientID %>"><%= BunDauQR.KH.NgonNguKH.T("Lời Nhắn Cho Bếp", "Note for Kitchen") %></label>
                    </div>
                    <p class="font-body-sm text-body-sm text-on-surface-variant mb-space-sm"><%= BunDauQR.KH.NgonNguKH.T("Vui lòng báo trước nếu quý khách dị ứng thực phẩm hoặc muốn lên món theo thứ tự riêng.", "Let us know if you have any food allergies or preferred serving order.") %></p>
                    <div class="relative">
                        <asp:TextBox ID="txtLoiNhan" runat="server" TextMode="MultiLine" Rows="3" placeholder="Ghi chú gửi bếp..."
                            CssClass="w-full bg-surface-container-low rounded-lg p-space-md text-on-surface placeholder:text-on-surface-variant/60 font-body-md text-body-md focus:outline-none focus:ring-1 focus:ring-primary shadow-inner resize-none"></asp:TextBox>
                        <div class="absolute bottom-2.5 right-3 text-[11px] text-on-surface-variant font-mono"><%= BunDauQR.KH.NgonNguKH.T("Tối đa 200 ký tự", "Max 200 chars") %></div>
                    </div>
                    <div class="flex items-center gap-2 mt-3 flex-wrap">
                        <span class="font-label-sm text-label-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Gợi ý nhanh:", "Quick notes:") %></span>
                        <button type="button" class="chip-note px-2.5 py-1 rounded-full bg-surface-container text-on-surface font-label-md text-label-md hover:bg-primary-container hover:text-on-primary transition-all"><%= BunDauQR.KH.NgonNguKH.T("Lên món cùng lúc", "Serve all together") %></button>
                        <button type="button" class="chip-note px-2.5 py-1 rounded-full bg-surface-container text-on-surface font-label-md text-label-md hover:bg-primary-container hover:text-on-primary transition-all"><%= BunDauQR.KH.NgonNguKH.T("Mắm tôm ít", "Less shrimp paste") %></button>
                        <button type="button" class="chip-note px-2.5 py-1 rounded-full bg-surface-container text-on-surface font-label-md text-label-md hover:bg-primary-container hover:text-on-primary transition-all"><%= BunDauQR.KH.NgonNguKH.T("Rau sống nhiều", "Extra fresh herbs") %></button>
                        <button type="button" class="chip-note px-2.5 py-1 rounded-full bg-surface-container text-on-surface font-label-md text-label-md hover:bg-primary-container hover:text-on-primary transition-all"><%= BunDauQR.KH.NgonNguKH.T("Ớt &amp; chanh để riêng", "Chili &amp; lime on side") %></button>
                    </div>
                </div>

                <div class="flex items-center justify-between pt-space-xs">
                    <a href='<%= ResolveUrl("~/KH/Menu.aspx") %>' class="inline-flex items-center gap-space-xs px-space-md py-2.5 rounded-lg bg-surface-container-low hover:bg-surface-container text-primary font-label-lg text-label-lg transition-all group">
                        <span class="material-symbols-outlined text-[18px] transition-transform group-hover:-translate-x-1">arrow_back</span>
                        <span><%= BunDauQR.KH.NgonNguKH.T("Tiếp tục chọn thêm món", "Continue ordering") %></span>
                    </a>
                    <asp:LinkButton ID="btnXoaTatCa" runat="server" OnClick="btnXoaTatCa_Click"
                        CssClass="inline-flex items-center gap-1.5 text-on-surface-variant hover:text-error font-label-md text-label-md py-2 px-space-sm rounded transition-all">
                        <span class="material-symbols-outlined text-[16px]">clear_all</span>
                        <span><%= BunDauQR.KH.NgonNguKH.T("Xóa toàn bộ giỏ", "Clear cart") %></span>
                    </asp:LinkButton>
                </div>
            </asp:Panel>
        </section>

        <!-- ===== CỘT PHẢI: TỔNG QUAN ===== -->
        <aside class="lg:col-span-4 flex flex-col gap-space-md sticky top-24">
            <div class="bg-surface-container-high rounded-xl p-space-md shadow-sm flex items-center justify-between">
                <div class="flex items-center gap-space-sm">
                    <div class="w-10 h-10 rounded-full bg-primary-container text-on-primary flex items-center justify-center shrink-0">
                        <span class="material-symbols-outlined text-[20px]">table_restaurant</span>
                    </div>
                    <div>
                        <div class="font-title-md text-title-md font-semibold text-primary"><asp:Literal ID="litTenBan" runat="server" /></div>
                        <div class="font-body-sm text-body-sm text-on-surface-variant"><asp:Literal ID="litKhuVuc" runat="server" /></div>
                    </div>
                </div>
                <span class="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-surface-container-lowest text-secondary font-label-sm text-label-sm font-semibold">
                    <span class="w-1.5 h-1.5 rounded-full bg-secondary-container animate-ping"></span>
                    <%= BunDauQR.KH.NgonNguKH.T("Đang phục vụ", "Serving") %>
                </span>
            </div>

            <div class="bg-surface-container-lowest rounded-xl p-space-lg shadow-md flex flex-col gap-space-md">
                <h2 class="font-headline-sm text-headline-sm text-primary tracking-tight font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Tổng Quan Đơn Hàng", "Order Summary") %></h2>

                <div class="flex flex-col gap-2.5 font-body-md text-body-md">
                    <div class="flex items-center justify-between text-on-surface-variant">
                        <span><%= BunDauQR.KH.NgonNguKH.T("Tạm tính", "Subtotal") %></span>
                        <span class="font-title-md text-title-md text-on-surface font-semibold"><asp:Literal ID="litSubtotal" runat="server" /></span>
                    </div>
                    <div class="flex items-center justify-between text-on-surface-variant">
                        <span><%= BunDauQR.KH.NgonNguKH.T("Thuế VAT", "VAT") %> (<asp:Literal ID="litVatPct" runat="server" />%)</span>
                        <span class="text-on-surface font-medium"><asp:Literal ID="litVat" runat="server" /></span>
                    </div>
                </div>

                <div class="w-full h-px bg-surface-container"></div>

                <div class="flex items-baseline justify-between pt-1">
                    <div>
                        <div class="font-title-lg text-title-lg font-bold text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Tổng Thanh Toán", "Total") %></div>
                        <div class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Đã bao gồm thuế", "Tax included") %></div>
                    </div>
                    <div class="font-headline-md text-headline-md text-primary font-bold tracking-tight"><asp:Literal ID="litTotal" runat="server" /></div>
                </div>

                <asp:LinkButton ID="btnThanhToan" runat="server" OnClick="btnThanhToan_Click"
                    CssClass="w-full py-3.5 px-space-md rounded-lg bg-primary-container hover:bg-primary text-on-primary font-title-md text-title-md font-semibold shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2 group text-center mt-2">
                    <span><%= BunDauQR.KH.NgonNguKH.T("Chọn cách trả và gửi món", "Choose payment &amp; send order") %></span>
                    <span class="material-symbols-outlined text-[20px] transition-transform group-hover:translate-x-1.5">arrow_forward</span>
                </asp:LinkButton>
                <div class="text-center">
                    <span class="text-[11px] text-on-surface-variant flex items-center justify-center gap-1">
                        <span class="material-symbols-outlined text-[14px] text-tertiary-container">verified_user</span>
                        <%: BunDauQR.XuLy.BanHienTai?.DaQuetQR == true
                            ? BunDauQR.KH.NgonNguKH.T("Các món trong giỏ chưa được gửi tới bếp.", "Items in your cart haven't been sent to the kitchen yet.")
                            : BunDauQR.KH.NgonNguKH.T("Quét mã QR tại bàn để gửi món.", "Scan the table QR code to place an order.") %>
                    </span>
                </div>
            </div>

            <div class="bg-surface-container-low rounded-xl p-space-md shadow-sm flex flex-col gap-space-sm">
                <div class="font-label-md text-label-md text-on-surface uppercase tracking-wider font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Cam Kết Từ Quán", "Our Promise") %></div>
                <div class="grid grid-cols-1 gap-2.5">
                    <div class="flex items-center gap-3 p-2 rounded-lg bg-surface-container-lowest/60">
                        <div class="w-8 h-8 rounded-full bg-secondary-fixed flex items-center justify-center text-on-secondary-fixed shrink-0">
                            <span class="material-symbols-outlined text-[18px]">timer</span>
                        </div>
                        <div>
                            <div class="font-semibold text-on-surface text-[13px]"><%= BunDauQR.KH.NgonNguKH.T("Phục vụ nhanh chóng", "Fast service") %></div>
                            <div class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Món ăn dọn nóng trong 10 - 15 phút", "Served hot in 10 - 15 minutes") %></div>
                        </div>
                    </div>
                    <div class="flex items-center gap-3 p-2 rounded-lg bg-surface-container-lowest/60">
                        <div class="w-8 h-8 rounded-full bg-primary-fixed flex items-center justify-center text-on-primary-fixed shrink-0">
                            <span class="material-symbols-outlined text-[18px]">soup_kitchen</span>
                        </div>
                        <div>
                            <div class="font-semibold text-on-surface text-[13px]"><%= BunDauQR.KH.NgonNguKH.T("Bảo chứng chất lượng", "Quality guarantee") %></div>
                            <div class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Sẵn sàng đổi món nếu không ưng ý", "Happy to replace any dish you're not satisfied with") %></div>
                        </div>
                    </div>
                </div>
            </div>
        </aside>
    </div>
</div>

<script>
    (function () {
        var area = document.getElementById('<%= txtLoiNhan.ClientID %>');
        if (!area) return;
        document.querySelectorAll('.chip-note').forEach(function (b) {
            b.addEventListener('click', function () {
                var t = b.textContent.trim();
                if (area.value.indexOf(t) !== -1) return;
                area.value = (area.value ? area.value + ', ' : '') + t;
                if (area.value.length > 200) area.value = area.value.substring(0, 200);
                area.focus();
            });
        });
    })();
</script>
</asp:Content>

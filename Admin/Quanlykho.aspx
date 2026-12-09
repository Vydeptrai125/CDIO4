<%@ Page Title="Quản Lý Kho Nguyên Liệu" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="Quanlykho.aspx.cs" Inherits="BunDauQR.Admin.QuanLyKho" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="ContentBreadcrumb" ContentPlaceHolderID="BreadcrumbContent" runat="server">
    Quản lý kho nguyên liệu
</asp:Content>

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActionsContent" runat="server">
    <a href="#dinh-muc-mon"
       class="hidden md:inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface border border-outline-variant/70 text-xs font-semibold transition-all">
        <span class="material-symbols-outlined text-[16px] text-primary">tune</span>
        <span>Định mức món</span>
    </a>
    <a href="#nhat-ky-kho"
       class="hidden md:inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface border border-outline-variant/70 text-xs font-semibold transition-all">
        <span class="material-symbols-outlined text-[16px] text-primary">history</span>
        <span>Nhật ký kho</span>
    </a>
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:UpdatePanel ID="Upd_QuanLyKho" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
        <ContentTemplate>
    <asp:HiddenField ID="Hf_MaNguyenLieu" runat="server" />

    <div class="max-w-7xl mx-auto flex flex-col gap-6">

        <!-- ===== HERO BANNER ===== -->
        <section class="relative overflow-hidden rounded-2xl bg-gradient-to-r from-primary via-[#75001d] to-primary-container px-6 py-6 sm:px-8 text-white shadow-card">
            <div class="absolute -right-12 -top-12 w-56 h-56 rounded-full bg-white/10 blur-2xl pointer-events-none"></div>
            <div class="absolute right-32 -bottom-16 w-44 h-44 rounded-full bg-amber-300/15 blur-2xl pointer-events-none"></div>

            <div class="relative flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div class="flex items-start sm:items-center gap-4">
                    <div class="w-12 h-12 rounded-2xl bg-white/15 backdrop-blur-sm border border-white/20 flex items-center justify-center shrink-0">
                        <span class="material-symbols-outlined text-[26px]">inventory_2</span>
                    </div>
                    <div>
                        <span class="inline-block text-[10px] font-bold uppercase tracking-[0.14em] text-primary-fixed/90 mb-0.5">Tồn kho &amp; Định mức</span>
                        <h1 class="font-display font-extrabold text-xl sm:text-2xl tracking-tight">Quản Lý Kho Nguyên Liệu</h1>
                        <p class="text-xs sm:text-sm text-white/80 mt-0.5">Nhập kho, cập nhật tồn kho, đồng bộ định mức nguyên liệu với Menu và tra cứu lịch sử chi tiết.</p>
                    </div>
                </div>
            </div>
        </section>

        <!-- ===== THỐNG KÊ NHANH ===== -->
        <section class="grid grid-cols-1 sm:grid-cols-3 gap-4">
            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Tổng nguyên liệu</div>
                    <div class="font-display text-3xl font-extrabold text-on-surface mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_TongNVL" runat="server" Text="0"></asp:Literal>
                    </div>
                    <div class="text-[11px] text-on-surface-variant mt-1">Đang quản lý trong kho</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-primary-soft text-primary ring-1 ring-primary/10 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">kitchen</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Sắp hết (&le; 25)</div>
                    <div class="font-display text-3xl font-extrabold text-rose-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_SapHet" runat="server" Text="00"></asp:Literal>
                    </div>
                    <div class="text-[11px] text-rose-600/80 mt-1">Cần kiểm tra nhập thêm</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-rose-50 text-rose-600 ring-1 ring-rose-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">warning</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Phiếu biến động</div>
                    <div class="font-display text-3xl font-extrabold text-emerald-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_TongPhieu" runat="server" Text="0"></asp:Literal>
                    </div>
                    <div class="text-[11px] text-emerald-700/80 mt-1">Tổng lượt ghi nhận lịch sử</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-emerald-50 text-emerald-600 ring-1 ring-emerald-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">receipt_long</span>
                </span>
            </div>
        </section>

        <!-- ===== PHẦN 1: NHẬP KHO & CẬP NHẬT TỒN KHO (UC12.1 & UC12.2) ===== -->
        <section class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
            <div class="px-6 py-4 border-b border-outline-variant/50 bg-gradient-to-b from-surface-container-low/70 to-white flex items-center gap-2.5">
                <span class="w-8 h-8 rounded-xl bg-primary-soft text-primary flex items-center justify-center">
                    <span class="material-symbols-outlined text-[18px]">inventory_2</span>
                </span>
                <div>
                    <h2 class="font-display font-bold text-sm text-on-surface">1. Nhập kho &amp; cập nhật tồn kho nguyên liệu</h2>
                    <p class="text-[11px] text-on-surface-variant">Lập phiếu nhập kho (kèm đơn giá), xuất dùng hoặc kiểm kê tồn thực tế và tự động ghi nhận lịch sử</p>
                </div>
            </div>

            <div class="p-6 border-b border-outline-variant/50">
                <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                    <div>
                        <label for="<%= Txt_TenNguyenLieu.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Tên nguyên liệu <span class="text-error">*</span>
                        </label>
                        <asp:TextBox ID="Txt_TenNguyenLieu" runat="server" MaxLength="150"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                            placeholder="VD: Bún tươi, Đậu hũ, Mắm tôm..."></asp:TextBox>
                    </div>

                    <div>
                        <label for="<%= Txt_DonViTinh.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Đơn vị tính <span class="text-error">*</span>
                        </label>
                        <asp:TextBox ID="Txt_DonViTinh" runat="server" MaxLength="20"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                            placeholder="VD: kg, miếng, lít, chục..."></asp:TextBox>
                    </div>

                    <div>
                        <label for="<%= Ddl_LoaiDieuChinh.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Loại thao tác <span class="text-error">*</span>
                        </label>
                        <asp:DropDownList ID="Ddl_LoaiDieuChinh" runat="server"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                            <asp:ListItem Value="Nhap" Selected="True">Nhập kho (+)</asp:ListItem>
                            <asp:ListItem Value="Xuat">Xuất kho (-)</asp:ListItem>
                            <asp:ListItem Value="KiemKe">Kiểm kê (Đặt tồn thực tế &ge; 0)</asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div>
                        <label for="<%= Txt_SoLuong.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Số lượng <span class="text-error">*</span>
                        </label>
                        <asp:TextBox ID="Txt_SoLuong" runat="server" TextMode="Number" step="0.001" min="0"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                            placeholder="VD: 10 hoặc 0.5"></asp:TextBox>
                    </div>

                    <div>
                        <label for="<%= Txt_DonGia.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Đơn giá nhập (VNĐ)
                        </label>
                        <asp:TextBox ID="Txt_DonGia" runat="server" TextMode="Number" step="1000" min="0"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                            placeholder="VD: 12000 (khi nhập kho)"></asp:TextBox>
                    </div>

                    <div>
                        <label for="<%= Txt_LyDo.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Lý do / Ghi chú phiếu
                        </label>
                        <asp:TextBox ID="Txt_LyDo" runat="server" MaxLength="200"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                            placeholder="VD: Nhập sáng, xuất ca trưa, kiểm kê cuối ca..."></asp:TextBox>
                    </div>
                </div>

                <div class="mt-5 flex flex-wrap items-center justify-end gap-2.5">
                    <asp:LinkButton ID="Btn_LamMoi" runat="server" OnClick="Btn_LamMoi_Click" CausesValidation="false"
                        CssClass="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface font-semibold text-sm transition-all">
                        <span class="material-symbols-outlined text-[18px]">refresh</span>
                        <span>Hủy / Làm mới</span>
                    </asp:LinkButton>

                    <asp:LinkButton ID="Btn_ThucHien" runat="server" OnClick="Btn_ThucHien_Click"
                        CssClass="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white font-semibold text-sm shadow-md shadow-primary/20 transition-all active:scale-[0.98]">
                        <span class="material-symbols-outlined text-[18px]">check_circle</span>
                        <span>Xác nhận phiếu kho</span>
                    </asp:LinkButton>
                </div>
            </div>

            <div class="px-6 py-4 border-b border-outline-variant/40 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div class="flex items-center gap-2">
                    <span class="w-2 h-2 rounded-full bg-primary-container"></span>
                    <h3 class="font-display font-bold text-sm text-on-surface">Danh sách tồn kho nguyên liệu</h3>
                </div>

                <div class="relative w-full sm:w-72">
                    <span class="material-symbols-outlined text-[18px] text-on-surface-variant/70 absolute left-3 top-1/2 -translate-y-1/2">search</span>
                    <asp:TextBox ID="Txt_TimKiem" runat="server" AutoPostBack="true" OnTextChanged="Txt_TimKiem_TextChanged"
                        CssClass="w-full pl-9 pr-3.5 py-2 bg-white border border-outline-variant rounded-xl text-xs font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                        placeholder="Tìm tên nguyên liệu..."></asp:TextBox>
                </div>
            </div>

            <div class="overflow-x-auto">
                <asp:GridView ID="Gv_NguyenLieu" runat="server" DataKeyNames="MaNguyenLieu" AutoGenerateColumns="False"
                    OnRowCommand="Gv_NguyenLieu_RowCommand"
                    CssClass="min-w-full text-left text-sm"
                    GridLines="None" ShowHeaderWhenEmpty="true" EmptyDataText="Chưa có nguyên liệu nào trong kho.">
                    <HeaderStyle CssClass="bg-surface-container-low/90 text-on-surface-variant border-b border-outline-variant/60" />
                    <RowStyle CssClass="group hover:bg-primary-soft/35 transition-colors border-b border-outline-variant/40 last:border-b-0" />
                    <EmptyDataRowStyle CssClass="py-12 text-center text-sm text-on-surface-variant" />

                    <Columns>
                        <asp:TemplateField HeaderText="STT">
                            <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-16" />
                            <ItemStyle CssClass="py-4 px-5 text-center text-xs font-semibold text-on-surface-variant tabular-nums" />
                            <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Nguyên liệu">
                            <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider" />
                            <ItemStyle CssClass="py-4 px-4 font-semibold text-on-surface group-hover:text-primary transition-colors" />
                            <ItemTemplate><%#: Eval("TenNguyenLieu") %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="ĐVT">
                            <HeaderStyle CssClass="py-3.5 px-4 text-center text-[11px] font-bold uppercase tracking-wider w-28" />
                            <ItemStyle CssClass="py-4 px-4 text-center text-xs font-semibold text-on-surface-variant" />
                            <ItemTemplate><%#: Eval("DonViTinh") %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Số lượng tồn">
                            <HeaderStyle CssClass="py-3.5 px-4 text-right text-[11px] font-bold uppercase tracking-wider w-36" />
                            <ItemStyle CssClass="py-4 px-4 text-right font-display font-bold text-[15px] text-primary whitespace-nowrap tabular-nums" />
                            <ItemTemplate><%# string.Format("{0:0.###}", Eval("SoLuongTon")) %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Mức tồn">
                            <HeaderStyle CssClass="py-3.5 px-4 text-center text-[11px] font-bold uppercase tracking-wider w-32" />
                            <ItemStyle CssClass="py-4 px-4 text-center whitespace-nowrap" />
                            <ItemTemplate>
                                <span class='<%# LaSapHet(Eval("SoLuongTon"), Eval("DonViTinh"))
                                    ? "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-rose-50 text-rose-700 ring-1 ring-rose-200"
                                    : "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200" %>'>
                                    <span class='<%# LaSapHet(Eval("SoLuongTon"), Eval("DonViTinh")) ? "w-1.5 h-1.5 rounded-full bg-rose-500" : "w-1.5 h-1.5 rounded-full bg-emerald-500" %>'></span>
                                    <span><%# Convert.ToDecimal(Eval("SoLuongTon")) <= 0 ? "Đã hết" : (LaSapHet(Eval("SoLuongTon"), Eval("DonViTinh")) ? "Sắp hết" : "Đủ dùng") %></span>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Thao tác">
                            <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-52" />
                            <ItemStyle CssClass="py-4 px-5 text-center whitespace-nowrap" />
                            <ItemTemplate>
                                <div class="inline-flex items-center justify-center gap-1.5">
                                    <asp:LinkButton ID="Btn_ChonNVL" runat="server" CommandName="ChonNVL" CommandArgument='<%# Eval("MaNguyenLieu") %>'
                                        CausesValidation="false"
                                        CssClass="inline-flex items-center gap-1 px-3 py-1.5 text-xs font-semibold rounded-lg bg-primary-soft text-primary ring-1 ring-primary/15 hover:bg-primary-container hover:text-white transition-all">
                                        <span class="material-symbols-outlined text-[15px]">edit_note</span>
                                        <span>Điều chỉnh</span>
                                    </asp:LinkButton>

                                    <asp:LinkButton ID="Btn_XoaNVL" runat="server" CommandName="XoaNVL" CommandArgument='<%# Eval("MaNguyenLieu") %>'
                                        CausesValidation="false"
                                        OnClientClick="return confirm('Xóa nguyên liệu này khỏi kho?');"
                                        CssClass="inline-flex items-center gap-1 px-3 py-1.5 text-xs font-semibold rounded-lg bg-rose-50 text-rose-700 ring-1 ring-rose-200/80 hover:bg-rose-600 hover:text-white transition-all">
                                        <span class="material-symbols-outlined text-[15px]">delete</span>
                                        <span>Xóa</span>
                                    </asp:LinkButton>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </section>

        <!-- ===== PHẦN 2: ĐỊNH MỨC NGUYÊN LIỆU & ĐỒNG BỘ MENU (UC02.1) ===== -->
        <section id="dinh-muc-mon" class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
            <div class="px-6 py-4 border-b border-outline-variant/50 bg-gradient-to-b from-surface-container-low/70 to-white flex flex-col sm:flex-row sm:items-center justify-between gap-2">
                <div class="flex items-center gap-2.5">
                    <span class="w-8 h-8 rounded-xl bg-primary-soft text-primary flex items-center justify-center">
                        <span class="material-symbols-outlined text-[18px]">tune</span>
                    </span>
                    <div>
                        <h2 class="font-display font-bold text-sm text-on-surface">2. Định mức nguyên liệu theo món (Tự động đồng bộ Menu)</h2>
                        <p class="text-[11px] text-on-surface-variant">Chọn 1 món và tích chọn cùng lúc tất cả nguyên liệu/topping kèm định lượng; khi tồn kho thấp hơn định mức, món tự động chuyển Hết món</p>
                    </div>
                </div>
                <span class="px-3 py-1 rounded-full bg-surface-container-low text-on-surface-variant text-xs font-semibold whitespace-nowrap">
                    Đã cấu hình <strong class="text-primary"><asp:Literal ID="Lit_SoMonCoDinhMuc" runat="server" Text="0" /></strong> món
                </span>
            </div>

            <div class="p-6 border-b border-outline-variant/50 bg-surface-container-low/20">
                <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 items-start">
                    <!-- Chọn món ăn -->
                    <div class="lg:col-span-4 space-y-3">
                        <div>
                            <label for="<%= Ddl_MonAnDinhMuc.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                1. Chọn món ăn <span class="text-error">*</span>
                            </label>
                            <asp:DropDownList ID="Ddl_MonAnDinhMuc" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Ddl_MonAnDinhMuc_SelectedIndexChanged"
                                CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                            </asp:DropDownList>
                        </div>

                        <div class="p-3.5 rounded-xl bg-white border border-outline-variant/60 space-y-1.5 text-xs text-on-surface-variant">
                            <div class="flex items-center justify-between">
                                <span class="font-semibold text-on-surface">Đang cấu hình cho món này:</span>
                                <span class="px-2 py-0.5 rounded-full bg-primary-soft text-primary font-bold">
                                    <asp:Literal ID="Lit_SoNLDaChon" runat="server" Text="0" /> nguyên liệu
                                </span>
                            </div>
                            <p class="leading-relaxed">Tích chọn các nguyên liệu có trong món ở khung bên phải và nhập định lượng cho <strong>1 phần</strong>. Bỏ tích để gỡ nguyên liệu khỏi món.</p>
                        </div>

                        <asp:LinkButton ID="Btn_LuuDinhMuc" runat="server" OnClick="Btn_LuuDinhMuc_Click"
                            CssClass="w-full inline-flex items-center justify-center gap-2 px-5 py-3 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white font-semibold text-sm shadow-md shadow-primary/20 transition-all active:scale-[0.98]">
                            <span class="material-symbols-outlined text-[18px]">save</span>
                            <span>Lưu toàn bộ định mức món</span>
                        </asp:LinkButton>
                    </div>

                    <!-- Danh sách chọn nhiều nguyên liệu cùng lúc -->
                    <div class="lg:col-span-8">
                        <div class="flex items-center justify-between mb-1.5">
                            <span class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant">
                                2. Chọn nguyên liệu &amp; nhập định lượng / 1 phần <span class="text-error">*</span>
                            </span>
                            <span class="text-[11px] text-on-surface-variant">Nhập số sẽ tự động tích chọn</span>
                        </div>

                        <div class="grid grid-cols-1 sm:grid-cols-2 gap-2.5 max-h-80 overflow-y-auto pr-1">
                            <asp:Repeater ID="Rpt_ChonNguyenLieu" runat="server">
                                <ItemTemplate>
                                    <div class="js-recipe-item flex items-center justify-between gap-2 p-2.5 rounded-xl border transition-all <%# (bool)Eval("DaChon") ? "bg-primary-soft/45 border-primary/40" : "bg-white border-outline-variant/70 hover:border-primary/30" %>">
                                        <asp:HiddenField ID="Hf_MaNL" runat="server" Value='<%# Eval("MaNguyenLieu") %>' />
                                        <label class="flex items-center gap-2.5 min-w-0 flex-1 cursor-pointer select-none">
                                            <asp:CheckBox ID="Chk_Chon" runat="server" Checked='<%# (bool)Eval("DaChon") %>'
                                                CssClass="js-recipe-chk shrink-0 accent-primary" />
                                            <span class="min-w-0">
                                                <span class="block text-xs font-bold text-on-surface truncate"><%#: Eval("TenNguyenLieu") %></span>
                                                <span class="block text-[11px] text-on-surface-variant">Tồn: <%# string.Format("{0:0.###}", Eval("SoLuongTon")) %> <%#: Eval("DonViTinh") %></span>
                                            </span>
                                        </label>
                                        <div class="flex items-center gap-1 shrink-0">
                                            <asp:TextBox ID="Txt_DinhLuong" runat="server" Text='<%# Eval("DinhLuongText") %>'
                                                TextMode="Number" step="0.001" min="0.001" placeholder="0.000"
                                                CssClass="js-recipe-qty w-20 px-2 py-1.5 bg-white border border-outline-variant rounded-lg text-xs font-bold text-right text-primary focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary" />
                                            <span class="text-[11px] font-semibold text-on-surface-variant w-10 truncate"><%#: Eval("DonViTinh") %></span>
                                        </div>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Bảng hiển thị gọn dạng Accordion (Phương án 2) -->
            <div class="px-6 py-3 border-b border-outline-variant/40 bg-white flex flex-wrap items-center justify-between gap-2">
                <span class="text-xs text-on-surface-variant">Bấm vào dòng món ăn để xem bảng chi tiết nguyên liệu, định mức và tồn kho</span>
                <button type="button" onclick="toggleAllRecipes(this)" data-expanded="0"
                        class="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-surface-container-low hover:bg-surface-container text-on-surface text-xs font-semibold transition-colors cursor-pointer">
                    <span class="material-symbols-outlined text-[16px] text-primary">unfold_more</span>
                    <span class="js-toggle-all-text">Mở rộng tất cả</span>
                </button>
            </div>

            <div class="overflow-x-auto">
                <table class="min-w-full text-left text-sm">
                    <thead class="bg-surface-container-low/90 text-on-surface-variant border-b border-outline-variant/60">
                        <tr>
                            <th class="py-3.5 px-5 text-[11px] font-bold uppercase tracking-wider">Món ăn</th>
                            <th class="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider">Tóm tắt định mức</th>
                            <th class="py-3.5 px-4 text-center text-[11px] font-bold uppercase tracking-wider w-44">Đáp ứng Menu</th>
                            <th class="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-44">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-outline-variant/40">
                        <asp:Repeater ID="Rpt_DinhMucTheoMon" runat="server" OnItemCommand="Rpt_DinhMucTheoMon_ItemCommand">
                            <ItemTemplate>
                                <tr onclick="toggleRecipeRow(this)" class="js-acc-head group hover:bg-primary-soft/30 transition-colors cursor-pointer select-none <%# (bool)Eval("DuNguyenLieu") ? "" : "bg-rose-50/35" %>">
                                    <td class="py-3.5 px-5">
                                        <div class="flex items-center gap-2.5">
                                            <span class="js-acc-icon material-symbols-outlined text-[20px] text-on-surface-variant group-hover:text-primary transition-transform duration-200">chevron_right</span>
                                            <span class="font-bold text-on-surface group-hover:text-primary transition-colors"><%#: Eval("TenMon") %></span>
                                        </div>
                                    </td>
                                    <td class="py-3.5 px-4">
                                        <div class="flex flex-wrap items-center gap-2 text-xs">
                                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-md bg-surface-container-low font-semibold text-on-surface">
                                                <%# Eval("SoNguyenLieu") %> nguyên liệu
                                            </span>
                                            <span class="text-on-surface-variant">•</span>
                                            <span class='<%# (bool)Eval("DuNguyenLieu") ? "text-on-surface-variant font-medium" : "text-rose-700 font-semibold" %>'>
                                                <%# (bool)Eval("DuNguyenLieu")
                                                    ? ("Đáp ứng ~" + string.Format("{0:N0}", Eval("SoPhanUocTinh")) + " phần")
                                                    : "Không đủ làm 1 phần" %>
                                            </span>
                                        </div>
                                    </td>
                                    <td class="py-3.5 px-4 text-center whitespace-nowrap">
                                        <span class='<%# (bool)Eval("DuNguyenLieu")
                                            ? "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200"
                                            : "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-rose-50 text-rose-700 ring-1 ring-rose-200" %>'>
                                            <span class='<%# (bool)Eval("DuNguyenLieu") ? "w-1.5 h-1.5 rounded-full bg-emerald-500" : "w-1.5 h-1.5 rounded-full bg-rose-500" %>'></span>
                                            <span><%# (bool)Eval("DuNguyenLieu") ? "Đủ nguyên liệu" : ("Thiếu " + Eval("SoThieu") + " nguyên liệu") %></span>
                                        </span>
                                    </td>
                                    <td class="py-3.5 px-5 text-center whitespace-nowrap" onclick="event.stopPropagation();">
                                        <div class="inline-flex items-center justify-center gap-1.5">
                                            <asp:LinkButton ID="Btn_SuaDinhMucMon" runat="server" CommandName="SuaMon"
                                                CommandArgument='<%# Eval("MaMon") %>' CausesValidation="false"
                                                CssClass="inline-flex items-center gap-1 px-3 py-1.5 text-xs font-semibold rounded-lg bg-primary-soft text-primary ring-1 ring-primary/15 hover:bg-primary-container hover:text-white transition-all">
                                                <span class="material-symbols-outlined text-[15px]">edit</span>
                                                <span>Sửa</span>
                                            </asp:LinkButton>
                                            <asp:LinkButton ID="Btn_XoaDinhMucMon" runat="server" CommandName="XoaMon"
                                                CommandArgument='<%# Eval("MaMon") %>' CausesValidation="false"
                                                OnClientClick="return confirm('Xóa toàn bộ định mức nguyên liệu của món này?');"
                                                CssClass="inline-flex items-center gap-1 px-3 py-1.5 text-xs font-semibold rounded-lg bg-rose-50 text-rose-700 ring-1 ring-rose-200/80 hover:bg-rose-600 hover:text-white transition-all">
                                                <span class="material-symbols-outlined text-[15px]">delete</span>
                                                <span>Xóa</span>
                                            </asp:LinkButton>
                                        </div>
                                    </td>
                                </tr>
                                <tr class="js-acc-body hidden bg-surface-container-low/45">
                                    <td colspan="4" class="px-5 sm:px-10 py-3.5">
                                        <div class="rounded-xl bg-white border border-outline-variant/60 overflow-hidden shadow-sm">
                                            <table class="min-w-full text-xs">
                                                <thead class="bg-surface-container-low/80 text-on-surface-variant border-b border-outline-variant/50">
                                                    <tr>
                                                        <th class="py-2.5 px-4 text-left font-bold uppercase tracking-wider">Nguyên liệu</th>
                                                        <th class="py-2.5 px-4 text-right font-bold uppercase tracking-wider w-40">Định mức / phần</th>
                                                        <th class="py-2.5 px-4 text-right font-bold uppercase tracking-wider w-40">Tồn kho hiện tại</th>
                                                        <th class="py-2.5 px-4 text-center font-bold uppercase tracking-wider w-32">Trạng thái</th>
                                                    </tr>
                                                </thead>
                                                <tbody class="divide-y divide-outline-variant/35">
                                                    <asp:Repeater ID="Rpt_ChiTietNL" runat="server" DataSource='<%# Eval("NguyenLieu") %>'>
                                                        <ItemTemplate>
                                                            <tr class='<%# (bool)Eval("Thieu") ? "bg-rose-50/55" : "hover:bg-surface-container-low/40" %>'>
                                                                <td class="py-2.5 px-4 font-semibold text-on-surface"><%#: Eval("TenNguyenLieu") %></td>
                                                                <td class="py-2.5 px-4 text-right font-display font-bold text-primary tabular-nums whitespace-nowrap">
                                                                    <%# string.Format("{0:0.###}", Eval("SoLuong")) %> <%#: Eval("DonViTinh") %>
                                                                </td>
                                                                <td class="py-2.5 px-4 text-right font-semibold text-on-surface tabular-nums whitespace-nowrap">
                                                                    <%# string.Format("{0:0.###}", Eval("SoLuongTon")) %> <%#: Eval("DonViTinh") %>
                                                                </td>
                                                                <td class="py-2.5 px-4 text-center whitespace-nowrap">
                                                                    <span class='<%# (bool)Eval("Thieu")
                                                                        ? "inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-semibold bg-rose-100 text-rose-700"
                                                                        : "inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-semibold bg-emerald-50 text-emerald-700" %>'>
                                                                        <span class='<%# (bool)Eval("Thieu") ? "w-1.5 h-1.5 rounded-full bg-rose-500" : "w-1.5 h-1.5 rounded-full bg-emerald-500" %>'></span>
                                                                        <span><%# (bool)Eval("Thieu") ? "Thiếu" : "Đủ" %></span>
                                                                    </span>
                                                                </td>
                                                            </tr>
                                                        </ItemTemplate>
                                                    </asp:Repeater>
                                                </tbody>
                                            </table>
                                        </div>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                        <asp:PlaceHolder ID="Ph_EmptyDinhMuc" runat="server" Visible="false">
                            <tr>
                                <td colspan="4" class="py-12 text-center text-sm text-on-surface-variant">Chưa có định mức nguyên liệu nào được thiết lập.</td>
                            </tr>
                        </asp:PlaceHolder>
                    </tbody>
                </table>
            </div>
        </section>

        <script>
            window.toggleRecipeRow = function (headRow) {
                var bodyRow = headRow && headRow.nextElementSibling;
                if (!bodyRow || !bodyRow.classList.contains('js-acc-body')) return;
                var open = bodyRow.classList.contains('hidden');
                bodyRow.classList.toggle('hidden', !open);
                var icon = headRow.querySelector('.js-acc-icon');
                if (icon) icon.style.transform = open ? 'rotate(90deg)' : '';
            };

            window.toggleAllRecipes = function (btn) {
                var expand = btn.getAttribute('data-expanded') !== '1';
                btn.setAttribute('data-expanded', expand ? '1' : '0');
                var label = btn.querySelector('.js-toggle-all-text');
                if (label) label.textContent = expand ? 'Thu gọn tất cả' : 'Mở rộng tất cả';
                document.querySelectorAll('.js-acc-head').forEach(function (headRow) {
                    var bodyRow = headRow.nextElementSibling;
                    if (!bodyRow || !bodyRow.classList.contains('js-acc-body')) return;
                    bodyRow.classList.toggle('hidden', !expand);
                    var icon = headRow.querySelector('.js-acc-icon');
                    if (icon) icon.style.transform = expand ? 'rotate(90deg)' : '';
                });
            };

            window.bindRecipeInputs = function () {
                document.querySelectorAll('.js-recipe-item').forEach(function (card) {
                    if (card.dataset.bound === '1') return;
                    card.dataset.bound = '1';
                    var chk = card.querySelector('input[type="checkbox"]');
                    var qty = card.querySelector('.js-recipe-qty');
                    if (!chk || !qty) return;
                    function syncStyle() {
                        card.classList.toggle('bg-primary-soft/45', chk.checked);
                        card.classList.toggle('border-primary/40', chk.checked);
                        card.classList.toggle('bg-white', !chk.checked);
                        card.classList.toggle('border-outline-variant/70', !chk.checked);
                    }
                    qty.addEventListener('input', function () {
                        if (qty.value && parseFloat(qty.value) > 0) chk.checked = true;
                        syncStyle();
                    });
                    chk.addEventListener('change', function () {
                        if (!chk.checked) qty.value = '';
                        else if (!qty.value) qty.focus();
                        syncStyle();
                    });
                });
            };
            window.bindRecipeInputs();
            if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager && !window._khoPrmBound) {
                window._khoPrmBound = true;
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                    window.bindRecipeInputs();
                });
            }
        </script>

        <!-- ===== PHẦN 3: LỊCH SỬ CẬP NHẬT KHO (UC12.3) ===== -->
        <section id="nhat-ky-kho" class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
            <div class="px-6 py-4 border-b border-outline-variant/50 bg-gradient-to-b from-surface-container-low/70 to-white flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div class="flex items-center gap-2.5">
                    <span class="w-8 h-8 rounded-xl bg-primary-soft text-primary flex items-center justify-center">
                        <span class="material-symbols-outlined text-[18px]">history</span>
                    </span>
                    <div>
                        <h2 class="font-display font-bold text-sm text-on-surface">3. Lịch sử cập nhật &amp; biến động kho</h2>
                        <p class="text-[11px] text-on-surface-variant">Tra cứu theo từ khóa, loại điều chỉnh, khoảng thời gian và nhấn vào từng dòng để xem chi tiết</p>
                    </div>
                </div>
                <span class="px-3 py-1 rounded-full bg-surface-container-low text-on-surface-variant text-xs font-semibold">
                    Tìm thấy <strong class="text-primary"><asp:Literal ID="Lit_KetQuaLichSu" runat="server" Text="0" /></strong> phiếu
                </span>
            </div>

            <!-- Bộ lọc lịch sử kho -->
            <div class="p-5 border-b border-outline-variant/50 bg-surface-container-low/30">
                <div class="grid grid-cols-1 md:grid-cols-12 gap-3 items-end">
                    <div class="md:col-span-3">
                        <label for="<%= Txt_TimLichSu.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1">
                            Từ khóa (NVL / Lý do)
                        </label>
                        <asp:TextBox ID="Txt_TimLichSu" runat="server" MaxLength="150"
                            placeholder="Tìm nguyên liệu, lý do..."
                            CssClass="w-full px-3.5 py-2 bg-white border border-outline-variant rounded-xl text-xs font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary" />
                    </div>

                    <div class="md:col-span-3">
                        <label for="<%= Ddl_LocLoaiLichSu.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1">
                            Loại điều chỉnh
                        </label>
                        <asp:DropDownList ID="Ddl_LocLoaiLichSu" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Btn_LocLichSu_Click"
                            CssClass="w-full px-3.5 py-2 bg-white border border-outline-variant rounded-xl text-xs font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary">
                            <asp:ListItem Value="" Text="Tất cả loại" />
                            <asp:ListItem Value="NhapKho" Text="Nhập kho" />
                            <asp:ListItem Value="DieuChinh" Text="Điều chỉnh (Xuất / Kiểm kê)" />
                            <asp:ListItem Value="TruTheoDon" Text="Trừ theo đơn" />
                        </asp:DropDownList>
                    </div>

                    <div class="md:col-span-2">
                        <label for="<%= Txt_TuNgay.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1">
                            Từ ngày
                        </label>
                        <asp:TextBox ID="Txt_TuNgay" runat="server" TextMode="Date"
                            CssClass="w-full px-3 py-2 bg-white border border-outline-variant rounded-xl text-xs font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary" />
                    </div>

                    <div class="md:col-span-2">
                        <label for="<%= Txt_DenNgay.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1">
                            Đến ngày
                        </label>
                        <asp:TextBox ID="Txt_DenNgay" runat="server" TextMode="Date"
                            CssClass="w-full px-3 py-2 bg-white border border-outline-variant rounded-xl text-xs font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary" />
                    </div>

                    <div class="md:col-span-2 flex items-center gap-2">
                        <asp:LinkButton ID="Btn_LocLichSu" runat="server" OnClick="Btn_LocLichSu_Click" CausesValidation="false"
                            CssClass="flex-1 inline-flex items-center justify-center gap-1 px-3 py-2 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold shadow-sm transition-all">
                            <span class="material-symbols-outlined text-[15px]">filter_list</span>
                            <span>Lọc</span>
                        </asp:LinkButton>

                        <asp:LinkButton ID="Btn_DatLaiLichSu" runat="server" OnClick="Btn_DatLaiLichSu_Click" CausesValidation="false"
                            ToolTip="Đặt lại bộ lọc lịch sử"
                            CssClass="inline-flex items-center justify-center p-2 rounded-xl border border-outline-variant bg-white hover:bg-surface-container-low text-on-surface-variant hover:text-primary transition-all">
                            <span class="material-symbols-outlined text-[17px]">restart_alt</span>
                        </asp:LinkButton>
                    </div>
                </div>
            </div>

            <div class="overflow-x-auto">
                <asp:GridView ID="Gv_LichSuKho" runat="server" DataKeyNames="MaLichSu" AutoGenerateColumns="False"
                    OnRowCommand="Gv_LichSuKho_RowCommand"
                    CssClass="min-w-full text-left text-sm"
                    GridLines="None" ShowHeaderWhenEmpty="true" EmptyDataText="Không có lịch sử biến động kho phù hợp.">
                    <HeaderStyle CssClass="bg-surface-container-low/90 text-on-surface-variant border-b border-outline-variant/60" />
                    <RowStyle CssClass="hover:bg-primary-soft/35 transition-colors border-b border-outline-variant/40 last:border-b-0" />
                    <EmptyDataRowStyle CssClass="py-12 text-center text-sm text-on-surface-variant" />

                    <Columns>
                        <asp:TemplateField HeaderText="Thời gian">
                            <HeaderStyle CssClass="py-3.5 px-5 text-[11px] font-bold uppercase tracking-wider w-40" />
                            <ItemStyle CssClass="py-4 px-5 text-xs font-medium text-on-surface-variant whitespace-nowrap tabular-nums" />
                            <ItemTemplate><%# string.Format("{0:dd/MM/yyyy HH:mm}", Eval("ThoiGian")) %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Nguyên liệu">
                            <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider" />
                            <ItemStyle CssClass="py-4 px-4 font-semibold text-on-surface" />
                            <ItemTemplate><%#: Eval("TenNguyenLieu") %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Loại">
                            <HeaderStyle CssClass="py-3.5 px-4 text-center text-[11px] font-bold uppercase tracking-wider w-32" />
                            <ItemStyle CssClass="py-4 px-4 text-center whitespace-nowrap" />
                            <ItemTemplate>
                                <span class='<%# LayCssLoaiLichSu(Eval("LoaiDieuChinh")) %>'>
                                    <%#: LayTenLoaiLichSu(Eval("LoaiDieuChinh")) %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Thay đổi">
                            <HeaderStyle CssClass="py-3.5 px-4 text-right text-[11px] font-bold uppercase tracking-wider w-32" />
                            <ItemStyle CssClass="py-4 px-4 text-right font-display font-bold whitespace-nowrap tabular-nums" />
                            <ItemTemplate>
                                <span class='<%# Convert.ToDecimal(Eval("SoLuongThayDoi")) >= 0 ? "text-emerald-700" : "text-rose-600" %>'>
                                    <%# string.Format("{0:+0.###;-0.###;0}", Eval("SoLuongThayDoi")) %> <%#: Eval("DonViTinh") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Tồn sau">
                            <HeaderStyle CssClass="py-3.5 px-4 text-right text-[11px] font-bold uppercase tracking-wider w-32" />
                            <ItemStyle CssClass="py-4 px-4 text-right font-semibold text-on-surface whitespace-nowrap tabular-nums" />
                            <ItemTemplate><%# string.Format("{0:0.###}", Eval("TonSau")) %> <%#: Eval("DonViTinh") %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Người thực hiện">
                            <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider w-36" />
                            <ItemStyle CssClass="py-4 px-4 text-xs font-medium text-on-surface-variant whitespace-nowrap" />
                            <ItemTemplate><%#: Eval("NguoiThucHien") %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Chi tiết">
                            <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-28" />
                            <ItemStyle CssClass="py-4 px-5 text-center whitespace-nowrap" />
                            <ItemTemplate>
                                <asp:LinkButton ID="Btn_XemChiTiet" runat="server" CommandName="XemChiTiet" CommandArgument='<%# Eval("MaLichSu") %>'
                                    CausesValidation="false"
                                    CssClass="inline-flex items-center gap-1 px-2.5 py-1.5 text-xs font-semibold rounded-lg bg-sky-50 text-sky-700 ring-1 ring-sky-200/80 hover:bg-sky-600 hover:text-white transition-all">
                                    <span class="material-symbols-outlined text-[15px]">visibility</span>
                                    <span>Xem</span>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </section>

        <!-- ===== PHẦN 4: CÀI ĐẶT EMAIL NHẬN CẢNH BÁO TỒN KHO ===== -->
        <section id="cai-dat-email" class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
            <div class="px-6 py-4 border-b border-outline-variant/50 bg-gradient-to-b from-surface-container-low/70 to-white flex items-center gap-2.5">
                <span class="w-8 h-8 rounded-xl bg-primary-soft text-primary flex items-center justify-center">
                    <span class="material-symbols-outlined text-[18px]">mail</span>
                </span>
                <div>
                    <h2 class="font-display font-bold text-sm text-on-surface">4. Cài đặt Email nhận cảnh báo nguyên liệu sắp hết</h2>
                    <p class="text-[11px] text-on-surface-variant">Tự nhập Email muốn nhận thông báo (có thể nhập nhiều email, cách nhau bằng dấu phẩy). Dùng Gmail + App Password 16 ký tự để gửi.</p>
                </div>
            </div>

            <div class="p-6 space-y-4">
                <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                    <div>
                        <label for="<%= Txt_EmailNhan.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Email nhận cảnh báo <span class="text-error">*</span>
                        </label>
                        <asp:TextBox ID="Txt_EmailNhan" runat="server" MaxLength="300" autocomplete="off"
                            placeholder="VD: chuquan@gmail.com, quanly@gmail.com"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary" />
                    </div>
                    <div>
                        <label for="<%= Txt_SmtpUser.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Gmail gửi đi (SMTP)
                        </label>
                        <asp:TextBox ID="Txt_SmtpUser" runat="server" MaxLength="150" autocomplete="off"
                            placeholder="VD: bundau.alert@gmail.com"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary" />
                    </div>
                    <div>
                        <label for="<%= Txt_SmtpPass.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            App Password Gmail (16 ký tự)
                        </label>
                        <asp:TextBox ID="Txt_SmtpPass" runat="server" TextMode="Password" MaxLength="100" autocomplete="new-password"
                            placeholder="Để trống nếu giữ nguyên mật khẩu đã lưu"
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary" />
                    </div>
                </div>

                <div class="flex flex-wrap items-center justify-between gap-3 pt-1">
                    <label class="inline-flex items-center gap-2 text-xs font-semibold text-on-surface cursor-pointer select-none">
                        <asp:CheckBox ID="Chk_TuDongEmail" runat="server" Checked="true" CssClass="accent-primary" />
                        <span>Tự động gửi Email khi kho tụt xuống ngưỡng cảnh báo hoặc khi Bếp bấm "Báo Admin nhập gấp"</span>
                    </label>
                    <div class="flex flex-wrap items-center gap-2">
                        <asp:LinkButton ID="Btn_GuiThuEmail" runat="server" OnClick="Btn_GuiThuEmail_Click" CausesValidation="false"
                            CssClass="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-primary border border-outline-variant text-xs font-bold transition-all">
                            <span class="material-symbols-outlined text-[17px]">send</span>
                            <span>Gửi thử Email ngay</span>
                        </asp:LinkButton>
                        <asp:LinkButton ID="Btn_LuuEmail" runat="server" OnClick="Btn_LuuEmail_Click" CausesValidation="false"
                            CssClass="inline-flex items-center gap-1.5 px-5 py-2.5 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white text-xs font-bold shadow-md shadow-primary/20 transition-all">
                            <span class="material-symbols-outlined text-[17px]">save</span>
                            <span>Lưu cài đặt Email</span>
                        </asp:LinkButton>
                    </div>
                </div>
            </div>
        </section>

    </div>

    <!-- ===== MODAL XEM CHI TIẾT PHIẾU LỊCH SỬ KHO (UC12.3) ===== -->
    <asp:Panel ID="Pnl_ModalChiTietKho" runat="server" Visible="false">
        <div onclick="if(event.target === this) document.getElementById('<%= Btn_DongChiTietTop.ClientID %>').click();"
             class="fixed inset-0 z-50 bg-stone-950/55 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
            <section class="w-full max-w-lg bg-white rounded-3xl shadow-2xl border border-outline-variant/60 overflow-hidden my-auto">
                <div class="bg-gradient-to-r from-primary to-primary-container px-6 py-5 flex items-center justify-between text-white">
                    <div class="flex items-center gap-3">
                        <div class="w-10 h-10 rounded-xl bg-white/15 border border-white/20 flex items-center justify-center">
                            <span class="material-symbols-outlined text-[22px]">receipt_long</span>
                        </div>
                        <div>
                            <h3 class="font-display font-bold text-base tracking-tight">
                                Chi Tiết Phiếu Kho #<asp:Literal ID="Lit_CtMaPhieu" runat="server" />
                            </h3>
                            <p class="text-xs text-white/80">Thông tin đầy đủ của đợt cập nhật kho</p>
                        </div>
                    </div>
                    <asp:LinkButton ID="Btn_DongChiTietTop" runat="server" OnClick="Btn_DongChiTiet_Click" CausesValidation="false"
                        CssClass="w-9 h-9 rounded-xl bg-white/15 hover:bg-white/25 text-white flex items-center justify-center transition-colors">
                        <span class="material-symbols-outlined text-[20px]">close</span>
                    </asp:LinkButton>
                </div>

                <div class="p-6 flex flex-col gap-3 text-sm">
                    <div class="grid grid-cols-2 gap-3 p-4 rounded-2xl bg-surface-container-low/70 border border-outline-variant/50">
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Thời gian</div>
                            <div class="font-semibold text-on-surface mt-0.5 tabular-nums"><asp:Literal ID="Lit_CtThoiGian" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Loại điều chỉnh</div>
                            <div class="font-semibold text-primary mt-0.5"><asp:Literal ID="Lit_CtLoai" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Nguyên liệu</div>
                            <div class="font-semibold text-on-surface mt-0.5"><asp:Literal ID="Lit_CtNguyenLieu" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Người thực hiện</div>
                            <div class="font-semibold text-on-surface mt-0.5"><asp:Literal ID="Lit_CtNguoiThucHien" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Số lượng thay đổi</div>
                            <div class="font-display font-bold text-primary mt-0.5 tabular-nums"><asp:Literal ID="Lit_CtThayDoi" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Tồn sau cập nhật</div>
                            <div class="font-display font-bold text-on-surface mt-0.5 tabular-nums"><asp:Literal ID="Lit_CtTonSau" runat="server" /></div>
                        </div>
                        <div class="col-span-2">
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Đơn giá nhập</div>
                            <div class="font-semibold text-on-surface mt-0.5 tabular-nums"><asp:Literal ID="Lit_CtDonGia" runat="server" /></div>
                        </div>
                        <div class="col-span-2">
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Lý do / Ghi chú</div>
                            <div class="text-on-surface mt-0.5"><asp:Literal ID="Lit_CtLyDo" runat="server" /></div>
                        </div>
                    </div>

                    <div class="pt-2 flex justify-end">
                        <asp:LinkButton ID="Btn_DongChiTietBottom" runat="server" OnClick="Btn_DongChiTiet_Click" CausesValidation="false"
                            CssClass="px-5 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-white font-semibold text-sm transition-colors">
                            Đóng
                        </asp:LinkButton>
                    </div>
                </div>
            </section>
        </div>
    </asp:Panel>
        </ContentTemplate>
    </asp:UpdatePanel>

    <asp:UpdateProgress ID="UpdProg_Kho" runat="server" AssociatedUpdatePanelID="Upd_QuanLyKho" DisplayAfter="150">
        <ProgressTemplate>
            <div class="fixed bottom-5 right-5 z-50 inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-primary text-white text-xs font-semibold shadow-lg">
                <span class="material-symbols-outlined text-[16px] animate-spin">progress_activity</span>
                <span>Đang cập nhật...</span>
            </div>
        </ProgressTemplate>
    </asp:UpdateProgress>

    <div id="khoToast" class="fixed bottom-5 right-5 z-50 hidden max-w-sm items-center gap-2.5 px-4 py-3 rounded-xl bg-stone-900 text-white text-xs font-semibold shadow-xl">
        <span class="material-symbols-outlined text-[18px] text-emerald-400">check_circle</span>
        <span id="khoToastText"></span>
    </div>

    <script>
        window.showKhoToast = function (msg) {
            var box = document.getElementById('khoToast');
            var txt = document.getElementById('khoToastText');
            if (!box || !txt) return;
            txt.textContent = msg;
            box.classList.remove('hidden');
            box.classList.add('flex');
            clearTimeout(window._khoToastTimer);
            window._khoToastTimer = setTimeout(function () {
                box.classList.add('hidden');
                box.classList.remove('flex');
            }, 3500);
        };
    </script>
</asp:Content>

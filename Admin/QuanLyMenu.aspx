<%@ Page Title="Quản Lý Menu" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyMenu.aspx.cs" Inherits="BunDauQR.Admin.QuanLyMenu" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="ContentBreadcrumb" ContentPlaceHolderID="BreadcrumbContent" runat="server">
    Quản lý Menu
</asp:Content>

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActionsContent" runat="server">
    <asp:LinkButton ID="Btn_ThemMonHeader" runat="server" OnClick="Btn_MoModalThem_Click" CausesValidation="false"
        CssClass="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white text-xs font-semibold shadow-sm shadow-primary/20 transition-all active:scale-[0.98]">
        <span class="material-symbols-outlined text-[16px]">add</span>
        <span>Thêm món mới</span>
    </asp:LinkButton>
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="max-w-7xl mx-auto flex flex-col gap-6">

        <!-- ===== HERO BANNER ===== -->
        <section class="relative overflow-hidden rounded-2xl bg-gradient-to-r from-primary via-[#75001d] to-primary-container px-6 py-6 sm:px-8 text-white shadow-card">
            <div class="absolute -right-12 -top-12 w-56 h-56 rounded-full bg-white/10 blur-2xl pointer-events-none"></div>
            <div class="absolute right-32 -bottom-16 w-44 h-44 rounded-full bg-amber-300/15 blur-2xl pointer-events-none"></div>

            <div class="relative flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div class="flex items-start sm:items-center gap-4">
                    <div class="w-12 h-12 rounded-2xl bg-white/15 backdrop-blur-sm border border-white/20 flex items-center justify-center shrink-0">
                        <span class="material-symbols-outlined text-[26px]">restaurant_menu</span>
                    </div>
                    <div>
                        <span class="inline-block text-[10px] font-bold uppercase tracking-[0.14em] text-primary-fixed/90 mb-0.5">Danh mục &amp; Thực đơn</span>
                        <h1 class="font-display font-extrabold text-xl sm:text-2xl tracking-tight">Quản Lý Thực Đơn</h1>
                        <p class="text-xs sm:text-sm text-white/80 mt-0.5">Thêm món mới, cập nhật giá bán, hình ảnh và bật/tắt trạng thái còn món theo thời gian thực.</p>
                    </div>
                </div>

                <asp:LinkButton ID="Btn_MoModalThem" runat="server" OnClick="Btn_MoModalThem_Click" CausesValidation="false"
                    CssClass="inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl bg-white text-primary hover:bg-primary-soft font-bold text-xs sm:text-sm shadow-md transition-all active:scale-[0.98] shrink-0">
                    <span class="material-symbols-outlined text-[19px]">add_circle</span>
                    <span>Thêm món mới</span>
                </asp:LinkButton>
            </div>
        </section>

        <!-- ===== THỐNG KÊ NHANH ===== -->
        <section class="grid grid-cols-1 sm:grid-cols-3 gap-4">
            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Tổng món trên Menu</div>
                    <div class="font-display text-3xl font-extrabold text-on-surface mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_TongMon" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-on-surface-variant mt-1">Đang hiển thị trên hệ thống</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-primary-soft text-primary ring-1 ring-primary/10 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">lunch_dining</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Đang còn món</div>
                    <div class="font-display text-3xl font-extrabold text-emerald-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_ConMon" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-emerald-700/80 mt-1">Sẵn sàng phục vụ khách</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-emerald-50 text-emerald-600 ring-1 ring-emerald-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">check_circle</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Tạm hết món</div>
                    <div class="font-display text-3xl font-extrabold text-rose-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_HetMon" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-rose-600/80 mt-1">Tạm khóa đặt hàng trên QR</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-rose-50 text-rose-600 ring-1 ring-rose-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">remove_shopping_cart</span>
                </span>
            </div>
        </section>

        <!-- ===== THÔNG BÁO ===== -->
        <asp:Panel ID="Pnl_ThongBao" runat="server" Visible="false" CssClass="rounded-2xl px-4 py-3.5 text-sm font-semibold shadow-sm flex items-center justify-between gap-3">
            <div class="flex items-center gap-2.5">
                <span class="material-symbols-outlined text-[20px]">
                    <asp:Literal ID="Lit_ThongBaoIcon" runat="server" Text="check_circle" />
                </span>
                <asp:Literal ID="Lit_ThongBao" runat="server" />
            </div>
            <asp:LinkButton ID="Btn_DongThongBao" runat="server" OnClick="Btn_DongThongBao_Click" CausesValidation="false"
                CssClass="p-1 rounded-lg hover:bg-black/5 transition-colors">
                <span class="material-symbols-outlined text-[18px]">close</span>
            </asp:LinkButton>
        </asp:Panel>

        <!-- ===== BỘ LỌC & BẢNG MÓN ĂN ===== -->
        <section class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
            <!-- Thanh bộ lọc -->
            <div class="p-5 border-b border-outline-variant/60 bg-gradient-to-b from-surface-container-low/70 to-white">
                <div class="grid grid-cols-1 md:grid-cols-12 gap-3.5 items-end">
                    <div class="md:col-span-5">
                        <label for="<%= Txt_TimKiem.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Tìm kiếm món ăn
                        </label>
                        <div class="relative">
                            <span class="material-symbols-outlined text-[19px] text-on-surface-variant/70 absolute left-3.5 top-1/2 -translate-y-1/2">search</span>
                            <asp:TextBox ID="Txt_TimKiem" runat="server" MaxLength="150"
                                placeholder="Nhập tên món ăn cần tìm..."
                                CssClass="w-full pl-10 pr-3.5 py-2.5 bg-white border border-outline-variant rounded-xl text-sm text-on-surface placeholder:text-on-surface-variant/50 focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                        </div>
                    </div>

                    <div class="md:col-span-3">
                        <label for="<%= Ddl_LocDanhMuc.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Danh mục
                        </label>
                        <asp:DropDownList ID="Ddl_LocDanhMuc" runat="server" AutoPostBack="true"
                            OnSelectedIndexChanged="BoLoc_Changed"
                            CssClass="w-full px-3.5 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                    </div>

                    <div class="md:col-span-2">
                        <label for="<%= Ddl_LocTrangThai.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Trạng thái
                        </label>
                        <asp:DropDownList ID="Ddl_LocTrangThai" runat="server" AutoPostBack="true"
                            OnSelectedIndexChanged="BoLoc_Changed"
                            CssClass="w-full px-3.5 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                            <asp:ListItem Value="" Text="Tất cả" />
                            <asp:ListItem Value="0" Text="Còn món" />
                            <asp:ListItem Value="1" Text="Hết món" />
                        </asp:DropDownList>
                    </div>

                    <div class="md:col-span-2 flex items-center gap-2">
                        <asp:LinkButton ID="Btn_TimKiem" runat="server" OnClick="Btn_TimKiem_Click" CausesValidation="false"
                            CssClass="flex-1 inline-flex items-center justify-center gap-1.5 px-3.5 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold shadow-sm transition-all">
                            <span class="material-symbols-outlined text-[16px]">filter_list</span>
                            <span>Lọc</span>
                        </asp:LinkButton>

                        <asp:LinkButton ID="Btn_DatLaiLoc" runat="server" OnClick="Btn_DatLaiLoc_Click" CausesValidation="false"
                            ToolTip="Đặt lại bộ lọc"
                            CssClass="inline-flex items-center justify-center p-2.5 rounded-xl border border-outline-variant bg-white hover:bg-surface-container-low text-on-surface-variant hover:text-primary transition-all">
                            <span class="material-symbols-outlined text-[18px]">restart_alt</span>
                        </asp:LinkButton>
                    </div>
                </div>
            </div>

            <!-- Tiêu đề bảng -->
            <div class="px-6 py-4 flex items-center justify-between border-b border-outline-variant/40">
                <div class="flex items-center gap-2">
                    <span class="w-2 h-2 rounded-full bg-primary-container"></span>
                    <h2 class="font-display font-bold text-sm text-on-surface">Danh sách món ăn</h2>
                </div>
                <span class="px-3 py-1 rounded-full bg-surface-container-low text-on-surface-variant text-xs font-semibold">
                    Hiển thị <strong class="text-primary"><asp:Literal ID="Lit_KetQuaLoc" runat="server" Text="0" /></strong> món
                </span>
            </div>

            <!-- Bảng dữ liệu -->
            <div class="overflow-x-auto">
                <asp:GridView ID="Gv_MonAn" runat="server" DataKeyNames="MaMon" AutoGenerateColumns="False"
                    OnRowCommand="Gv_MonAn_RowCommand"
                    CssClass="min-w-full text-left text-sm"
                    GridLines="None" ShowHeaderWhenEmpty="true"
                    EmptyDataText="Không tìm thấy món ăn nào phù hợp với điều kiện lọc.">
                    <HeaderStyle CssClass="bg-surface-container-low/90 text-on-surface-variant border-b border-outline-variant/60" />
                    <RowStyle CssClass="group hover:bg-primary-soft/35 transition-colors border-b border-outline-variant/40 last:border-b-0" />
                    <EmptyDataRowStyle CssClass="py-14 text-center text-sm text-on-surface-variant" />

                    <Columns>
                        <asp:TemplateField HeaderText="STT">
                            <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-14" />
                            <ItemStyle CssClass="py-4 px-5 text-center text-xs font-semibold text-on-surface-variant tabular-nums" />
                            <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Món ăn">
                            <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider" />
                            <ItemStyle CssClass="py-3.5 px-4" />
                            <ItemTemplate>
                                <div class="flex items-center gap-3.5">
                                    <div class="w-14 h-14 rounded-xl overflow-hidden bg-surface-container-low ring-1 ring-black/5 shadow-sm shrink-0">
                                        <img src='<%# LayDuongDanAnh(Eval("HinhAnh")) %>'
                                             alt='<%#: Eval("TenMon") %>'
                                             class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" />
                                    </div>
                                    <div class="flex flex-col gap-0.5 min-w-0">
                                        <div class="flex items-center gap-2 flex-wrap">
                                            <span class="font-semibold text-on-surface text-[14px] group-hover:text-primary transition-colors"><%#: Eval("TenMon") %></span>
                                            <asp:PlaceHolder runat="server" Visible='<%# Eval("MaTopping") != DBNull.Value %>'>
                                                <span class="px-2 py-0.5 rounded-full text-[10px] font-bold uppercase tracking-wide bg-amber-50 text-amber-700 ring-1 ring-amber-200">Topping</span>
                                            </asp:PlaceHolder>
                                        </div>
                                        <span class="text-[11px] font-medium text-on-surface-variant/80">Mã món #<%# Eval("MaMon") %></span>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Danh mục">
                            <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider w-48" />
                            <ItemStyle CssClass="py-4 px-4" />
                            <ItemTemplate>
                                <span class="inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-semibold bg-primary-soft text-primary ring-1 ring-primary/15">
                                    <%#: Eval("TenDanhMuc") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Giá bán">
                            <HeaderStyle CssClass="py-3.5 px-4 text-right text-[11px] font-bold uppercase tracking-wider w-36" />
                            <ItemStyle CssClass="py-4 px-4 text-right font-display font-bold text-[15px] text-primary whitespace-nowrap tabular-nums" />
                            <ItemTemplate><%# string.Format(System.Globalization.CultureInfo.GetCultureInfo("vi-VN"), "{0:N0} đ", Eval("Gia")) %></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Trạng thái">
                            <HeaderStyle CssClass="py-3.5 px-4 text-center text-[11px] font-bold uppercase tracking-wider w-36" />
                            <ItemStyle CssClass="py-4 px-4 text-center whitespace-nowrap" />
                            <ItemTemplate>
                                <asp:LinkButton ID="Btn_DoiTrangThai" runat="server"
                                    CommandName="DoiTrangThai" CommandArgument='<%# Eval("MaMon") %>'
                                    CausesValidation="false"
                                    ToolTip="Nhấn để chuyển nhanh trạng thái Còn món / Hết món"
                                    CssClass='<%# Convert.ToBoolean(Eval("HetMon"))
                                        ? "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-rose-50 text-rose-700 ring-1 ring-rose-200 hover:bg-rose-100 transition-all"
                                        : "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200 hover:bg-emerald-100 transition-all" %>'>
                                    <span class='<%# Convert.ToBoolean(Eval("HetMon")) ? "w-1.5 h-1.5 rounded-full bg-rose-500" : "w-1.5 h-1.5 rounded-full bg-emerald-500" %>'></span>
                                    <span><%# Convert.ToBoolean(Eval("HetMon")) ? "Hết món" : "Còn món" %></span>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Thao tác">
                            <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-44" />
                            <ItemStyle CssClass="py-4 px-5 text-center whitespace-nowrap" />
                            <ItemTemplate>
                                <div class="inline-flex items-center justify-center gap-1.5">
                                    <asp:LinkButton ID="Btn_Sua" runat="server"
                                        CommandName="SuaMon" CommandArgument='<%# Eval("MaMon") %>'
                                        CausesValidation="false"
                                        CssClass="inline-flex items-center gap-1 px-3 py-1.5 text-xs font-semibold rounded-lg bg-sky-50 text-sky-700 ring-1 ring-sky-200/80 hover:bg-sky-600 hover:text-white transition-all">
                                        <span class="material-symbols-outlined text-[15px]">edit</span>
                                        <span>Sửa</span>
                                    </asp:LinkButton>

                                    <asp:LinkButton ID="Btn_Xoa" runat="server"
                                        CommandName="XoaMon" CommandArgument='<%# Eval("MaMon") %>'
                                        CausesValidation="false"
                                        OnClientClick="return confirm('Bạn có chắc chắn muốn xóa món ăn này khỏi thực đơn? (Dữ liệu lịch sử đơn hàng vẫn được bảo toàn)');"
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

    </div>

    <!-- ===== MODAL THÊM / SỬA MÓN ĂN ===== -->
    <asp:Panel ID="Pnl_ModalMon" runat="server" Visible="false">
        <div onclick="if(event.target === this) document.getElementById('<%= Btn_DongModalTop.ClientID %>').click();"
             class="fixed inset-0 z-50 bg-stone-950/55 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
            <section class="w-full max-w-2xl bg-white rounded-3xl shadow-2xl border border-outline-variant/60 overflow-hidden my-auto">
                <div class="bg-gradient-to-r from-primary to-primary-container px-6 py-5 flex items-center justify-between text-white">
                    <div class="flex items-center gap-3.5">
                        <div class="w-10 h-10 rounded-xl bg-white/15 border border-white/20 flex items-center justify-center">
                            <span class="material-symbols-outlined text-[22px]">restaurant_menu</span>
                        </div>
                        <div>
                            <h3 class="font-display font-bold text-base tracking-tight">
                                <asp:Literal ID="Lit_TieuDeModal" runat="server" Text="Thêm Món Ăn Mới" />
                            </h3>
                            <p class="text-xs text-white/80">Điền thông tin món ăn bên dưới và nhấn lưu để cập nhật thực đơn</p>
                        </div>
                    </div>
                    <asp:LinkButton ID="Btn_DongModalTop" runat="server" OnClick="Btn_DongModal_Click" CausesValidation="false"
                        CssClass="w-9 h-9 rounded-xl bg-white/15 hover:bg-white/25 text-white flex items-center justify-center transition-colors">
                        <span class="material-symbols-outlined text-[20px]">close</span>
                    </asp:LinkButton>
                </div>

                <div class="p-6 flex flex-col gap-5">
                    <asp:HiddenField ID="Hf_MaMon" runat="server" />
                    <asp:HiddenField ID="Hf_HinhAnhCu" runat="server" />

                    <asp:Panel ID="Pnl_ModalError" runat="server" Visible="false"
                        CssClass="p-3.5 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-xs font-semibold flex items-center gap-2.5">
                        <span class="material-symbols-outlined text-[19px] shrink-0">error</span>
                        <asp:Literal ID="Lit_ModalError" runat="server" />
                    </asp:Panel>

                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                        <div class="md:col-span-2">
                            <label for="<%= Txt_TenMon.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                Tên món ăn <span class="text-error">*</span>
                            </label>
                            <asp:TextBox ID="Txt_TenMon" runat="server" MaxLength="150"
                                placeholder="VD: Bún đậu mắm tôm đặc biệt, Chả cốm chiên..."
                                CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                        </div>

                        <div>
                            <label for="<%= Ddl_DanhMuc.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                Danh mục <span class="text-error">*</span>
                            </label>
                            <asp:DropDownList ID="Ddl_DanhMuc" runat="server"
                                CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                        </div>

                        <div>
                            <label for="<%= Txt_Gia.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                Giá bán (VNĐ) <span class="text-error">*</span>
                            </label>
                            <asp:TextBox ID="Txt_Gia" runat="server" TextMode="Number" min="1" step="1000"
                                placeholder="VD: 35000"
                                CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                        </div>

                        <div>
                            <label for="<%= Ddl_TrangThai.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                Trạng thái món <span class="text-error">*</span>
                            </label>
                            <asp:DropDownList ID="Ddl_TrangThai" runat="server"
                                CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                                <asp:ListItem Value="0" Text="Còn món" />
                                <asp:ListItem Value="1" Text="Hết món" />
                            </asp:DropDownList>
                        </div>

                        <div>
                            <label for="<%= Fu_HinhAnh.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                Ảnh món ăn (Upload)
                            </label>
                            <asp:FileUpload ID="Fu_HinhAnh" runat="server" accept=".jpg,.jpeg,.png,.webp,.gif"
                                CssClass="w-full px-3 py-2 bg-surface-container-low border border-dashed border-outline-variant rounded-xl text-xs text-on-surface file:mr-3 file:py-1.5 file:px-3 file:rounded-lg file:border-0 file:text-xs file:font-semibold file:bg-primary-soft file:text-primary hover:file:bg-primary-container hover:file:text-white transition-all" />
                            <p class="mt-1.5 text-[11px] text-on-surface-variant">Hỗ trợ JPG, PNG, WEBP, GIF (tối đa 5MB). Để trống nếu giữ ảnh cũ.</p>
                        </div>
                    </div>

                    <!-- Xem trước ảnh hiện tại (khi đang sửa) -->
                    <asp:Panel ID="Pnl_AnhHienTai" runat="server" Visible="false"
                        CssClass="p-3.5 rounded-2xl bg-surface-container-low border border-outline-variant/60 flex items-center gap-4">
                        <asp:Image ID="Img_AnhHienTai" runat="server"
                            CssClass="w-16 h-16 rounded-xl object-cover bg-white ring-1 ring-black/5 shadow-sm shrink-0" />
                        <div class="min-w-0">
                            <div class="text-xs font-bold text-on-surface">Ảnh hiện tại của món</div>
                            <div class="text-xs text-on-surface-variant truncate mt-0.5">
                                <asp:Literal ID="Lit_TenAnhHienTai" runat="server" />
                            </div>
                        </div>
                    </asp:Panel>

                    <div class="pt-4 border-t border-outline-variant/50 flex flex-wrap items-center justify-end gap-2.5">
                        <asp:LinkButton ID="Btn_HuyModal" runat="server" OnClick="Btn_DongModal_Click" CausesValidation="false"
                            CssClass="inline-flex items-center gap-1.5 px-5 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface font-semibold text-sm transition-colors">
                            <span>Hủy</span>
                        </asp:LinkButton>

                        <asp:LinkButton ID="Btn_LuuMon" runat="server" OnClick="Btn_LuuMon_Click"
                            CssClass="inline-flex items-center gap-2 px-6 py-2.5 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white font-semibold text-sm shadow-md shadow-primary/20 transition-all active:scale-[0.98]">
                            <span class="material-symbols-outlined text-[18px]">save</span>
                            <asp:Literal ID="Lit_NutLuu" runat="server" Text="Thêm món ăn" />
                        </asp:LinkButton>
                    </div>
                </div>
            </section>
        </div>
    </asp:Panel>

    <script>
        (function () {
            var searchBox = document.getElementById('<%= Txt_TimKiem.ClientID %>');
            if (searchBox) {
                searchBox.addEventListener('keydown', function (e) {
                    if (e.key === 'Enter') {
                        e.preventDefault();
                        document.getElementById('<%= Btn_TimKiem.ClientID %>').click();
                    }
                });
            }
        })();
    </script>
</asp:Content>

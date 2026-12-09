<%@ Page Title="Quản Lý Danh Mục" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyDanhMuc.aspx.cs" Inherits="BunDauQR.Admin.QuanLyDanhMuc" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="ContentBreadcrumb" ContentPlaceHolderID="BreadcrumbContent" runat="server">
    Quản lý danh mục &amp; món ăn
</asp:Content>

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActionsContent" runat="server">
    <a href="#danh-sach-mon-an"
       class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface border border-outline-variant/70 text-xs font-semibold transition-all">
        <span class="material-symbols-outlined text-[16px] text-primary">restaurant_menu</span>
        <span class="hidden sm:inline">Danh sách món</span>
    </a>
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:UpdatePanel ID="Up_QuanLyDanhMuc" runat="server" UpdateMode="Conditional">
        <Triggers>
            <asp:PostBackTrigger ControlID="Btn_ThemMon" />
            <asp:PostBackTrigger ControlID="Btn_CapNhatMon" />
        </Triggers>
        <ContentTemplate>
            <div class="max-w-7xl mx-auto flex flex-col gap-6">

                <!-- ===== HERO BANNER ===== -->
                <section class="relative overflow-hidden rounded-2xl bg-gradient-to-r from-primary via-[#75001d] to-primary-container px-6 py-6 sm:px-8 text-white shadow-card">
                    <div class="absolute -right-12 -top-12 w-56 h-56 rounded-full bg-white/10 blur-2xl pointer-events-none"></div>
                    <div class="absolute right-32 -bottom-16 w-44 h-44 rounded-full bg-amber-300/15 blur-2xl pointer-events-none"></div>

                    <div class="relative flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                        <div class="flex items-start sm:items-center gap-4">
                            <div class="w-12 h-12 rounded-2xl bg-white/15 backdrop-blur-sm border border-white/20 flex items-center justify-center shrink-0">
                                <span class="material-symbols-outlined text-[26px]">category</span>
                            </div>
                            <div>
                                <span class="inline-block text-[10px] font-bold uppercase tracking-[0.14em] text-primary-fixed/90 mb-0.5">Phân nhóm thực đơn</span>
                                <h1 class="font-display font-extrabold text-xl sm:text-2xl tracking-tight">Quản Lý Danh Mục Thực Đơn</h1>
                                <p class="text-xs sm:text-sm text-white/80 mt-0.5">Tổ chức danh mục món ăn rõ ràng hoặc nhấn "+ Món" tại từng dòng để bổ sung món nhanh.</p>
                            </div>
                        </div>

                        <asp:LinkButton ID="Btn_MoFormThemMon" runat="server" OnClick="Btn_MoFormThemMon_Click"
                            CssClass="inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl bg-white text-primary hover:bg-primary-soft font-bold text-xs sm:text-sm shadow-md transition-all active:scale-[0.98] shrink-0">
                            <span class="material-symbols-outlined text-[19px]">add_circle</span>
                            <span>Thêm món mới</span>
                        </asp:LinkButton>
                    </div>
                </section>

                <!-- ===== PHẦN 1: QUẢN LÝ DANH MỤC ===== -->
                <section class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
                    <div class="px-6 py-4 border-b border-outline-variant/50 bg-gradient-to-b from-surface-container-low/70 to-white flex items-center justify-between gap-3">
                        <div class="flex items-center gap-2.5">
                            <span class="w-8 h-8 rounded-xl bg-primary-soft text-primary flex items-center justify-center">
                                <span class="material-symbols-outlined text-[18px]">edit_square</span>
                            </span>
                            <div>
                                <h2 class="font-display font-bold text-sm text-on-surface">1. Thêm / Chỉnh sửa danh mục</h2>
                                <p class="text-[11px] text-on-surface-variant">Nhập tên danh mục mới hoặc chọn Sửa từ bảng bên dưới</p>
                            </div>
                        </div>
                        <span class="px-3 py-1 rounded-full bg-surface-container-low text-on-surface-variant text-xs font-semibold">
                            Tổng: <strong class="text-primary"><asp:Literal ID="Lit_TongDM" runat="server" Text="0"></asp:Literal></strong> danh mục
                        </span>
                    </div>

                    <div class="p-6 border-b border-outline-variant/50">
                        <div class="grid grid-cols-1 md:grid-cols-12 gap-4 items-end">
                            <div class="md:col-span-4">
                                <label class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">Mã danh mục (Tự động)</label>
                                <asp:TextBox ID="Txt_MaDanhMuc" runat="server" Enabled="false"
                                    CssClass="w-full px-4 py-2.5 bg-surface-container-low border border-outline-variant rounded-xl text-sm font-semibold text-on-surface-variant"
                                    placeholder="Tự động tăng (IDENTITY)..."></asp:TextBox>
                            </div>

                            <div class="md:col-span-8">
                                <label class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                    Tên danh mục <span class="text-error">*</span>
                                </label>
                                <asp:TextBox ID="Txt_TenDanhMuc" runat="server" MaxLength="100"
                                    CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                                    placeholder="VD: Chả thêm, Combo Gia Đình, Nước giải khát..."></asp:TextBox>
                            </div>
                        </div>

                        <div class="mt-5 flex flex-wrap items-center justify-end gap-2.5">
                            <asp:LinkButton ID="Btn_LamMoi" runat="server" OnClick="Btn_LamMoi_Click"
                                CssClass="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface font-semibold text-sm transition-all">
                                <span class="material-symbols-outlined text-[18px]">refresh</span>
                                <span>Làm mới</span>
                            </asp:LinkButton>

                            <asp:LinkButton ID="Btn_ThemDanhMuc" runat="server" OnClick="Btn_ThemDanhMuc_Click"
                                CssClass="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white font-semibold text-sm shadow-md shadow-primary/20 transition-all active:scale-[0.98]">
                                <span class="material-symbols-outlined text-[18px]">add</span>
                                <span>Thêm danh mục</span>
                            </asp:LinkButton>

                            <asp:LinkButton ID="Btn_CapNhat" runat="server" OnClick="Btn_CapNhat_Click" Visible="false"
                                CssClass="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white font-semibold text-sm shadow-md transition-all active:scale-[0.98]">
                                <span class="material-symbols-outlined text-[18px]">save</span>
                                <span>Lưu cập nhật danh mục</span>
                            </asp:LinkButton>
                        </div>
                    </div>

                    <div class="overflow-x-auto">
                        <asp:GridView ID="Gv_DanhSachDanhMuc" runat="server" DataKeyNames="MaDanhMuc" AutoGenerateColumns="False"
                            OnRowCommand="Gv_DanhSachDanhMuc_RowCommand"
                            CssClass="min-w-full text-left text-sm"
                            GridLines="None" ShowHeaderWhenEmpty="true" EmptyDataText="Chưa có danh mục nào trong cơ sở dữ liệu.">
                            <HeaderStyle CssClass="bg-surface-container-low/90 text-on-surface-variant border-b border-outline-variant/60" />
                            <RowStyle CssClass="group hover:bg-primary-soft/35 transition-colors border-b border-outline-variant/40 last:border-b-0" />
                            <EmptyDataRowStyle CssClass="py-12 text-center text-sm text-on-surface-variant" />

                            <Columns>
                                <asp:TemplateField HeaderText="STT">
                                    <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-16" />
                                    <ItemStyle CssClass="py-4 px-5 text-center text-xs font-semibold text-on-surface-variant tabular-nums" />
                                    <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Mã DM">
                                    <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider w-28" />
                                    <ItemStyle CssClass="py-4 px-4 whitespace-nowrap" />
                                    <ItemTemplate>
                                        <span class="inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-bold bg-primary-soft text-primary ring-1 ring-primary/15">
                                            DM<%# Eval("MaDanhMuc") %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Tên danh mục">
                                    <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider" />
                                    <ItemStyle CssClass="py-4 px-4 font-semibold text-on-surface group-hover:text-primary transition-colors" />
                                    <ItemTemplate>
                                        <asp:Label ID="LblTenDM" runat="server" Text='<%# Eval("TenDanhMuc") %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Số món hiện có">
                                    <HeaderStyle CssClass="py-3.5 px-4 text-center text-[11px] font-bold uppercase tracking-wider w-36" />
                                    <ItemStyle CssClass="py-4 px-4 text-center" />
                                    <ItemTemplate>
                                        <span class="inline-flex items-center px-3 py-1 rounded-full text-xs font-semibold bg-surface-container-low text-on-surface-variant ring-1 ring-outline-variant/60 tabular-nums">
                                            <%# Eval("SoMon") %> món
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Thao tác">
                                    <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-60" />
                                    <ItemStyle CssClass="py-4 px-5 text-center whitespace-nowrap" />
                                    <ItemTemplate>
                                        <div class="inline-flex items-center justify-center gap-1.5">
                                            <asp:LinkButton ID="Btn_ChonThemMon" runat="server" CommandName="ThemMonVaoDM" CommandArgument='<%# Eval("MaDanhMuc") %>'
                                                CssClass="inline-flex items-center gap-1 px-3 py-1.5 text-xs font-semibold rounded-lg bg-primary-soft text-primary ring-1 ring-primary/15 hover:bg-primary-container hover:text-white transition-all">
                                                <span class="material-symbols-outlined text-[15px]">add_circle</span>
                                                <span>+ Món</span>
                                            </asp:LinkButton>

                                            <asp:LinkButton ID="Btn_Sua" runat="server" CommandName="Sua" CommandArgument='<%# Container.DataItemIndex %>'
                                                CssClass="inline-flex items-center gap-1 px-3 py-1.5 text-xs font-semibold rounded-lg bg-sky-50 text-sky-700 ring-1 ring-sky-200/80 hover:bg-sky-600 hover:text-white transition-all">
                                                <span class="material-symbols-outlined text-[15px]">edit</span>
                                                <span>Sửa</span>
                                            </asp:LinkButton>

                                            <asp:LinkButton ID="Btn_Xoa" runat="server" CommandName="Xoa" CommandArgument='<%# Eval("MaDanhMuc") %>'
                                                OnClientClick="return confirm('Bạn có chắc chắn muốn xóa danh mục này?');"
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

                <!-- ===== PHẦN 2: DANH SÁCH MÓN ĂN THEO DANH MỤC ===== -->
                <section id="danh-sach-mon-an" class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
                    <div class="px-6 py-4 border-b border-outline-variant/50 bg-gradient-to-b from-surface-container-low/70 to-white flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                        <div class="flex items-center gap-2.5">
                            <span class="w-8 h-8 rounded-xl bg-primary-soft text-primary flex items-center justify-center">
                                <span class="material-symbols-outlined text-[18px]">restaurant_menu</span>
                            </span>
                            <div>
                                <h2 class="font-display font-bold text-sm text-on-surface">
                                    2. Danh sách món ăn (<asp:Literal ID="Lit_TongMon" runat="server" Text="0"></asp:Literal> món)
                                </h2>
                                <p class="text-[11px] text-on-surface-variant">Xem và chỉnh sửa nhanh món ăn theo từng danh mục</p>
                            </div>
                        </div>

                        <div class="flex flex-wrap items-center gap-2.5">
                            <span class="text-xs font-semibold text-on-surface-variant">Lọc danh mục:</span>
                            <asp:DropDownList ID="Ddl_LocDanhMuc" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Ddl_LocDanhMuc_SelectedIndexChanged"
                                CssClass="px-3.5 py-2 bg-white border border-outline-variant rounded-xl text-xs font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="overflow-x-auto">
                        <asp:GridView ID="Gv_DanhSachMonAn" runat="server" DataKeyNames="MaMon" AutoGenerateColumns="False"
                            OnRowCommand="Gv_DanhSachMonAn_RowCommand"
                            CssClass="min-w-full text-left text-sm"
                            GridLines="None" ShowHeaderWhenEmpty="true" EmptyDataText="Danh mục này chưa có món ăn nào.">
                            <HeaderStyle CssClass="bg-surface-container-low/90 text-on-surface-variant border-b border-outline-variant/60" />
                            <RowStyle CssClass="group hover:bg-primary-soft/35 transition-colors border-b border-outline-variant/40 last:border-b-0" />
                            <EmptyDataRowStyle CssClass="py-12 text-center text-sm text-on-surface-variant" />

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
                                            <div class="w-12 h-12 rounded-xl overflow-hidden bg-surface-container-low ring-1 ring-black/5 shadow-sm shrink-0">
                                                <img src='<%# Eval("HinhAnh") == DBNull.Value || string.IsNullOrEmpty(Eval("HinhAnh").ToString()) ? "" : (Eval("HinhAnh").ToString().StartsWith("~/") || Eval("HinhAnh").ToString().StartsWith("/") || Eval("HinhAnh").ToString().StartsWith("http") ? ResolveUrl(Eval("HinhAnh").ToString()) : ResolveUrl("~/Images/MonAn/" + Eval("HinhAnh").ToString())) %>'
                                                     alt="" class="w-full h-full object-cover"
                                                     onerror="this.style.visibility='hidden'" />
                                            </div>
                                            <div class="flex flex-col">
                                                <span class="font-semibold text-on-surface group-hover:text-primary transition-colors"><%#: Eval("TenMon") %></span>
                                                <span class="text-[11px] font-medium text-on-surface-variant/80">Mã món #<%# Eval("MaMon") %></span>
                                            </div>
                                        </div>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Danh mục">
                                    <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider w-44" />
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
                                    <ItemTemplate><%# string.Format("{0:N0} đ", Eval("Gia")) %></ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Trạng thái">
                                    <HeaderStyle CssClass="py-3.5 px-4 text-center text-[11px] font-bold uppercase tracking-wider w-32" />
                                    <ItemStyle CssClass="py-4 px-4 text-center whitespace-nowrap" />
                                    <ItemTemplate>
                                        <span class='<%# Convert.ToBoolean(Eval("HetMon"))
                                            ? "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-rose-50 text-rose-700 ring-1 ring-rose-200"
                                            : "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200" %>'>
                                            <span class='<%# Convert.ToBoolean(Eval("HetMon")) ? "w-1.5 h-1.5 rounded-full bg-rose-500" : "w-1.5 h-1.5 rounded-full bg-emerald-500" %>'></span>
                                            <span><%# Convert.ToBoolean(Eval("HetMon")) ? "Tạm hết" : "Đang bán" %></span>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Thao tác">
                                    <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-44" />
                                    <ItemStyle CssClass="py-4 px-5 text-center whitespace-nowrap" />
                                    <ItemTemplate>
                                        <div class="inline-flex items-center justify-center gap-1.5">
                                            <asp:LinkButton ID="Btn_SuaMon" runat="server" CommandName="SuaMon" CommandArgument='<%# Eval("MaMon") %>'
                                                CssClass="inline-flex items-center gap-1 px-3 py-1.5 text-xs font-semibold rounded-lg bg-sky-50 text-sky-700 ring-1 ring-sky-200/80 hover:bg-sky-600 hover:text-white transition-all">
                                                <span class="material-symbols-outlined text-[15px]">edit</span>
                                                <span>Sửa</span>
                                            </asp:LinkButton>

                                            <asp:LinkButton ID="Btn_XoaMon" runat="server" CommandName="XoaMon" CommandArgument='<%# Eval("MaMon") %>'
                                                OnClientClick="return confirm('Bạn có chắc chắn muốn xóa món ăn này khỏi thực đơn?');"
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

            <!-- ===== MODAL THÊM / SỬA MÓN ===== -->
            <asp:Panel ID="Pnl_ModalMon" runat="server" Visible="false">
                <div onclick="if(event.target === this) document.getElementById('<%= Btn_DongModalTop.ClientID %>').click();"
                     class="fixed inset-0 z-50 bg-stone-950/55 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
                    <section class="w-full max-w-3xl bg-white rounded-3xl shadow-2xl border border-outline-variant/60 overflow-hidden my-auto">
                        <div class="bg-gradient-to-r from-primary to-primary-container px-6 py-5 flex items-center justify-between text-white">
                            <div class="flex items-center gap-3.5">
                                <div class="w-10 h-10 rounded-xl bg-white/15 border border-white/20 flex items-center justify-center">
                                    <span class="material-symbols-outlined text-[22px]">restaurant_menu</span>
                                </div>
                                <div>
                                    <h3 class="font-display font-bold text-base tracking-tight">
                                        <asp:Literal ID="Lit_TieuDeModalMon" runat="server" Text="Thêm Món Ăn Vào Danh Mục"></asp:Literal>
                                    </h3>
                                    <p class="text-xs text-white/80">Nhập thông tin món ăn và nhấn lưu để cập nhật thực đơn</p>
                                </div>
                            </div>
                            <asp:LinkButton ID="Btn_DongModalTop" runat="server" OnClick="Btn_DongModalMon_Click" CausesValidation="false"
                                CssClass="w-9 h-9 rounded-xl bg-white/15 hover:bg-white/25 text-white flex items-center justify-center transition-colors">
                                <span class="material-symbols-outlined text-[20px]">close</span>
                            </asp:LinkButton>
                        </div>

                        <div class="p-6">
                            <asp:HiddenField ID="Hf_MaMon" runat="server" />
                            <asp:HiddenField ID="Hf_HinhAnhCu" runat="server" />
                            <asp:CheckBox ID="Chk_HetMon" runat="server" Visible="false" />

                            <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                                <div>
                                    <label class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                        Thuộc danh mục <span class="text-error">*</span>
                                    </label>
                                    <asp:DropDownList ID="Ddl_DanhMucMon" runat="server"
                                        CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                                    </asp:DropDownList>
                                </div>

                                <div>
                                    <label class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                        Tên món ăn <span class="text-error">*</span>
                                    </label>
                                    <asp:TextBox ID="Txt_TenMon" runat="server" MaxLength="150"
                                        CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                                        placeholder="VD: Chả cốm chiên giòn, Chả ốc..."></asp:TextBox>
                                </div>

                                <div>
                                    <label class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                        Giá bán (VNĐ) <span class="text-error">*</span>
                                    </label>
                                    <asp:TextBox ID="Txt_GiaMon" runat="server" TextMode="Number"
                                        CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-semibold text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                                        placeholder="VD: 25000"></asp:TextBox>
                                </div>

                                <div>
                                    <label class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                        Ảnh món ăn (Tùy chọn)
                                    </label>
                                    <asp:FileUpload ID="Fu_HinhAnhMon" runat="server" accept="image/*"
                                        CssClass="w-full px-3 py-2 bg-surface-container-low border border-dashed border-outline-variant rounded-xl text-xs text-on-surface file:mr-2 file:py-1 file:px-2.5 file:rounded-lg file:border-0 file:text-xs file:font-semibold file:bg-primary-soft file:text-primary" />
                                </div>

                                <div class="md:col-span-2">
                                    <label class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                                        URL ảnh ngoài (Nếu không tải file)
                                    </label>
                                    <asp:TextBox ID="Txt_UrlHinhAnh" runat="server" MaxLength="255"
                                        CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all"
                                        placeholder="https://... hoặc ~/Images/..."></asp:TextBox>
                                </div>
                            </div>

                            <div class="mt-6 pt-4 border-t border-outline-variant/50 flex flex-wrap items-center justify-end gap-2.5">
                                <asp:LinkButton ID="Btn_LamMoiMon" runat="server" OnClick="Btn_LamMoiMon_Click"
                                    CssClass="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl border border-outline-variant bg-white hover:bg-surface-container-low text-on-surface font-semibold text-sm transition-all">
                                    <span class="material-symbols-outlined text-[18px]">refresh</span>
                                    <span>Làm mới</span>
                                </asp:LinkButton>

                                <asp:LinkButton ID="Btn_DongModalBottom" runat="server" OnClick="Btn_DongModalMon_Click" CausesValidation="false"
                                    CssClass="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface font-semibold text-sm transition-all">
                                    <span>Hủy / Đóng</span>
                                </asp:LinkButton>

                                <asp:LinkButton ID="Btn_ThemMon" runat="server" OnClick="Btn_ThemMon_Click"
                                    CssClass="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white font-semibold text-sm shadow-md shadow-primary/20 transition-all">
                                    <span class="material-symbols-outlined text-[18px]">add</span>
                                    <span>Thêm món ăn</span>
                                </asp:LinkButton>

                                <asp:LinkButton ID="Btn_CapNhatMon" runat="server" OnClick="Btn_CapNhatMon_Click" Visible="false"
                                    CssClass="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white font-semibold text-sm shadow-md transition-all">
                                    <span class="material-symbols-outlined text-[18px]">save</span>
                                    <span>Lưu cập nhật món</span>
                                </asp:LinkButton>
                            </div>
                        </div>
                    </section>
                </div>
            </asp:Panel>
        </ContentTemplate>
    </asp:UpdatePanel>
</asp:Content>

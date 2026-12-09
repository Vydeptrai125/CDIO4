<%@ Page Title="Quản Lý Bàn & Mã QR" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyBan.aspx.cs" Inherits="BunDauQR.Admin.QuanLyBan" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <style>
        @media print {
            body * {
                visibility: hidden !important;
            }
            #printStandeeModal,
            #printStandeeModal * {
                visibility: visible !important;
            }
            #printStandeeModal {
                position: fixed !important;
                inset: 0 !important;
                background: #ffffff !important;
                padding: 0 !important;
                display: flex !important;
                align-items: center !important;
                justify-content: center !important;
                z-index: 9999 !important;
            }
            #printStandeeCard {
                box-shadow: none !important;
                border: 2px solid #5c0016 !important;
                max-width: 380px !important;
                width: 100% !important;
            }
            .no-print {
                display: none !important;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="ContentBreadcrumb" ContentPlaceHolderID="BreadcrumbContent" runat="server">
    Quản lý bàn &amp; mã QR
</asp:Content>

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActionsContent" runat="server">
    <asp:LinkButton ID="Btn_ThemBanHeader" runat="server" OnClick="Btn_MoModalThem_Click" CausesValidation="false"
        CssClass="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white text-xs font-semibold shadow-sm shadow-primary/20 transition-all active:scale-[0.98]">
        <span class="material-symbols-outlined text-[16px]">add</span>
        <span>Thêm bàn mới</span>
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
                        <span class="material-symbols-outlined text-[26px]">qr_code_2</span>
                    </div>
                    <div>
                        <span class="inline-block text-[10px] font-bold uppercase tracking-[0.14em] text-primary-fixed/90 mb-0.5">Sơ đồ quán &amp; QR Order</span>
                        <h1 class="font-display font-extrabold text-xl sm:text-2xl tracking-tight">Quản Lý Bàn &amp; Mã QR</h1>
                        <p class="text-xs sm:text-sm text-white/80 mt-0.5">Theo dõi bàn trống/đang dùng, tạo mã QR gọi món tự động, tải ảnh PNG và in standee đặt tại bàn.</p>
                    </div>
                </div>

                <asp:LinkButton ID="Btn_MoModalThem" runat="server" OnClick="Btn_MoModalThem_Click" CausesValidation="false"
                    CssClass="inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl bg-white text-primary hover:bg-primary-soft font-bold text-xs sm:text-sm shadow-md transition-all active:scale-[0.98] shrink-0">
                    <span class="material-symbols-outlined text-[19px]">add_circle</span>
                    <span>Thêm bàn mới</span>
                </asp:LinkButton>
            </div>
        </section>

        <!-- ===== THỐNG KÊ NHANH ===== -->
        <section class="grid grid-cols-1 sm:grid-cols-3 gap-4">
            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Tổng số bàn</div>
                    <div class="font-display text-3xl font-extrabold text-on-surface mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_TongBan" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-on-surface-variant mt-1">Bàn đang hoạt động trong quán</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-primary-soft text-primary ring-1 ring-primary/10 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">table_restaurant</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Bàn trống</div>
                    <div class="font-display text-3xl font-extrabold text-emerald-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_BanTrong" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-emerald-700/80 mt-1">Sẵn sàng đón khách mới</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-emerald-50 text-emerald-600 ring-1 ring-emerald-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">event_available</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Đang sử dụng</div>
                    <div class="font-display text-3xl font-extrabold text-rose-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_DangDung" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-rose-600/80 mt-1">Đang có khách ngồi phục vụ</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-rose-50 text-rose-600 ring-1 ring-rose-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">groups</span>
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

        <!-- ===== BỘ LỌC & LƯỚI THẺ BÀN ===== -->
        <section class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
            <!-- Thanh tìm kiếm & bộ lọc -->
            <div class="p-5 border-b border-outline-variant/60 bg-gradient-to-b from-surface-container-low/70 to-white">
                <div class="grid grid-cols-1 md:grid-cols-12 gap-3.5 items-end">
                    <div class="md:col-span-7">
                        <label for="<%= Txt_TimKiem.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Tìm kiếm theo tên bàn hoặc khu vực
                        </label>
                        <div class="relative">
                            <span class="material-symbols-outlined text-[19px] text-on-surface-variant/70 absolute left-3.5 top-1/2 -translate-y-1/2">search</span>
                            <asp:TextBox ID="Txt_TimKiem" runat="server" MaxLength="100"
                                placeholder="VD: Bàn 01, Tầng 1, Máy lạnh..."
                                CssClass="w-full pl-10 pr-3.5 py-2.5 bg-white border border-outline-variant rounded-xl text-sm text-on-surface placeholder:text-on-surface-variant/50 focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                        </div>
                    </div>

                    <div class="md:col-span-3">
                        <label for="<%= Ddl_LocTrangThai.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Trạng thái bàn
                        </label>
                        <asp:DropDownList ID="Ddl_LocTrangThai" runat="server" AutoPostBack="true"
                            OnSelectedIndexChanged="BoLoc_Changed"
                            CssClass="w-full px-3.5 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                            <asp:ListItem Value="" Text="Tất cả trạng thái" />
                            <asp:ListItem Value="Trong" Text="Bàn trống" />
                            <asp:ListItem Value="DangDung" Text="Đang sử dụng" />
                        </asp:DropDownList>
                    </div>

                    <div class="md:col-span-2 flex items-center gap-2">
                        <asp:LinkButton ID="Btn_TimKiem" runat="server" OnClick="Btn_TimKiem_Click" CausesValidation="false"
                            CssClass="flex-1 inline-flex items-center justify-center gap-1.5 px-3.5 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-white text-xs font-semibold shadow-sm transition-all">
                            <span class="material-symbols-outlined text-[16px]">search</span>
                            <span>Tìm</span>
                        </asp:LinkButton>

                        <asp:LinkButton ID="Btn_DatLaiLoc" runat="server" OnClick="Btn_DatLaiLoc_Click" CausesValidation="false"
                            ToolTip="Đặt lại bộ lọc"
                            CssClass="inline-flex items-center justify-center p-2.5 rounded-xl border border-outline-variant bg-white hover:bg-surface-container-low text-on-surface-variant hover:text-primary transition-all">
                            <span class="material-symbols-outlined text-[18px]">restart_alt</span>
                        </asp:LinkButton>
                    </div>
                </div>
            </div>

            <!-- Danh sách lưới thẻ -->
            <div class="p-6">
                <div class="flex items-center justify-between mb-5">
                    <div class="flex items-center gap-2">
                        <span class="w-2 h-2 rounded-full bg-primary-container"></span>
                        <h2 class="font-display font-bold text-sm text-on-surface">Danh sách bàn &amp; mã QR</h2>
                    </div>
                    <span class="px-3 py-1 rounded-full bg-surface-container-low text-on-surface-variant text-xs font-semibold">
                        Hiển thị <strong class="text-primary"><asp:Literal ID="Lit_KetQuaLoc" runat="server" Text="0" /></strong> bàn
                    </span>
                </div>

                <asp:Panel ID="Pnl_Empty" runat="server" Visible="false"
                    CssClass="py-16 rounded-2xl border border-dashed border-outline-variant bg-surface-container-low/40 flex flex-col items-center justify-center text-center px-4">
                    <div class="w-14 h-14 rounded-2xl bg-white shadow-sm flex items-center justify-center text-on-surface-variant/50 mb-3">
                        <span class="material-symbols-outlined text-[32px]">table_restaurant</span>
                    </div>
                    <p class="text-sm font-bold text-on-surface">Chưa tìm thấy bàn nào phù hợp</p>
                    <p class="text-xs text-on-surface-variant mt-1">Thử thay đổi từ khóa tìm kiếm hoặc nhấn "Thêm bàn mới" để tạo bàn và sinh mã QR.</p>
                </asp:Panel>

                <div class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
                    <asp:Repeater ID="Rpt_Ban" runat="server" OnItemCommand="Rpt_Ban_ItemCommand">
                        <ItemTemplate>
                            <article class="group flex flex-col justify-between bg-white rounded-2xl border border-outline-variant/70 shadow-card hover:shadow-card-hover hover:-translate-y-0.5 transition-all duration-200 overflow-hidden">
                                <!-- Thanh màu nhấn trạng thái trên cùng -->
                                <div class='<%# Convert.ToString(Eval("TrangThai")) == "DangDung"
                                    ? "h-1.5 w-full bg-gradient-to-r from-rose-500 to-red-600"
                                    : "h-1.5 w-full bg-gradient-to-r from-emerald-400 to-emerald-600" %>'></div>

                                <!-- Đầu thẻ: Tên bàn + Khu vực + Badge trạng thái -->
                                <div class="px-5 pt-4 pb-3.5 border-b border-outline-variant/40 flex items-start justify-between gap-3">
                                    <div class="flex items-center gap-3 min-w-0">
                                        <span class="w-10 h-10 rounded-xl bg-primary-soft text-primary ring-1 ring-primary/10 flex items-center justify-center shrink-0">
                                            <span class="material-symbols-outlined text-[20px]">table_bar</span>
                                        </span>
                                        <div class="min-w-0">
                                            <h3 class="font-display font-bold text-base text-on-surface truncate group-hover:text-primary transition-colors"><%#: Eval("TenBan") %></h3>
                                            <p class="text-xs text-on-surface-variant truncate flex items-center gap-1 mt-0.5">
                                                <span class="material-symbols-outlined text-[14px] text-primary/70">location_on</span>
                                                <span><%#: Eval("KhuVuc") %></span>
                                            </p>
                                        </div>
                                    </div>

                                    <span class='<%# Convert.ToString(Eval("TrangThai")) == "DangDung"
                                        ? "inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-bold bg-rose-50 text-rose-700 ring-1 ring-rose-200 shrink-0"
                                        : "inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-bold bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200 shrink-0" %>'>
                                        <span class='<%# Convert.ToString(Eval("TrangThai")) == "DangDung"
                                            ? "w-1.5 h-1.5 rounded-full bg-rose-500 animate-pulse"
                                            : "w-1.5 h-1.5 rounded-full bg-emerald-500" %>'></span>
                                        <span><%# Convert.ToString(Eval("TrangThai")) == "DangDung" ? "Đang sử dụng" : "Bàn trống" %></span>
                                    </span>
                                </div>

                                <!-- Giữa thẻ: Khung mã QR & Nút tiện ích -->
                                <div class="p-5 flex flex-col items-center text-center gap-3.5">
                                    <div class="p-3.5 rounded-2xl bg-surface-container-low/80 border border-outline-variant/60 w-full flex flex-col items-center">
                                        <div class="p-2.5 rounded-xl bg-white shadow-sm ring-1 ring-black/5">
                                            <img src='<%# LayUrlAnhQR(Eval("MaQR"), 200) %>'
                                                 alt='<%#: "Mã QR " + Eval("TenBan") %>'
                                                 width="176" height="176"
                                                 class="w-44 h-44 object-contain rounded" />
                                        </div>

                                        <div class="mt-2.5 w-full px-2">
                                            <div class="text-[10px] font-mono text-on-surface-variant/80 truncate" title='<%#: LayUrlMenuKhach(Eval("MaQR")) %>'>
                                                <%# Eval("MaQR") %>
                                            </div>
                                            <a href='<%# LayUrlMenuKhach(Eval("MaQR")) %>' target="_blank"
                                               class="mt-1.5 inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-white text-primary hover:bg-primary-soft ring-1 ring-primary/15 text-[11px] font-semibold transition-colors">
                                                <span class="material-symbols-outlined text-[14px]">open_in_new</span>
                                                <span>Mở thử trang gọi món</span>
                                            </a>
                                        </div>
                                    </div>

                                    <!-- Nút tiện ích QR -->
                                    <div class="w-full grid grid-cols-2 gap-2.5">
                                        <button type="button"
                                                data-tenban='<%#: Eval("TenBan") %>'
                                                data-menuurl='<%#: LayUrlMenuKhach(Eval("MaQR")) %>'
                                                data-qrdownload='<%#: LayUrlAnhQR(Eval("MaQR"), 400) %>'
                                                onclick="taiMaQR(this)"
                                                class="inline-flex items-center justify-center gap-1.5 px-3 py-2.5 rounded-xl bg-primary-soft text-primary ring-1 ring-primary/15 hover:bg-primary-container hover:text-white text-xs font-semibold transition-all">
                                            <span class="material-symbols-outlined text-[16px]">download</span>
                                            <span>Tải mã QR</span>
                                        </button>

                                        <button type="button"
                                                data-tenban='<%#: Eval("TenBan") %>'
                                                data-khuvuc='<%#: Eval("KhuVuc") %>'
                                                data-menuurl='<%#: LayUrlMenuKhach(Eval("MaQR")) %>'
                                                data-qrimg='<%#: LayUrlAnhQR(Eval("MaQR"), 320) %>'
                                                onclick="moXemTruocInQR(this)"
                                                class="inline-flex items-center justify-center gap-1.5 px-3 py-2.5 rounded-xl bg-surface-container-low text-on-surface ring-1 ring-outline-variant/70 hover:bg-surface-container text-xs font-semibold transition-all">
                                            <span class="material-symbols-outlined text-[16px]">print</span>
                                            <span>In mã QR</span>
                                        </button>
                                    </div>
                                </div>

                                <!-- Cuối thẻ: Mã bàn + Sửa & Xóa -->
                                <div class="px-5 py-3 bg-surface-container-low/50 border-t border-outline-variant/40 flex items-center justify-between gap-2">
                                    <span class="text-[11px] font-semibold text-on-surface-variant">Mã bàn #<%# Eval("MaBan") %></span>

                                    <div class="inline-flex items-center gap-1.5">
                                        <asp:LinkButton ID="Btn_SuaBan" runat="server"
                                            CommandName="SuaBan" CommandArgument='<%# Eval("MaBan") %>'
                                            CausesValidation="false"
                                            CssClass="inline-flex items-center gap-1 px-2.5 py-1.5 text-xs font-semibold rounded-lg bg-sky-50 text-sky-700 ring-1 ring-sky-200/80 hover:bg-sky-600 hover:text-white transition-all">
                                            <span class="material-symbols-outlined text-[15px]">edit</span>
                                            <span>Sửa</span>
                                        </asp:LinkButton>

                                        <asp:LinkButton ID="Btn_XoaBan" runat="server"
                                            CommandName="XoaBan" CommandArgument='<%# Eval("MaBan") %>'
                                            CausesValidation="false"
                                            OnClientClick='<%# LayConfirmXoa(Eval("TrangThai"), Eval("TenBan")) %>'
                                            CssClass="inline-flex items-center gap-1 px-2.5 py-1.5 text-xs font-semibold rounded-lg bg-rose-50 text-rose-700 ring-1 ring-rose-200/80 hover:bg-rose-600 hover:text-white transition-all">
                                            <span class="material-symbols-outlined text-[15px]">delete</span>
                                            <span>Xóa</span>
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </article>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </section>

    </div>

    <!-- ===== MODAL THÊM / SỬA BÀN ===== -->
    <asp:Panel ID="Pnl_ModalBan" runat="server" Visible="false">
        <div onclick="if(event.target === this) document.getElementById('<%= Btn_DongModalTop.ClientID %>').click();"
             class="fixed inset-0 z-50 bg-stone-950/55 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
            <section class="w-full max-w-lg bg-white rounded-3xl shadow-2xl border border-outline-variant/60 overflow-hidden my-auto">
                <div class="bg-gradient-to-r from-primary to-primary-container px-6 py-5 flex items-center justify-between text-white">
                    <div class="flex items-center gap-3.5">
                        <div class="w-10 h-10 rounded-xl bg-white/15 border border-white/20 flex items-center justify-center">
                            <span class="material-symbols-outlined text-[22px]">table_restaurant</span>
                        </div>
                        <div>
                            <h3 class="font-display font-bold text-base tracking-tight">
                                <asp:Literal ID="Lit_TieuDeModal" runat="server" Text="Thêm Bàn Mới" />
                            </h3>
                            <p class="text-xs text-white/80">Mã QR (GUID) được SQL tự động sinh và giữ cố định cho từng bàn</p>
                        </div>
                    </div>
                    <asp:LinkButton ID="Btn_DongModalTop" runat="server" OnClick="Btn_DongModal_Click" CausesValidation="false"
                        CssClass="w-9 h-9 rounded-xl bg-white/15 hover:bg-white/25 text-white flex items-center justify-center transition-colors">
                        <span class="material-symbols-outlined text-[20px]">close</span>
                    </asp:LinkButton>
                </div>

                <div class="p-6 flex flex-col gap-4">
                    <asp:HiddenField ID="Hf_MaBan" runat="server" />

                    <asp:Panel ID="Pnl_ModalError" runat="server" Visible="false"
                        CssClass="p-3.5 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-xs font-semibold flex items-center gap-2.5">
                        <span class="material-symbols-outlined text-[19px] shrink-0">error</span>
                        <asp:Literal ID="Lit_ModalError" runat="server" />
                    </asp:Panel>

                    <div>
                        <label for="<%= Txt_TenBan.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Tên bàn <span class="text-error">*</span>
                        </label>
                        <asp:TextBox ID="Txt_TenBan" runat="server" MaxLength="50"
                            placeholder="VD: Bàn 03, Bàn 10, VIP 01..."
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                    </div>

                    <div>
                        <label for="<%= Txt_KhuVuc.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Khu vực <span class="text-error">*</span>
                        </label>
                        <asp:TextBox ID="Txt_KhuVuc" runat="server" MaxLength="50"
                            placeholder="VD: Tầng 1 - Trong nhà, Tầng 2 - Máy lạnh, Sân vườn..."
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                    </div>

                    <asp:Panel ID="Pnl_MaQRReadonly" runat="server" Visible="false">
                        <label class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Mã QR (Tự động sinh - không chỉnh sửa)
                        </label>
                        <asp:TextBox ID="Txt_MaQR" runat="server" ReadOnly="true" Enabled="false"
                            CssClass="w-full px-4 py-2.5 bg-surface-container-low border border-outline-variant rounded-xl text-xs font-mono text-on-surface-variant" />
                    </asp:Panel>

                    <div class="pt-4 border-t border-outline-variant/50 flex items-center justify-end gap-2.5">
                        <asp:LinkButton ID="Btn_HuyModal" runat="server" OnClick="Btn_DongModal_Click" CausesValidation="false"
                            CssClass="inline-flex items-center gap-1.5 px-5 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface font-semibold text-sm transition-colors">
                            <span>Hủy</span>
                        </asp:LinkButton>

                        <asp:LinkButton ID="Btn_LuuBan" runat="server" OnClick="Btn_LuuBan_Click"
                            CssClass="inline-flex items-center gap-2 px-6 py-2.5 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white font-semibold text-sm shadow-md shadow-primary/20 transition-all active:scale-[0.98]">
                            <span class="material-symbols-outlined text-[18px]">save</span>
                            <asp:Literal ID="Lit_NutLuu" runat="server" Text="Thêm bàn mới" />
                        </asp:LinkButton>
                    </div>
                </div>
            </section>
        </div>
    </asp:Panel>

    <!-- ===== MODAL XEM TRƯỚC & IN STANDEE MÃ QR ===== -->
    <div id="printStandeeModal" onclick="if(event.target === this) dongXemTruocInQR();"
         class="fixed inset-0 z-50 hidden items-center justify-center bg-stone-950/60 backdrop-blur-sm p-4 overflow-y-auto">
        <div class="w-full max-w-md flex flex-col items-center gap-4 my-auto">
            <!-- Mẫu standee in -->
            <div id="printStandeeCard" class="w-full bg-white rounded-3xl shadow-2xl border-2 border-primary overflow-hidden text-center">
                <div class="bg-gradient-to-r from-primary via-[#75001d] to-primary-container px-6 py-6 text-white">
                    <div class="inline-flex items-center justify-center w-12 h-12 rounded-2xl bg-white/15 border border-white/20 mb-2.5">
                        <span class="material-symbols-outlined text-[26px]">restaurant</span>
                    </div>
                    <h3 class="font-display font-extrabold text-xl tracking-wide uppercase">BÚN ĐẬU GIA LAI</h3>
                    <p class="text-xs text-primary-fixed mt-0.5">Đậm vị truyền thống • Gọi món nhanh tại bàn</p>
                </div>

                <div class="px-6 py-6 flex flex-col items-center">
                    <span class="px-3.5 py-1 rounded-full bg-primary-soft text-primary ring-1 ring-primary/15 text-[11px] font-bold uppercase tracking-wider">
                        Quét mã để xem Menu &amp; đặt món
                    </span>

                    <div id="printTenBan" class="font-display font-extrabold text-3xl text-primary mt-3"></div>
                    <div id="printKhuVuc" class="text-sm font-medium text-on-surface-variant mt-0.5"></div>

                    <div class="my-5 p-3.5 rounded-2xl border-2 border-dashed border-primary/35 bg-surface-container-low/80">
                        <img id="printQrImg" src="" alt="Mã QR bàn" class="w-56 h-56 object-contain mx-auto bg-white p-1.5 rounded-xl shadow-sm" />
                    </div>

                    <p class="text-xs text-on-surface-variant leading-relaxed">
                        Mở Camera điện thoại hoặc Zalo, quét mã QR phía trên để chọn món trực tiếp mà không cần chờ nhân viên.
                    </p>
                    <p id="printMenuUrl" class="mt-2 text-[10px] font-mono text-on-surface-variant/75 break-all"></p>
                </div>

                <div class="bg-surface-container-low px-6 py-3.5 border-t border-outline-variant/50 text-xs font-bold text-primary">
                    Chúc quý khách ngon miệng!
                </div>
            </div>

            <!-- Thanh nút thao tác (ẩn khi in) -->
            <div class="no-print w-full flex items-center justify-center gap-3">
                <button type="button" onclick="dongXemTruocInQR()"
                        class="flex-1 py-2.5 px-4 rounded-xl bg-white text-on-surface hover:bg-surface-container-low font-semibold text-sm shadow transition-colors">
                    Đóng
                </button>
                <button type="button" onclick="window.print()"
                        class="flex-1 py-2.5 px-4 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white font-semibold text-sm shadow-md inline-flex items-center justify-center gap-2 transition-all">
                    <span class="material-symbols-outlined text-[18px]">print</span>
                    <span>In standee QR</span>
                </button>
            </div>
        </div>
    </div>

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

            document.addEventListener('keydown', function (e) {
                if (e.key === 'Escape') {
                    dongXemTruocInQR();
                }
            });
        })();

        function taoTenFileAnToan(tenBan) {
            var s = (tenBan || 'Ban').normalize('NFD').replace(/[\u0300-\u036f]/g, '')
                .replace(/đ/g, 'd').replace(/Đ/g, 'D')
                .replace(/[^a-zA-Z0-9]+/g, '_').replace(/^_+|_+$/g, '');
            return 'QR_' + (s || 'Ban') + '.png';
        }

        function taiMaQR(btn) {
            var tenBan = btn.getAttribute('data-tenban') || 'Ban';
            var qrUrl = btn.getAttribute('data-qrdownload');
            var fileName = taoTenFileAnToan(tenBan);

            if (!qrUrl) return;

            fetch(qrUrl, { mode: 'cors' })
                .then(function (resp) {
                    if (!resp.ok) throw new Error('HTTP ' + resp.status);
                    return resp.blob();
                })
                .then(function (blob) {
                    var blobUrl = URL.createObjectURL(blob);
                    var a = document.createElement('a');
                    a.href = blobUrl;
                    a.download = fileName;
                    document.body.appendChild(a);
                    a.click();
                    document.body.removeChild(a);
                    setTimeout(function () { URL.revokeObjectURL(blobUrl); }, 1000);
                })
                .catch(function () {
                    window.open(qrUrl, '_blank');
                });
        }

        function moXemTruocInQR(btn) {
            var modal = document.getElementById('printStandeeModal');
            if (!modal) return;

            document.getElementById('printTenBan').textContent = btn.getAttribute('data-tenban') || '';
            document.getElementById('printKhuVuc').textContent = btn.getAttribute('data-khuvuc') || '';
            document.getElementById('printQrImg').src = btn.getAttribute('data-qrimg') || '';
            document.getElementById('printMenuUrl').textContent = btn.getAttribute('data-menuurl') || '';

            modal.classList.remove('hidden');
            modal.classList.add('flex');
        }

        function dongXemTruocInQR() {
            var modal = document.getElementById('printStandeeModal');
            if (!modal) return;
            modal.classList.add('hidden');
            modal.classList.remove('flex');
        }
    </script>
</asp:Content>

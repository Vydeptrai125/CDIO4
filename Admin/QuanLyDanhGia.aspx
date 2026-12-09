<%@ Page Title="Quản Lý Đánh Giá" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyDanhGia.aspx.cs" Inherits="BunDauQR.Admin.QuanLyDanhGia" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <style>
        .star-filled {
            font-variation-settings: 'FILL' 1, 'wght' 500, 'GRAD' 0, 'opsz' 20;
        }
    </style>
</asp:Content>

<asp:Content ID="ContentBreadcrumb" ContentPlaceHolderID="BreadcrumbContent" runat="server">
    Quản lý đánh giá
</asp:Content>

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActionsContent" runat="server">
    <a href='<%= ResolveUrl("~/KH/DanhGia.aspx") %>' target="_blank"
       class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface border border-outline-variant/70 text-xs font-semibold transition-all">
        <span class="material-symbols-outlined text-[16px] text-amber-500 star-filled">star</span>
        <span class="hidden sm:inline">Trang đánh giá KH</span>
    </a>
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
                        <span class="material-symbols-outlined text-[26px]">rate_review</span>
                    </div>
                    <div>
                        <span class="inline-block text-[10px] font-bold uppercase tracking-[0.14em] text-primary-fixed/90 mb-0.5">Kiểm duyệt &amp; Chất lượng dịch vụ</span>
                        <h1 class="font-display font-extrabold text-xl sm:text-2xl tracking-tight">Quản Lý Đánh Giá Khách Hàng</h1>
                        <p class="text-xs sm:text-sm text-white/80 mt-0.5">Xem, lọc theo số sao/trạng thái, phản hồi khách hàng, ẩn/hiện hoặc xóa đánh giá.</p>
                    </div>
                </div>
            </div>
        </section>

        <!-- ===== THỐNG KÊ NHANH ===== -->
        <section class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Tổng đánh giá</div>
                    <div class="font-display text-3xl font-extrabold text-on-surface mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_TongDanhGia" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-on-surface-variant mt-1">Tất cả lượt khách gửi</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-primary-soft text-primary ring-1 ring-primary/10 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">forum</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Điểm trung bình</div>
                    <div class="font-display text-3xl font-extrabold text-amber-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_DiemTB" runat="server" Text="0,0" />
                    </div>
                    <div class="text-[11px] text-amber-700/80 mt-1">Trên thang 5 sao (đang hiện)</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-amber-50 text-amber-500 ring-1 ring-amber-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px] star-filled">star</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Đang hiển thị</div>
                    <div class="font-display text-3xl font-extrabold text-emerald-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_DangHienThi" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-emerald-700/80 mt-1">Hiển thị công khai cho khách</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-emerald-50 text-emerald-600 ring-1 ring-emerald-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">visibility</span>
                </span>
            </div>

            <div class="bg-white rounded-2xl p-5 shadow-card border border-outline-variant/60 hover:shadow-card-hover hover:-translate-y-0.5 transition-all flex items-center justify-between gap-4">
                <div>
                    <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Đang ẩn</div>
                    <div class="font-display text-3xl font-extrabold text-rose-600 mt-1.5 tabular-nums">
                        <asp:Literal ID="Lit_DangAn" runat="server" Text="0" />
                    </div>
                    <div class="text-[11px] text-rose-600/80 mt-1">Đã ẩn khỏi trang khách</div>
                </div>
                <span class="w-12 h-12 rounded-2xl bg-rose-50 text-rose-600 ring-1 ring-rose-200 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[24px]">visibility_off</span>
                </span>
            </div>
        </section>

        <!-- ===== BỘ LỌC & DANH SÁCH ĐÁNH GIÁ ===== -->
        <section class="bg-white rounded-2xl shadow-card border border-outline-variant/60 overflow-hidden">
            <!-- Bộ lọc -->
            <div class="p-5 border-b border-outline-variant/60 bg-gradient-to-b from-surface-container-low/70 to-white">
                <div class="grid grid-cols-1 md:grid-cols-12 gap-3.5 items-end">
                    <div class="md:col-span-5">
                        <label for="<%= Txt_TimKiem.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Tìm kiếm theo tên khách, nội dung, bàn hoặc mã đơn
                        </label>
                        <div class="relative">
                            <span class="material-symbols-outlined text-[19px] text-on-surface-variant/70 absolute left-3.5 top-1/2 -translate-y-1/2">search</span>
                            <asp:TextBox ID="Txt_TimKiem" runat="server" MaxLength="150"
                                placeholder="VD: Nguyễn Văn A, ngon, Bàn 08, #1..."
                                CssClass="w-full pl-10 pr-3.5 py-2.5 bg-white border border-outline-variant rounded-xl text-sm text-on-surface placeholder:text-on-surface-variant/50 focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all" />
                        </div>
                    </div>

                    <div class="md:col-span-3">
                        <label for="<%= Ddl_LocSao.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Mức sao
                        </label>
                        <asp:DropDownList ID="Ddl_LocSao" runat="server" AutoPostBack="true" OnSelectedIndexChanged="BoLoc_Changed"
                            CssClass="w-full px-3.5 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                            <asp:ListItem Value="" Text="Tất cả mức sao" />
                            <asp:ListItem Value="5" Text="5 sao" />
                            <asp:ListItem Value="4" Text="4 sao" />
                            <asp:ListItem Value="3" Text="3 sao" />
                            <asp:ListItem Value="2" Text="2 sao" />
                            <asp:ListItem Value="1" Text="1 sao" />
                            <asp:ListItem Value="0" Text="Chỉ bình luận (không sao)" />
                        </asp:DropDownList>
                    </div>

                    <div class="md:col-span-2">
                        <label for="<%= Ddl_LocTrangThai.ClientID %>" class="block text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Trạng thái
                        </label>
                        <asp:DropDownList ID="Ddl_LocTrangThai" runat="server" AutoPostBack="true" OnSelectedIndexChanged="BoLoc_Changed"
                            CssClass="w-full px-3.5 py-2.5 bg-white border border-outline-variant rounded-xl text-sm font-medium text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary transition-all">
                            <asp:ListItem Value="" Text="Tất cả" />
                            <asp:ListItem Value="HienThi" Text="Đang hiển thị" />
                            <asp:ListItem Value="An" Text="Đang ẩn" />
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
                    <h2 class="font-display font-bold text-sm text-on-surface">Danh sách đánh giá</h2>
                </div>
                <span class="px-3 py-1 rounded-full bg-surface-container-low text-on-surface-variant text-xs font-semibold">
                    Tìm thấy <strong class="text-primary"><asp:Literal ID="Lit_KetQuaLoc" runat="server" Text="0" /></strong> đánh giá
                </span>
            </div>

            <!-- Bảng dữ liệu -->
            <div class="overflow-x-auto">
                <asp:GridView ID="Gv_DanhGia" runat="server" DataKeyNames="MaDanhGia" AutoGenerateColumns="False"
                    OnRowCommand="Gv_DanhGia_RowCommand"
                    CssClass="min-w-full text-left text-sm"
                    GridLines="None" ShowHeaderWhenEmpty="true"
                    EmptyDataText="Không tìm thấy đánh giá nào phù hợp với điều kiện lọc.">
                    <HeaderStyle CssClass="bg-surface-container-low/90 text-on-surface-variant border-b border-outline-variant/60" />
                    <RowStyle CssClass="group hover:bg-primary-soft/35 transition-colors border-b border-outline-variant/40 last:border-b-0" />
                    <EmptyDataRowStyle CssClass="py-14 text-center text-sm text-on-surface-variant" />

                    <Columns>
                        <asp:TemplateField HeaderText="Khách hàng / Bàn">
                            <HeaderStyle CssClass="py-3.5 px-5 text-[11px] font-bold uppercase tracking-wider w-52" />
                            <ItemStyle CssClass="py-4 px-5 align-top whitespace-nowrap" />
                            <ItemTemplate>
                                <div class="flex flex-col gap-0.5">
                                    <span class="font-bold text-on-surface"><%#: Eval("TenKhachHang") == DBNull.Value || string.IsNullOrWhiteSpace(Convert.ToString(Eval("TenKhachHang"))) ? "Khách hàng" : Convert.ToString(Eval("TenKhachHang")) %></span>
                                    <span class="text-xs font-semibold text-primary"><%#: Eval("TenBan") %> • Đơn #<%# Eval("MaDonHang") %></span>
                                    <span class="text-[11px] text-on-surface-variant/80 tabular-nums"><%# string.Format("{0:dd/MM/yyyy HH:mm}", Eval("ThoiGian")) %></span>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Đánh giá">
                            <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider w-36" />
                            <ItemStyle CssClass="py-4 px-4 align-top whitespace-nowrap" />
                            <ItemTemplate>
                                <%# RenderSaoHtml(Eval("SoSao")) %>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Nội dung &amp; Phản hồi">
                            <HeaderStyle CssClass="py-3.5 px-4 text-[11px] font-bold uppercase tracking-wider" />
                            <ItemStyle CssClass="py-4 px-4 align-top" />
                            <ItemTemplate>
                                <div class="flex flex-col gap-2 max-w-xl">
                                    <p class="text-on-surface leading-relaxed break-words">
                                        <%# Eval("NoiDung") == DBNull.Value || string.IsNullOrWhiteSpace(Eval("NoiDung").ToString())
                                            ? "<span class='italic text-on-surface-variant/70'>(Khách chỉ chấm sao, không để lại bình luận)</span>"
                                            : Server.HtmlEncode(Eval("NoiDung").ToString()) %>
                                    </p>
                                    <asp:PlaceHolder runat="server" Visible='<%# Eval("PhanHoi") != DBNull.Value && !string.IsNullOrWhiteSpace(Eval("PhanHoi").ToString()) %>'>
                                        <div class="p-2.5 rounded-xl bg-primary-soft/70 border border-primary/15 text-xs">
                                            <div class="font-bold text-primary flex items-center gap-1 mb-0.5">
                                                <span class="material-symbols-outlined text-[14px]">reply</span>
                                                <span>Phản hồi của quán (<%#: Eval("TenAdminPhanHoi") %>):</span>
                                            </div>
                                            <p class="text-on-surface-variant break-words"><%#: Eval("PhanHoi") %></p>
                                        </div>
                                    </asp:PlaceHolder>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Trạng thái">
                            <HeaderStyle CssClass="py-3.5 px-4 text-center text-[11px] font-bold uppercase tracking-wider w-36" />
                            <ItemStyle CssClass="py-4 px-4 align-top text-center whitespace-nowrap" />
                            <ItemTemplate>
                                <span class='<%# Convert.ToString(Eval("TrangThai")) == "HienThi"
                                    ? "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200"
                                    : "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-rose-50 text-rose-700 ring-1 ring-rose-200" %>'>
                                    <span class='<%# Convert.ToString(Eval("TrangThai")) == "HienThi" ? "w-1.5 h-1.5 rounded-full bg-emerald-500" : "w-1.5 h-1.5 rounded-full bg-rose-500" %>'></span>
                                    <span><%# Convert.ToString(Eval("TrangThai")) == "HienThi" ? "Hiển thị" : "Đang ẩn" %></span>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Thao tác">
                            <HeaderStyle CssClass="py-3.5 px-5 text-center text-[11px] font-bold uppercase tracking-wider w-64" />
                            <ItemStyle CssClass="py-4 px-5 align-top text-center whitespace-nowrap" />
                            <ItemTemplate>
                                <div class="inline-flex items-center justify-center gap-1.5">
                                    <asp:LinkButton ID="Btn_ChiTiet" runat="server"
                                        CommandName="XemChiTiet" CommandArgument='<%# Eval("MaDanhGia") %>'
                                        CausesValidation="false"
                                        CssClass="inline-flex items-center gap-1 px-2.5 py-1.5 text-xs font-semibold rounded-lg bg-sky-50 text-sky-700 ring-1 ring-sky-200/80 hover:bg-sky-600 hover:text-white transition-all">
                                        <span class="material-symbols-outlined text-[15px]">chat</span>
                                        <span>Chi tiết</span>
                                    </asp:LinkButton>

                                    <asp:LinkButton ID="Btn_AnHien" runat="server"
                                        CommandName="AnHien" CommandArgument='<%# Eval("MaDanhGia") %>'
                                        CausesValidation="false"
                                        CssClass='<%# Convert.ToString(Eval("TrangThai")) == "HienThi"
                                            ? "inline-flex items-center gap-1 px-2.5 py-1.5 text-xs font-semibold rounded-lg bg-amber-50 text-amber-800 ring-1 ring-amber-200 hover:bg-amber-600 hover:text-white transition-all"
                                            : "inline-flex items-center gap-1 px-2.5 py-1.5 text-xs font-semibold rounded-lg bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200 hover:bg-emerald-600 hover:text-white transition-all" %>'>
                                        <span class="material-symbols-outlined text-[15px]"><%# Convert.ToString(Eval("TrangThai")) == "HienThi" ? "visibility_off" : "visibility" %></span>
                                        <span><%# Convert.ToString(Eval("TrangThai")) == "HienThi" ? "Ẩn" : "Hiện" %></span>
                                    </asp:LinkButton>

                                    <asp:LinkButton ID="Btn_Xoa" runat="server"
                                        CommandName="XoaDanhGia" CommandArgument='<%# Eval("MaDanhGia") %>'
                                        CausesValidation="false"
                                        OnClientClick="return confirm('Bạn có chắc chắn muốn xóa đánh giá này không?');"
                                        CssClass="inline-flex items-center gap-1 px-2.5 py-1.5 text-xs font-semibold rounded-lg bg-rose-50 text-rose-700 ring-1 ring-rose-200/80 hover:bg-rose-600 hover:text-white transition-all">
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

    <!-- ===== MODAL CHI TIẾT & PHẢN HỒI ĐÁNH GIÁ ===== -->
    <asp:Panel ID="Pnl_ModalChiTiet" runat="server" Visible="false">
        <div onclick="if(event.target === this) document.getElementById('<%= Btn_DongModalTop.ClientID %>').click();"
             class="fixed inset-0 z-50 bg-stone-950/55 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
            <section class="w-full max-w-xl bg-white rounded-3xl shadow-2xl border border-outline-variant/60 overflow-hidden my-auto">
                <div class="bg-gradient-to-r from-primary to-primary-container px-6 py-5 flex items-center justify-between text-white">
                    <div class="flex items-center gap-3">
                        <div class="w-10 h-10 rounded-xl bg-white/15 border border-white/20 flex items-center justify-center">
                            <span class="material-symbols-outlined text-[22px]">rate_review</span>
                        </div>
                        <div>
                            <h3 class="font-display font-bold text-base tracking-tight">
                                Chi Tiết Đánh Giá #<asp:Literal ID="Lit_CtMaDanhGia" runat="server" />
                            </h3>
                            <p class="text-xs text-white/80">Xem đầy đủ nội dung đánh giá và gửi phản hồi từ quán</p>
                        </div>
                    </div>
                    <asp:LinkButton ID="Btn_DongModalTop" runat="server" OnClick="Btn_DongModal_Click" CausesValidation="false"
                        CssClass="w-9 h-9 rounded-xl bg-white/15 hover:bg-white/25 text-white flex items-center justify-center transition-colors">
                        <span class="material-symbols-outlined text-[20px]">close</span>
                    </asp:LinkButton>
                </div>

                <div class="p-6 flex flex-col gap-4">
                    <asp:HiddenField ID="Hf_MaDanhGia" runat="server" />

                    <div class="grid grid-cols-2 gap-3 p-4 rounded-2xl bg-surface-container-low/70 border border-outline-variant/50 text-sm">
                        <div class="col-span-2">
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Tên khách hàng</div>
                            <div class="font-bold text-on-surface mt-0.5"><asp:Literal ID="Lit_CtTenKhach" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Bàn &amp; Khu vực</div>
                            <div class="font-semibold text-on-surface mt-0.5"><asp:Literal ID="Lit_CtBan" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Đơn hàng</div>
                            <div class="font-semibold text-on-surface mt-0.5">#<asp:Literal ID="Lit_CtMaDon" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Thời gian</div>
                            <div class="font-medium text-on-surface mt-0.5 tabular-nums"><asp:Literal ID="Lit_CtThoiGian" runat="server" /></div>
                        </div>
                        <div>
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant">Trạng thái</div>
                            <div class="font-semibold text-primary mt-0.5"><asp:Literal ID="Lit_CtTrangThai" runat="server" /></div>
                        </div>
                        <div class="col-span-2">
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1">Đánh giá sao</div>
                            <div><asp:Literal ID="Lit_CtSao" runat="server" /></div>
                        </div>
                        <div class="col-span-2">
                            <div class="text-[11px] font-bold uppercase tracking-wider text-on-surface-variant mb-1">Nội dung của khách</div>
                            <div class="p-3 rounded-xl bg-white border border-outline-variant/50 text-on-surface leading-relaxed">
                                <asp:Literal ID="Lit_CtNoiDung" runat="server" />
                            </div>
                        </div>
                    </div>

                    <div>
                        <label for="<%= Txt_PhanHoi.ClientID %>" class="block text-xs font-bold uppercase tracking-wider text-on-surface-variant mb-1.5">
                            Phản hồi của quán (hiển thị công khai dưới đánh giá)
                        </label>
                        <asp:TextBox ID="Txt_PhanHoi" runat="server" TextMode="MultiLine" Rows="3" MaxLength="500"
                            placeholder="VD: Cảm ơn quý khách đã ủng hộ Bún Đậu Gia Lai! Rất hân hạnh được phục vụ lại..."
                            CssClass="w-full px-4 py-2.5 bg-white border border-outline-variant rounded-xl text-sm text-on-surface focus:outline-none focus:ring-2 focus:ring-primary/25 focus:border-primary resize-none transition-all" />
                        <p class="mt-1 text-[11px] text-on-surface-variant">Tối đa 500 ký tự. Xóa trắng và lưu nếu muốn gỡ phản hồi.</p>
                    </div>

                    <div class="pt-3 border-t border-outline-variant/50 flex items-center justify-end gap-2.5">
                        <asp:LinkButton ID="Btn_HuyModal" runat="server" OnClick="Btn_DongModal_Click" CausesValidation="false"
                            CssClass="px-5 py-2.5 rounded-xl bg-surface-container-low hover:bg-surface-container text-on-surface font-semibold text-sm transition-colors">
                            Đóng
                        </asp:LinkButton>

                        <asp:LinkButton ID="Btn_LuuPhanHoi" runat="server" OnClick="Btn_LuuPhanHoi_Click"
                            CssClass="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-gradient-to-r from-primary-container to-primary hover:opacity-95 text-white font-semibold text-sm shadow-md shadow-primary/20 transition-all">
                            <span class="material-symbols-outlined text-[18px]">send</span>
                            <span>Lưu phản hồi</span>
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

<%@ Page Title="AI Gợi Ý Món Ăn" Language="C#" MasterPageFile="~/KH/GDC.Master" AutoEventWireup="true" CodeBehind="AI.aspx.cs" Inherits="BunDauQR.KH.AI" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<div class="flex flex-col w-full pb-16">

    <!-- Banner đầu trang -->
    <section class="relative overflow-hidden rounded-2xl bg-surface-container-low p-space-lg mb-space-lg shadow-sm">
        <div class="absolute -right-16 -top-16 w-80 h-80 rounded-full bg-primary-fixed/30 blur-3xl pointer-events-none"></div>
        <div class="absolute right-36 bottom-0 w-64 h-64 rounded-full bg-secondary-fixed/40 blur-2xl pointer-events-none"></div>
        <div class="relative z-10 flex flex-col md:flex-row md:items-center justify-between gap-space-md">
            <div class="max-w-2xl space-y-space-xs">
                <div class="inline-flex items-center gap-1.5 px-space-sm py-0.5 rounded-full bg-secondary-fixed text-on-secondary-fixed font-label-sm text-label-sm uppercase tracking-wider">
                    <span class="material-symbols-outlined text-[14px]">auto_awesome</span>
                    <span><%= BunDauQR.KH.NgonNguKH.T("Hệ Thống Trí Tuệ Ẩm Thực Thông Minh", "Smart Culinary AI System") %></span>
                </div>
                <h1 class="font-headline-lg text-headline-lg text-primary tracking-tight"><%= BunDauQR.KH.NgonNguKH.T("Trợ Lý AI Gợi Ý Món Ăn", "AI Menu Recommender") %></h1>
                <p class="font-body-lg text-body-lg text-on-surface-variant">
                    <%= BunDauQR.KH.NgonNguKH.T("Chọn món đúng khẩu vị, vừa ngân sách và đủ phần cho cả bàn, dựa trên thực đơn đang phục vụ của quán.", "Find dishes matching your taste, budget, and group size from our live menu.") %>
                </p>
            </div>
            <div class="flex items-center gap-space-sm shrink-0 bg-surface-container-lowest/90 px-space-md py-space-sm rounded-xl shadow-sm">
                <div class="w-10 h-10 rounded-full bg-primary-container text-on-primary flex items-center justify-center">
                    <span class="material-symbols-outlined text-[22px]">psychology</span>
                </div>
                <div>
                    <div class="font-title-md text-title-md text-on-surface"><asp:Literal ID="litKhach" runat="server" /></div>
                    <div class="font-label-sm text-label-sm text-tertiary-container flex items-center gap-1">
                        <span class="inline-block w-1.5 h-1.5 rounded-full bg-tertiary-container animate-ping"></span>
                        <%= BunDauQR.KH.NgonNguKH.T("Thuật toán ẩm thực sẵn sàng", "Culinary AI ready") %>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <asp:Panel ID="pnlMsg" runat="server" Visible="false"><asp:Literal ID="litMsg" runat="server" /></asp:Panel>

    <!-- Hai cột: tiêu chí (trái) và kết quả AI (phải) -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-space-lg items-start">

        <!-- ================= CỘT TRÁI: TIÊU CHÍ ================= -->
        <div class="lg:col-span-5 flex flex-col gap-space-md">
            <div class="bg-surface-container-lowest rounded-2xl p-space-lg shadow-sm space-y-space-lg">

                <asp:HiddenField ID="hfDiners" runat="server" Value="2" />
                <asp:HiddenField ID="hfTaste" runat="server" Value="cay" />
                <asp:HiddenField ID="hfBudget" runat="server" Value="100000" />
                <asp:HiddenField ID="hfOpts" runat="server" Value="nomsg,herbs,drink" />

                <!-- 1. Số thực khách -->
                <div>
                    <div class="flex items-center justify-between mb-space-sm">
                        <label class="font-title-md text-title-md text-on-surface flex items-center gap-1.5">
                            <span class="material-symbols-outlined text-primary text-[20px]">groups</span>
                            <%= BunDauQR.KH.NgonNguKH.T("1. Số lượng thực khách", "1. Number of diners") %>
                        </label>
                        <span class="font-label-sm text-label-sm text-on-surface-variant font-medium"><%= BunDauQR.KH.NgonNguKH.T("Bắt buộc", "Required") %></span>
                    </div>
                    <div class="grid grid-cols-2 gap-space-xs" id="group-diners">
                        <button type="button" data-val="1" class="diners-pill py-2.5 px-3 rounded-lg text-left bg-surface-container text-on-surface transition-all flex items-center justify-between hover:bg-surface-variant">
                            <span class="font-label-md text-label-md"><%= BunDauQR.KH.NgonNguKH.T("1 người", "1 person") %></span>
                            <span class="material-symbols-outlined text-[16px] opacity-40">person</span>
                        </button>
                        <button type="button" data-val="2" class="diners-pill py-2.5 px-3 rounded-lg text-left bg-surface-container text-on-surface transition-all flex items-center justify-between hover:bg-surface-variant">
                            <span class="font-label-md text-label-md"><%= BunDauQR.KH.NgonNguKH.T("2 người", "2 people") %></span>
                            <span class="material-symbols-outlined text-[16px] opacity-40">people</span>
                        </button>
                        <button type="button" data-val="3-4" class="diners-pill py-2.5 px-3 rounded-lg text-left bg-surface-container text-on-surface transition-all flex items-center justify-between hover:bg-surface-variant">
                            <span class="font-label-md text-label-md"><%= BunDauQR.KH.NgonNguKH.T("3 - 4 người", "3 - 4 people") %></span>
                            <span class="material-symbols-outlined text-[16px] opacity-40">group</span>
                        </button>
                        <button type="button" data-val="5+" class="diners-pill py-2.5 px-3 rounded-lg text-left bg-surface-container text-on-surface transition-all flex items-center justify-between hover:bg-surface-variant">
                            <span class="font-label-md text-label-md"><%= BunDauQR.KH.NgonNguKH.T("Tiệc 5+ người", "Group 5+") %></span>
                            <span class="material-symbols-outlined text-[16px] opacity-40">celebration</span>
                        </button>
                    </div>
                </div>

                <!-- 2. Khẩu vị -->
                <div>
                    <div class="flex items-center justify-between mb-space-sm">
                        <label class="font-title-md text-title-md text-on-surface flex items-center gap-1.5">
                            <span class="material-symbols-outlined text-primary text-[20px]">restaurant_menu</span>
                            <%= BunDauQR.KH.NgonNguKH.T("2. Khẩu vị mong muốn", "2. Preferred flavor") %>
                        </label>
                        <span class="font-label-sm text-label-sm text-secondary font-medium"><%= BunDauQR.KH.NgonNguKH.T("Hương vị chính", "Main profile") %></span>
                    </div>
                    <div class="grid grid-cols-2 gap-space-xs" id="taste-selector">
                        <div data-val="cay" class="taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1">
                            <div class="flex items-center justify-between">
                                <span class="material-symbols-outlined text-primary-container text-[22px]">local_fire_department</span>
                                <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                            </div>
                            <span class="taste-title font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Đậm đà &amp; Cay", "Rich &amp; Spicy") %></span>
                            <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Nem chua, dồi sụn, mắm tôm, ớt", "Fermented pork, sausage, shrimp paste, chili") %></span>
                        </div>
                        <div data-val="thanh" class="taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1">
                            <div class="flex items-center justify-between">
                                <span class="material-symbols-outlined text-tertiary-container text-[22px]">eco</span>
                                <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                            </div>
                            <span class="taste-title font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Thanh đạm", "Light &amp; Fresh") %></span>
                            <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Ít dầu mỡ, nhiều bún và rau sống", "Less oil, extra vermicelli &amp; herbs") %></span>
                        </div>
                        <div data-val="dam" class="taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1">
                            <div class="flex items-center justify-between">
                                <span class="material-symbols-outlined text-secondary text-[22px]">kebab_dining</span>
                                <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                            </div>
                            <span class="taste-title font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Nhiều đạm", "High Protein") %></span>
                            <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Thịt, chả cốm, chả ram, tràng", "Pork, green rice patty, spring rolls, platters") %></span>
                        </div>
                        <div data-val="chay" class="taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1">
                            <div class="flex items-center justify-between">
                                <span class="material-symbols-outlined text-tertiary-container text-[22px]">spa</span>
                                <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                            </div>
                            <span class="taste-title font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Rau củ / Chay", "Vegetarian") %></span>
                            <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Đậu hũ, bún, rau sống, không thịt", "Tofu, vermicelli, fresh herbs, meat-free") %></span>
                        </div>
                    </div>
                </div>

                <!-- 3. Ngân sách -->
                <div>
                    <div class="flex items-center justify-between mb-space-sm">
                        <label class="font-title-md text-title-md text-on-surface flex items-center gap-1.5">
                            <span class="material-symbols-outlined text-primary text-[20px]">payments</span>
                            <%= BunDauQR.KH.NgonNguKH.T("3. Ngân sách / người", "3. Budget / person") %>
                        </label>
                        <span class="font-title-md text-title-md text-primary font-bold" id="budget-val">100.000đ</span>
                    </div>
                    <div class="space-y-space-sm">
                        <div class="relative w-full py-1">
                            <div class="w-full bg-surface-container h-2 rounded-full overflow-hidden">
                                <div class="bg-primary-container h-full transition-all" style="width:20%" id="budget-progress"></div>
                            </div>
                            <input type="range" id="budget-slider" min="50000" max="300000" step="25000" value="100000" class="absolute inset-0 w-full opacity-0 cursor-pointer" />
                        </div>
                        <div class="flex items-center justify-between gap-1 overflow-x-auto pb-1 text-center">
                            <button type="button" data-amount="50000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap">50k</button>
                            <button type="button" data-amount="100000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap">100k</button>
                            <button type="button" data-amount="150000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap">150k</button>
                            <button type="button" data-amount="250000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap">250k</button>
                            <button type="button" data-amount="300000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap"><%= BunDauQR.KH.NgonNguKH.T("Thoải mái", "Unlimited") %></button>
                        </div>
                    </div>
                </div>

                <!-- 4. Yêu cầu đặc biệt -->
                <div>
                    <label class="font-title-md text-title-md text-on-surface flex items-center gap-1.5 mb-space-sm">
                        <span class="material-symbols-outlined text-primary text-[20px]">tune</span>
                        <%= BunDauQR.KH.NgonNguKH.T("4. Yêu cầu &amp; Kiêng kị đặc biệt", "4. Preferences &amp; Dietary Notes") %>
                    </label>
                    <div class="flex flex-wrap gap-2">
                        <label class="cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container text-on-surface font-label-md text-label-md transition-all select-none hover:bg-surface-variant">
                            <input type="checkbox" data-opt="nomsg" class="opt-chk accent-primary-container rounded" />
                            <span><%= BunDauQR.KH.NgonNguKH.T("Không bột ngọt (Mì chính)", "No MSG") %></span>
                        </label>
                        <label class="cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container text-on-surface font-label-md text-label-md transition-all select-none hover:bg-surface-variant">
                            <input type="checkbox" data-opt="noonion" class="opt-chk accent-primary-container rounded" />
                            <span><%= BunDauQR.KH.NgonNguKH.T("Không hành tươi", "No scallions") %></span>
                        </label>
                        <label class="cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container text-on-surface font-label-md text-label-md transition-all select-none hover:bg-surface-variant">
                            <input type="checkbox" data-opt="herbs" class="opt-chk accent-primary-container rounded" />
                            <span><%= BunDauQR.KH.NgonNguKH.T("Nhiều rau sống ăn kèm", "Extra fresh herbs") %></span>
                        </label>
                        <label class="cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container text-on-surface font-label-md text-label-md transition-all select-none hover:bg-surface-variant">
                            <input type="checkbox" data-opt="drink" class="opt-chk accent-primary-container rounded" />
                            <span><%= BunDauQR.KH.NgonNguKH.T("Kèm đồ uống giải nhiệt", "Include refreshing drinks") %></span>
                        </label>
                    </div>
                </div>

                <!-- Nút phân tích -->
                <asp:LinkButton ID="btnRun" runat="server" OnClick="btnRun_Click"
                    CssClass="w-full py-3.5 px-4 rounded-xl bg-primary-container text-on-primary font-title-lg text-title-lg flex items-center justify-center gap-2 shadow-md hover:bg-primary transition-all active:scale-[0.98]">
                    <span class="material-symbols-outlined text-secondary-container">auto_awesome</span>
                    <span><%= BunDauQR.KH.NgonNguKH.T("Phân Tích &amp; Gợi Ý Thực Đơn", "Analyze &amp; Recommend Menu") %></span>
                </asp:LinkButton>
            </div>

            <!-- Độ phù hợp -->
            <asp:Panel ID="pnlMeter" runat="server" CssClass="bg-surface-container-low rounded-2xl p-space-md flex items-center justify-between">
                <div class="flex items-center gap-3">
                    <div class="relative w-12 h-12 shrink-0">
                        <svg class="w-12 h-12 -rotate-90" viewBox="0 0 36 36">
                            <path class="text-surface-variant" d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831" fill="none" stroke="currentColor" stroke-width="3"></path>
                            <path class="text-secondary" d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831" fill="none" stroke="currentColor" stroke-dasharray="<%= MatchPct %>, 100" stroke-linecap="round" stroke-width="3"></path>
                        </svg>
                        <div class="absolute inset-0 flex items-center justify-center font-label-md text-label-md text-primary font-bold"><%= MatchPct %>%</div>
                    </div>
                    <div>
                        <div class="font-title-md text-title-md text-on-surface"><%= MatchLabel %></div>
                        <div class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Ước tính từ khẩu vị, ngân sách và số người bạn đã chọn", "Estimated from your taste, budget, and group size") %></div>
                    </div>
                </div>
                <span class="material-symbols-outlined text-secondary text-[24px]">verified</span>
            </asp:Panel>
        </div>

        <!-- ================= CỘT PHẢI: KẾT QUẢ AI ================= -->
        <div class="lg:col-span-7 flex flex-col gap-space-md">

            <asp:Panel ID="pnlNone" runat="server" Visible="false" CssClass="bg-surface-container-lowest rounded-2xl p-space-lg shadow-sm flex flex-col items-center text-center py-16">
                <span class="material-symbols-outlined text-[48px] text-on-surface-variant/40 mb-2">search_off</span>
                <h3 class="font-headline-sm text-headline-sm text-on-surface font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Chưa tạo được combo phù hợp", "No matching combo found") %></h3>
                <p class="font-body-md text-body-md text-on-surface-variant max-w-sm mt-1"><%= BunDauQR.KH.NgonNguKH.T("Thực đơn hiện chưa có món phù hợp với tiêu chí này. Hãy đổi khẩu vị hoặc xem toàn bộ thực đơn.", "No dishes currently match these criteria. Try another flavor or browse the full menu.") %></p>
                <a href="Menu.aspx" class="mt-4 px-space-md py-2 rounded-xl bg-surface-container text-primary font-label-lg text-label-lg font-semibold hover:bg-surface-container-high transition-colors"><%= BunDauQR.KH.NgonNguKH.T("Xem thực đơn", "Browse menu") %></a>
            </asp:Panel>

            <asp:Panel ID="pnlResult" runat="server" CssClass="flex flex-col gap-space-md">
                <div class="bg-surface-container-lowest rounded-2xl p-space-lg shadow-sm">

                    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pb-space-md">
                        <div class="space-y-0.5">
                            <div class="flex items-center gap-2 flex-wrap">
                                <span class="px-2 py-0.5 rounded bg-secondary-fixed text-on-secondary-fixed font-label-sm text-label-sm uppercase"><%= BunDauQR.KH.NgonNguKH.T("Combo Đề Xuất #01", "Recommended Combo #01") %></span>
                                <span class="font-label-sm text-label-sm text-tertiary-container flex items-center gap-1">
                                    <span class="material-symbols-outlined text-[14px]">bolt</span>
                                    <%= BunDauQR.KH.NgonNguKH.T("Đã tối ưu theo khẩu vị &amp; ngân sách", "Optimized for taste &amp; budget") %>
                                </span>
                            </div>
                            <h2 class="font-headline-md text-headline-md text-primary"><asp:Literal ID="litTitle" runat="server" /></h2>
                        </div>
                        <div class="text-left sm:text-right">
                            <span class="font-label-sm text-label-sm text-on-surface-variant block"><asp:Literal ID="litPerPerson" runat="server" /></span>
                            <div class="font-headline-md text-headline-md text-primary font-bold"><asp:Literal ID="litTotal" runat="server" /></div>
                        </div>
                    </div>

                    <p class="font-body-md text-body-md text-on-surface-variant pb-space-md"><asp:Literal ID="litSummary" runat="server" /></p>

                    <asp:Panel ID="pnlWarn" runat="server" Visible="false" CssClass="mb-space-md p-3 rounded-xl bg-error-container text-on-error-container font-label-md text-label-md flex items-start gap-2">
                        <span class="material-symbols-outlined text-[18px] shrink-0">warning</span>
                        <span><asp:Literal ID="litWarn" runat="server" /></span>
                    </asp:Panel>

                    <!-- Các món trong combo -->
                    <asp:Repeater ID="rptLines" runat="server">
                        <ItemTemplate>
                            <div class="flex flex-col sm:flex-row items-start gap-space-md p-space-md rounded-xl bg-surface-container-low mb-space-sm hover:shadow-sm transition-all">
                                <img class="w-full sm:w-28 sm:h-28 h-44 rounded-lg object-cover shrink-0" alt="<%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %>" src="<%# Eval("HinhUrl") %>" />
                                <div class="flex-1 space-y-1 min-w-0">
                                    <div class="flex items-start justify-between gap-2">
                                        <div class="font-headline-sm text-headline-sm text-on-surface"><%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %></div>
                                        <div class="text-right shrink-0">
                                            <div class="font-title-md text-title-md text-primary font-bold"><%# Eval("LineTotalText") %></div>
                                            <div class="font-label-sm text-label-sm text-on-surface-variant"><%# Eval("UnitText") %></div>
                                        </div>
                                    </div>
                                    <div class="flex items-center gap-2 flex-wrap">
                                        <span class="font-label-sm text-label-sm px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed"><%#: Eval("Tag1") %></span>
                                        <span class="font-label-sm text-label-sm text-secondary font-semibold"><%#: Eval("Tag2") %></span>
                                    </div>
                                    <div class="pt-1.5 flex items-start gap-1.5 text-tertiary-container font-body-sm text-body-sm bg-surface-container-lowest/80 p-2 rounded-lg">
                                        <span class="material-symbols-outlined text-[16px] shrink-0 mt-0.5">neurology</span>
                                        <span><strong>AI Rationale:</strong> <%#: Eval("Reason") %></span>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <!-- Tổng kết ngân sách + nút thêm giỏ -->
                    <div class="mt-space-md p-space-md bg-surface-container-lowest rounded-xl flex flex-col sm:flex-row items-center justify-between gap-space-md">
                        <div class="flex items-center gap-3">
                            <div class="w-10 h-10 rounded-full bg-secondary-fixed text-on-secondary-fixed flex items-center justify-center shrink-0">
                                <span class="material-symbols-outlined text-[20px]">savings</span>
                            </div>
                            <div>
                                <div class="font-title-md text-title-md text-on-surface"><asp:Literal ID="litBudgetTitle" runat="server" /></div>
                                <div class="font-body-sm text-body-sm text-on-surface-variant"><asp:Literal ID="litBudgetNote" runat="server" /></div>
                            </div>
                        </div>
                        <div class="flex items-center gap-space-xs w-full sm:w-auto">
                            <a href="Menu.aspx" class="flex-1 sm:flex-none px-4 py-2.5 rounded-lg bg-surface-container hover:bg-surface-variant text-on-surface font-label-lg text-label-lg text-center transition-all"><%= BunDauQR.KH.NgonNguKH.T("Tùy Chỉnh Món Lẻ", "Customize Individually") %></a>
                            <asp:LinkButton ID="btnAddCombo" runat="server" OnClick="btnAddCombo_Click"
                                CssClass="flex-1 sm:flex-none px-5 py-2.5 rounded-lg bg-primary-container text-on-primary font-title-md text-title-md hover:bg-primary transition-all shadow-sm flex items-center justify-center gap-1.5 active:scale-[0.98]">
                                <span class="material-symbols-outlined text-[18px]">add_shopping_cart</span>
                                <span><%= BunDauQR.KH.NgonNguKH.T("Thêm Toàn Bộ Vào Giỏ", "Add All to Cart") %> (<asp:Literal ID="litAddTotal" runat="server" />)</span>
                            </asp:LinkButton>
                        </div>
                    </div>
                </div>

                <!-- Gợi ý thay thế -->
                <asp:Panel ID="pnlAlt" runat="server" CssClass="bg-surface-container-lowest rounded-2xl p-space-md shadow-sm">
                    <div class="flex items-center justify-between mb-space-sm gap-2 flex-wrap">
                        <div class="font-title-lg text-title-lg text-on-surface flex items-center gap-2">
                            <span class="material-symbols-outlined text-secondary text-[20px]">change_circle</span>
                            <%= BunDauQR.KH.NgonNguKH.T("Gợi Ý Thay Thế Phù Hợp", "Suitable Alternatives") %>
                        </div>
                        <span class="font-label-sm text-label-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Bấm để đổi 1 phần sang món tương đương", "Tap to swap 1 portion with a similar dish") %></span>
                    </div>
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-space-sm">
                        <asp:Repeater ID="rptAlt" runat="server" OnItemCommand="rptAlt_ItemCommand">
                            <ItemTemplate>
                                <div class="p-space-sm rounded-xl bg-surface-container-low flex items-center justify-between gap-2 hover:bg-surface-container transition-all">
                                    <div class="flex items-center gap-3 min-w-0">
                                        <img class="w-12 h-12 rounded-lg object-cover shrink-0" alt="<%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %>" src="<%# Eval("HinhUrl") %>" />
                                        <div class="min-w-0">
                                            <div class="font-title-md text-title-md text-on-surface truncate"><%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %></div>
                                            <div class="font-body-sm text-body-sm text-on-surface-variant truncate"><%= BunDauQR.KH.NgonNguKH.T("Thay cho:", "Replaces:") %> <%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("OldName")) %></div>
                                            <div class="font-body-sm text-body-sm text-on-surface-variant"><%# Eval("DiffText") %></div>
                                        </div>
                                    </div>
                                    <asp:LinkButton ID="btnSwap" runat="server" CommandName="swap" CommandArgument='<%# Eval("Arg") %>' ToolTip='<%# BunDauQR.KH.NgonNguKH.T("Đổi món", "Swap dish") %>'
                                        CssClass="p-2 rounded-lg hover:bg-surface-variant text-primary shrink-0">
                                        <span class="material-symbols-outlined text-[20px]">swap_horiz</span>
                                    </asp:LinkButton>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </asp:Panel>
            </asp:Panel>
        </div>
    </div>

    <!-- Thông báo nhỏ góc phải dưới -->
    <div id="toast" class="fixed bottom-6 right-6 bg-inverse-surface text-inverse-on-surface px-space-md py-3 rounded-xl shadow-xl flex items-center gap-3 transition-all duration-300 opacity-0 pointer-events-none translate-y-4 z-50 max-w-sm">
        <span class="material-symbols-outlined text-tertiary-fixed text-[22px] shrink-0">check_circle</span>
        <span class="font-body-md text-body-md font-medium" id="toast-text"></span>
        <a id="toast-link" href="GioHang.aspx" class="hidden shrink-0 px-2 py-1 rounded-lg bg-tertiary-fixed text-on-tertiary-fixed font-label-md text-label-md"><%= BunDauQR.KH.NgonNguKH.T("Xem giỏ", "View cart") %></a>
    </div>
</div>

<script>
(function () {
    var $ = function (id) { return document.getElementById(id); };
    var hfDiners = $('<%= hfDiners.ClientID %>'), hfTaste = $('<%= hfTaste.ClientID %>'),
        hfBudget = $('<%= hfBudget.ClientID %>'), hfOpts = $('<%= hfOpts.ClientID %>');

    // ===== 1. Số thực khách =====
    var D_ON = 'diners-pill py-2.5 px-3 rounded-lg text-left bg-primary-container text-on-primary shadow-sm transition-all flex items-center justify-between';
    var D_OFF = 'diners-pill py-2.5 px-3 rounded-lg text-left bg-surface-container text-on-surface transition-all flex items-center justify-between hover:bg-surface-variant';
    var D_ICON = { '1': 'person', '2': 'people', '3-4': 'group', '5+': 'celebration' };
    var dinerBtns = [].slice.call(document.querySelectorAll('.diners-pill'));
    function paintDiners(v) {
        dinerBtns.forEach(function (b) {
            var on = b.getAttribute('data-val') === v, icon = b.querySelector('.material-symbols-outlined');
            b.className = on ? D_ON : D_OFF;
            icon.textContent = on ? 'check_circle' : D_ICON[b.getAttribute('data-val')];
            icon.className = 'material-symbols-outlined text-[16px]' + (on ? '' : ' opacity-40');
        });
    }
    dinerBtns.forEach(function (b) {
        b.addEventListener('click', function () { hfDiners.value = b.getAttribute('data-val'); paintDiners(hfDiners.value); });
    });

    // ===== 2. Khẩu vị =====
    var T_ON = 'taste-card cursor-pointer p-3 rounded-xl bg-primary-fixed/40 transition-all flex flex-col gap-1';
    var T_OFF = 'taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1';
    var tasteCards = [].slice.call(document.querySelectorAll('.taste-card'));
    function paintTaste(v) {
        tasteCards.forEach(function (c) {
            var on = c.getAttribute('data-val') === v, radio = c.querySelector('.taste-radio'), title = c.querySelector('.taste-title');
            c.className = on ? T_ON : T_OFF;
            radio.textContent = on ? 'radio_button_checked' : 'radio_button_unchecked';
            radio.className = 'taste-radio material-symbols-outlined text-[16px] ' + (on ? 'text-primary-container' : 'text-on-surface-variant');
            title.className = 'taste-title font-title-md text-title-md ' + (on ? 'text-primary font-semibold' : 'text-on-surface');
        });
    }
    tasteCards.forEach(function (c) {
        c.addEventListener('click', function () { hfTaste.value = c.getAttribute('data-val'); paintTaste(hfTaste.value); });
    });

    // ===== 3. Ngân sách =====
    var slider = $('budget-slider'), budgetVal = $('budget-val'), budgetBar = $('budget-progress');
    var chips = [].slice.call(document.querySelectorAll('.budget-chip'));
    var C_ON = 'budget-chip px-2.5 py-1 rounded bg-primary-container text-on-primary font-label-sm text-label-sm whitespace-nowrap';
    var C_OFF = 'budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap';
    function paintBudget(val) {
        var num = parseInt(val, 10) || 100000;
        hfBudget.value = num; slider.value = num;
        budgetVal.textContent = num >= 300000 ? '<%= BunDauQR.KH.NgonNguKH.T("Không giới hạn", "Unlimited") %>' : num.toLocaleString('vi-VN') + 'đ';
        budgetBar.style.width = Math.min(100, Math.max(10, ((num - 50000) / 250000) * 100)) + '%';
        chips.forEach(function (c) { c.className = parseInt(c.getAttribute('data-amount'), 10) === num ? C_ON : C_OFF; });
    }
    slider.addEventListener('input', function (e) { paintBudget(e.target.value); });
    chips.forEach(function (c) { c.addEventListener('click', function () { paintBudget(c.getAttribute('data-amount')); }); });

    // ===== 4. Yêu cầu đặc biệt =====
    var checks = [].slice.call(document.querySelectorAll('.opt-chk'));
    function paintOpts() {
        var set = (hfOpts.value || '').split(',');
        checks.forEach(function (c) { c.checked = set.indexOf(c.getAttribute('data-opt')) !== -1; });
    }
    checks.forEach(function (c) {
        c.addEventListener('change', function () {
            hfOpts.value = checks.filter(function (x) { return x.checked; })
                                 .map(function (x) { return x.getAttribute('data-opt'); }).join(',');
        });
    });

    // ===== Nút phân tích: hiện trạng thái đang xử lý (postback vẫn chạy bình thường) =====
    $('<%= btnRun.ClientID %>').addEventListener('click', function () {
        this.innerHTML = '<span class="material-symbols-outlined animate-spin text-secondary-container">sync</span><span><%= BunDauQR.KH.NgonNguKH.T("Đang Phân Tích Khẩu Vị...", "Analyzing Preferences...") %></span>';
    });

    // ===== Thông báo (server gọi sau khi thêm giỏ / đổi món) =====
    var toast = $('toast'), toastText = $('toast-text'), toastLink = $('toast-link'), toastTimer;
    window.showToast = function (msg, showCartLink) {
        toastText.textContent = msg;
        toastLink.classList.toggle('hidden', !showCartLink);
        toast.classList.remove('opacity-0', 'pointer-events-none', 'translate-y-4');
        toast.classList.add('opacity-100', 'translate-y-0');
        clearTimeout(toastTimer);
        toastTimer = setTimeout(function () {
            toast.classList.remove('opacity-100', 'translate-y-0');
            toast.classList.add('opacity-0', 'pointer-events-none', 'translate-y-4');
        }, 5000);
    };

    // Khôi phục giao diện theo giá trị đã lưu (kể cả sau postback)
    paintDiners(hfDiners.value || '2');
    paintTaste(hfTaste.value || 'cay');
    paintBudget(hfBudget.value || '100000');
    paintOpts();
})();
</script>
</asp:Content>

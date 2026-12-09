<%@ Page Title="AI Gợi Ý Món Ăn" Language="C#" MasterPageFile="~/KH/GDC.Master" AutoEventWireup="true" CodeBehind="AI.aspx.cs" Inherits="BunDauQR.KH.AI" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<div class="flex flex-col w-full pb-16 pt-space-md">

    <!-- Banner đầu trang -->
    <section class="relative overflow-hidden rounded-2xl bg-surface-container-lowest border border-outline-variant/60 p-space-lg mb-space-lg shadow-sm">
        <div class="absolute -right-16 -top-16 w-72 h-72 rounded-full bg-primary-fixed/25 blur-3xl pointer-events-none"></div>
        <div class="relative z-10 flex flex-col md:flex-row md:items-center justify-between gap-space-md">
            <div class="max-w-2xl space-y-space-xs">
                <div class="inline-flex items-center gap-1.5 px-space-sm py-0.5 rounded-full bg-secondary-fixed text-on-secondary-fixed font-label-sm text-label-sm uppercase tracking-wider">
                    <span class="material-symbols-outlined text-[14px]">auto_awesome</span>
                    <span><%= BunDauQR.KH.NgonNguKH.T("Gợi Ý Thực Đơn Thông Minh", "Smart Menu Assistant") %></span>
                </div>
                <h1 class="font-headline-lg text-headline-lg text-primary tracking-tight"><%= BunDauQR.KH.NgonNguKH.T("Gợi Ý Combo Bún Đậu Chuẩn Gu", "Personalized Bun Dau Combos") %></h1>
                <p class="font-body-md text-body-md text-on-surface-variant">
                    <%= BunDauQR.KH.NgonNguKH.T("Gợi ý 3 gói combo (Tiết kiệm · Chuẩn quán · Đầy đặn kèm topping) dựa trên món bán chạy thực tế, khẩu vị và lưu ý mắm tôm/nội tạng của bàn bạn.", "Get 3 tailored combo options (Budget · House Pick · Feast with Toppings) powered by real best-sellers, your budget, and shrimp paste / offal preferences.") %>
                </p>
            </div>
            <div class="flex items-center gap-space-sm shrink-0 bg-surface-container-low px-space-md py-space-sm rounded-xl border border-outline-variant/50">
                <div class="w-10 h-10 rounded-full bg-primary-container text-on-primary flex items-center justify-center">
                    <span class="material-symbols-outlined text-[22px]">psychology</span>
                </div>
                <div>
                    <div class="font-title-md text-title-md text-on-surface"><asp:Literal ID="litKhach" runat="server" /></div>
                    <div class="font-label-sm text-label-sm text-tertiary-container flex items-center gap-1">
                        <span class="inline-block w-1.5 h-1.5 rounded-full bg-tertiary-container animate-ping"></span>
                        <%= BunDauQR.KH.NgonNguKH.T("Đồng bộ tồn kho &amp; món bán chạy", "Live stock &amp; best-seller sync") %>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <asp:Panel ID="pnlMsg" runat="server" Visible="false"><asp:Literal ID="litMsg" runat="server" /></asp:Panel>

    <!-- Hai cột: tiêu chí (trái) và 3 gói kết quả AI (phải) -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-space-lg items-start">

        <!-- ================= CỘT TRÁI: TIÊU CHÍ THỰC TẾ BÚN ĐẬU ================= -->
        <div class="lg:col-span-5 flex flex-col gap-space-md">
            <div class="bg-surface-container-lowest rounded-2xl border border-outline-variant/60 p-space-lg shadow-sm space-y-space-lg">

                <asp:HiddenField ID="hfDiners" runat="server" Value="2" />
                <asp:HiddenField ID="hfTaste" runat="server" Value="bestseller" />
                <asp:HiddenField ID="hfBudget" runat="server" Value="75000" />
                <asp:HiddenField ID="hfOpts" runat="server" Value="drink" />

                <!-- 1. Số thực khách -->
                <div>
                    <div class="flex items-center justify-between mb-space-sm">
                        <label class="font-title-md text-title-md text-on-surface flex items-center gap-1.5">
                            <span class="material-symbols-outlined text-primary text-[20px]">groups</span>
                            <%= BunDauQR.KH.NgonNguKH.T("1. Số người ăn", "1. Number of diners") %>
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
                            <span class="font-label-md text-label-md"><%= BunDauQR.KH.NgonNguKH.T("Nhóm 5+ người", "Group 5+") %></span>
                            <span class="material-symbols-outlined text-[16px] opacity-40">celebration</span>
                        </button>
                    </div>
                </div>

                <!-- 2. Tình huống / Phong cách ăn -->
                <div>
                    <div class="flex items-center justify-between mb-space-sm">
                        <label class="font-title-md text-title-md text-on-surface flex items-center gap-1.5">
                            <span class="material-symbols-outlined text-primary text-[20px]">restaurant_menu</span>
                            <%= BunDauQR.KH.NgonNguKH.T("2. Phong cách ăn hôm nay", "2. Dining style") %>
                        </label>
                        <span class="font-label-sm text-label-sm text-secondary font-medium"><%= BunDauQR.KH.NgonNguKH.T("Chọn nhanh", "Quick pick") %></span>
                    </div>
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-space-xs" id="taste-selector">
                        <div data-val="bestseller" class="taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1">
                            <div class="flex items-center justify-between">
                                <span class="material-symbols-outlined text-primary text-[22px]">local_fire_department</span>
                                <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                            </div>
                            <span class="taste-title font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Chuẩn vị quán", "House Best-Sellers") %></span>
                            <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Ưu tiên món bán chạy, dễ ăn", "Top-ordered classics") %></span>
                        </div>
                        <div data-val="full" class="taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1">
                            <div class="flex items-center justify-between">
                                <span class="material-symbols-outlined text-secondary text-[22px]">kebab_dining</span>
                                <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                            </div>
                            <span class="taste-title font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Ăn no, nhiều topping", "Hearty &amp; Toppings") %></span>
                            <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Tràng lớn + chả cốm, chả ốc, nem", "Big platters + extra sides") %></span>
                        </div>
                        <div data-val="save" class="taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1">
                            <div class="flex items-center justify-between">
                                <span class="material-symbols-outlined text-tertiary-container text-[22px]">savings</span>
                                <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                            </div>
                            <span class="taste-title font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Tiết kiệm / Ăn nhanh", "Budget / Quick Lunch") %></span>
                            <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Gọn nhẹ, tối ưu dưới 50k/người", "Value picks under 50k/person") %></span>
                        </div>
                        <div data-val="party" class="taste-card cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex flex-col gap-1">
                            <div class="flex items-center justify-between">
                                <span class="material-symbols-outlined text-secondary text-[22px]">sports_bar</span>
                                <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                            </div>
                            <span class="taste-title font-title-md text-title-md text-on-surface"><%= BunDauQR.KH.NgonNguKH.T("Nhậu nhẹ bạn bè", "Drinks &amp; Sharing") %></span>
                            <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Tràng + lòng/dồi/chả ốc + bia", "Platter + crispy sides + beer") %></span>
                        </div>
                        <div data-val="chay" class="taste-card sm:col-span-2 cursor-pointer p-3 rounded-xl bg-surface-container-low hover:bg-surface-container transition-all flex items-center justify-between gap-2">
                            <div class="flex items-center gap-2.5">
                                <span class="material-symbols-outlined text-tertiary-container text-[22px]">spa</span>
                                <div>
                                    <span class="taste-title font-title-md text-title-md text-on-surface block"><%= BunDauQR.KH.NgonNguKH.T("Ăn chay / Thanh đạm", "Vegetarian / Light") %></span>
                                    <span class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Đậu hũ chiên giòn, bún tươi, rau sống, không thịt", "Crispy tofu, vermicelli, fresh herbs, 100% meat-free") %></span>
                                </div>
                            </div>
                            <span class="taste-radio material-symbols-outlined text-on-surface-variant text-[16px]">radio_button_unchecked</span>
                        </div>
                    </div>
                </div>

                <!-- 3. Ngân sách thực tế / người -->
                <div>
                    <div class="flex items-center justify-between mb-space-sm">
                        <label class="font-title-md text-title-md text-on-surface flex items-center gap-1.5">
                            <span class="material-symbols-outlined text-primary text-[20px]">payments</span>
                            <%= BunDauQR.KH.NgonNguKH.T("3. Ngân sách / người", "3. Budget / person") %>
                        </label>
                        <span class="font-title-md text-title-md text-primary font-bold" id="budget-val">75.000đ</span>
                    </div>
                    <div class="space-y-space-sm">
                        <div class="relative w-full py-1">
                            <div class="w-full bg-surface-container h-2 rounded-full overflow-hidden">
                                <div class="bg-primary-container h-full transition-all" style="width:30%" id="budget-progress"></div>
                            </div>
                            <input type="range" id="budget-slider" min="45000" max="150000" step="5000" value="75000" class="absolute inset-0 w-full opacity-0 cursor-pointer" />
                        </div>
                        <div class="flex items-center justify-between gap-1 overflow-x-auto pb-1 text-center">
                            <button type="button" data-amount="45000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap">45k</button>
                            <button type="button" data-amount="65000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap">65k</button>
                            <button type="button" data-amount="90000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap">90k</button>
                            <button type="button" data-amount="120000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap">120k</button>
                            <button type="button" data-amount="150000" class="budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap"><%= BunDauQR.KH.NgonNguKH.T("Thoải mái", "Unlimited") %></button>
                        </div>
                    </div>
                </div>

                <!-- 4. Lưu ý thực tế ăn bún đậu -->
                <div>
                    <label class="font-title-md text-title-md text-on-surface flex items-center gap-1.5 mb-space-sm">
                        <span class="material-symbols-outlined text-primary text-[20px]">tune</span>
                        <%= BunDauQR.KH.NgonNguKH.T("4. Lưu ý mắm tôm &amp; khẩu vị", "4. Dietary &amp; Dipping Notes") %>
                    </label>
                    <div class="flex flex-wrap gap-2">
                        <label class="cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container text-on-surface font-label-md text-label-md transition-all select-none hover:bg-surface-variant">
                            <input type="checkbox" data-opt="nomamtom" class="opt-chk accent-primary-container rounded" />
                            <span><%= BunDauQR.KH.NgonNguKH.T("Không mắm tôm (đổi nước mắm/tương)", "No shrimp paste (fish/soy sauce)") %></span>
                        </label>
                        <label class="cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container text-on-surface font-label-md text-label-md transition-all select-none hover:bg-surface-variant">
                            <input type="checkbox" data-opt="nooffal" class="opt-chk accent-primary-container rounded" />
                            <span><%= BunDauQR.KH.NgonNguKH.T("Không ăn lòng &amp; dồi sụn", "No offal or sausage") %></span>
                        </label>
                        <label class="cursor-pointer inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container text-on-surface font-label-md text-label-md transition-all select-none hover:bg-surface-variant">
                            <input type="checkbox" data-opt="lessspicy" class="opt-chk accent-primary-container rounded" />
                            <span><%= BunDauQR.KH.NgonNguKH.T("Ít cay / để ớt riêng", "Less spicy / chili on side") %></span>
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
                    <span><%= BunDauQR.KH.NgonNguKH.T("Gợi Ý 3 Gói Combo Ngay", "Generate 3 Combo Options") %></span>
                </asp:LinkButton>
            </div>

            <!-- Độ phù hợp -->
            <asp:Panel ID="pnlMeter" runat="server" CssClass="bg-surface-container-lowest border border-outline-variant/60 rounded-2xl p-space-md flex items-center justify-between shadow-sm">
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
                        <div class="font-body-sm text-body-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Tính từ khẩu vị, ngân sách &amp; dữ liệu gọi món thực tế", "Based on your preferences, budget &amp; live order history") %></div>
                    </div>
                </div>
                <span class="material-symbols-outlined text-secondary text-[24px]">verified</span>
            </asp:Panel>
        </div>

        <!-- ================= CỘT PHẢI: 3 GÓI SO SÁNH & CHI TIẾT ================= -->
        <div class="lg:col-span-7 flex flex-col gap-space-md">

            <asp:Panel ID="pnlNone" runat="server" Visible="false" CssClass="bg-surface-container-lowest rounded-2xl border border-outline-variant/60 p-space-lg shadow-sm flex flex-col items-center text-center py-16">
                <span class="material-symbols-outlined text-[48px] text-on-surface-variant/40 mb-2">search_off</span>
                <h3 class="font-headline-sm text-headline-sm text-on-surface font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Chưa tạo được combo phù hợp", "No matching combo found") %></h3>
                <p class="font-body-md text-body-md text-on-surface-variant max-w-sm mt-1"><%= BunDauQR.KH.NgonNguKH.T("Thực đơn hiện chưa có món phù hợp với tiêu chí này. Hãy đổi phong cách ăn hoặc xem toàn bộ thực đơn.", "No dishes currently match these criteria. Try another style or browse the full menu.") %></p>
                <a href="Menu.aspx" class="mt-4 px-space-md py-2 rounded-xl bg-surface-container text-primary font-label-lg text-label-lg font-semibold hover:bg-surface-container-high transition-colors"><%= BunDauQR.KH.NgonNguKH.T("Xem thực đơn", "Browse menu") %></a>
            </asp:Panel>

            <asp:Panel ID="pnlResult" runat="server" CssClass="flex flex-col gap-space-md">

                <!-- 3 Tab so sánh gói combo -->
                <div class="grid grid-cols-3 gap-2.5">
                    <asp:LinkButton ID="btnPkg0" runat="server" CommandArgument="0" OnClick="btnPkg_Click" CausesValidation="false">
                        <span class="text-[11px] font-bold uppercase tracking-wider text-tertiary-container"><%= BunDauQR.KH.NgonNguKH.T("Tiết Kiệm", "Budget") %></span>
                        <span class="font-title-md text-title-md font-extrabold text-primary mt-0.5"><asp:Literal ID="litPkg0Price" runat="server" /></span>
                        <span class="text-[11px] text-on-surface-variant mt-0.5 hidden sm:inline"><%= BunDauQR.KH.NgonNguKH.T("Gọn nhẹ, giá mềm", "Light &amp; value") %></span>
                    </asp:LinkButton>

                    <asp:LinkButton ID="btnPkg1" runat="server" CommandArgument="1" OnClick="btnPkg_Click" CausesValidation="false">
                        <span class="text-[11px] font-bold uppercase tracking-wider text-primary"><%= BunDauQR.KH.NgonNguKH.T("Chuẩn Quán ★", "House Pick ★") %></span>
                        <span class="font-title-md text-title-md font-extrabold text-primary mt-0.5"><asp:Literal ID="litPkg1Price" runat="server" /></span>
                        <span class="text-[11px] text-on-surface-variant mt-0.5 hidden sm:inline"><%= BunDauQR.KH.NgonNguKH.T("Khuyên dùng", "Recommended") %></span>
                    </asp:LinkButton>

                    <asp:LinkButton ID="btnPkg2" runat="server" CommandArgument="2" OnClick="btnPkg_Click" CausesValidation="false">
                        <span class="text-[11px] font-bold uppercase tracking-wider text-secondary"><%= BunDauQR.KH.NgonNguKH.T("Đầy Đặn + Topping", "Feast + Sides") %></span>
                        <span class="font-title-md text-title-md font-extrabold text-primary mt-0.5"><asp:Literal ID="litPkg2Price" runat="server" /></span>
                        <span class="text-[11px] text-on-surface-variant mt-0.5 hidden sm:inline"><%= BunDauQR.KH.NgonNguKH.T("Kèm đĩa topping", "With extra plates") %></span>
                    </asp:LinkButton>
                </div>

                <!-- Chi tiết gói đang chọn -->
                <div class="bg-surface-container-lowest rounded-2xl border border-outline-variant/60 p-space-lg shadow-sm">
                    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pb-space-md">
                        <div class="space-y-0.5">
                            <div class="flex items-center gap-2 flex-wrap">
                                <span class="px-2 py-0.5 rounded bg-secondary-fixed text-on-secondary-fixed font-label-sm text-label-sm uppercase"><asp:Literal ID="litPkgBadge" runat="server" /></span>
                                <span class="font-label-sm text-label-sm text-tertiary-container flex items-center gap-1">
                                    <span class="material-symbols-outlined text-[14px]">bolt</span>
                                    <%= BunDauQR.KH.NgonNguKH.T("Tự động kiểm tra còn món", "Verified in stock") %>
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

                    <asp:Panel ID="pnlWarn" runat="server" Visible="false" CssClass="mb-space-md p-3 rounded-xl bg-tertiary-fixed/50 text-on-tertiary-fixed font-label-md text-label-md flex items-start gap-2">
                        <span class="material-symbols-outlined text-[18px] shrink-0">room_service</span>
                        <span><asp:Literal ID="litWarn" runat="server" /></span>
                    </asp:Panel>

                    <!-- Các món trong combo -->
                    <asp:Repeater ID="rptLines" runat="server">
                        <ItemTemplate>
                            <div class="flex flex-col sm:flex-row items-start gap-space-md p-space-md rounded-xl bg-surface-container-low mb-space-sm border border-outline-variant/40 hover:shadow-sm transition-all">
                                <img class="w-full sm:w-24 sm:h-24 h-40 rounded-lg object-cover shrink-0" alt="<%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %>" src="<%# Eval("HinhUrl") %>" />
                                <div class="flex-1 space-y-1 min-w-0 w-full">
                                    <div class="flex items-start justify-between gap-2">
                                        <div class="font-title-lg text-title-lg font-bold text-on-surface"><%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %></div>
                                        <div class="text-right shrink-0">
                                            <div class="font-title-md text-title-md text-primary font-bold"><%# Eval("LineTotalText") %></div>
                                            <div class="font-label-sm text-label-sm text-on-surface-variant"><%# Eval("UnitText") %></div>
                                        </div>
                                    </div>
                                    <div class="flex items-center gap-2 flex-wrap">
                                        <span class="font-label-sm text-label-sm px-2 py-0.5 rounded-full bg-primary-fixed text-on-primary-fixed"><%#: Eval("Tag1") %></span>
                                        <span class="font-label-sm text-label-sm text-secondary font-semibold"><%#: Eval("Tag2") %></span>
                                    </div>
                                    <div class="pt-1 flex items-start gap-1.5 text-on-surface-variant font-body-sm text-body-sm bg-surface-container-lowest p-2 rounded-lg border border-outline-variant/30">
                                        <span class="material-symbols-outlined text-[16px] text-primary shrink-0 mt-0.5">tips_and_updates</span>
                                        <span><%#: Eval("Reason") %></span>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <!-- Tổng kết ngân sách + nút thêm giỏ -->
                    <div class="mt-space-md p-space-md bg-surface-container-low rounded-xl flex flex-col gap-3 border border-outline-variant/40">
                        <div class="flex items-start gap-3 min-w-0">
                            <div class="w-10 h-10 rounded-full bg-secondary-fixed text-on-secondary-fixed flex items-center justify-center shrink-0">
                                <span class="material-symbols-outlined text-[20px]">savings</span>
                            </div>
                            <div class="min-w-0 flex-1">
                                <div class="font-title-md text-title-md text-on-surface"><asp:Literal ID="litBudgetTitle" runat="server" /></div>
                                <div class="font-body-sm text-body-sm text-on-surface-variant break-words"><asp:Literal ID="litBudgetNote" runat="server" /></div>
                            </div>
                        </div>
                        <div class="flex flex-col sm:flex-row items-stretch sm:items-center justify-end gap-2 pt-2 border-t border-outline-variant/40">
                            <a href="Menu.aspx" class="px-4 py-2.5 rounded-lg bg-surface-container-lowest border border-outline-variant hover:bg-surface-container text-on-surface font-label-lg text-label-lg text-center whitespace-nowrap transition-all"><%= BunDauQR.KH.NgonNguKH.T("Chọn Món Lẻ", "Menu") %></a>
                            <asp:LinkButton ID="btnAddCombo" runat="server" OnClick="btnAddCombo_Click"
                                CssClass="px-5 py-2.5 rounded-lg bg-primary-container text-on-primary font-title-md text-title-md hover:bg-primary transition-all shadow-sm flex items-center justify-center gap-1.5 whitespace-nowrap active:scale-[0.98]">
                                <span class="material-symbols-outlined text-[18px]">add_shopping_cart</span>
                                <span><%= BunDauQR.KH.NgonNguKH.T("Thêm Vào Giỏ", "Add Combo") %> (<asp:Literal ID="litAddTotal" runat="server" />)</span>
                            </asp:LinkButton>
                        </div>
                    </div>
                </div>

                <!-- Gợi ý thay thế -->
                <asp:Panel ID="pnlAlt" runat="server" CssClass="bg-surface-container-lowest rounded-2xl border border-outline-variant/60 p-space-md shadow-sm">
                    <div class="flex items-center justify-between mb-space-sm gap-2 flex-wrap">
                        <div class="font-title-lg text-title-lg text-on-surface flex items-center gap-2">
                            <span class="material-symbols-outlined text-secondary text-[20px]">change_circle</span>
                            <%= BunDauQR.KH.NgonNguKH.T("Đổi Nhanh Món Trong Gói", "Quick Swap Dishes") %>
                        </div>
                        <span class="font-label-sm text-label-sm text-on-surface-variant"><%= BunDauQR.KH.NgonNguKH.T("Bấm để đổi 1 phần sang món tương đương", "Tap to swap 1 portion with an alternative") %></span>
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
                                            <div class="font-body-sm text-body-sm text-primary font-semibold"><%# Eval("DiffText") %></div>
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

    // 1. Số người ăn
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

    // 2. Phong cách ăn
    var tasteCards = [].slice.call(document.querySelectorAll('.taste-card'));
    function paintTaste(v) {
        tasteCards.forEach(function (c) {
            var on = c.getAttribute('data-val') === v, radio = c.querySelector('.taste-radio'), title = c.querySelector('.taste-title');
            c.classList.toggle('bg-primary-fixed/40', on);
            c.classList.toggle('ring-1', on);
            c.classList.toggle('ring-primary/40', on);
            c.classList.toggle('bg-surface-container-low', !on);
            radio.textContent = on ? 'radio_button_checked' : 'radio_button_unchecked';
            radio.className = 'taste-radio material-symbols-outlined text-[16px] ' + (on ? 'text-primary-container' : 'text-on-surface-variant');
            title.className = 'taste-title font-title-md text-title-md ' + (on ? 'text-primary font-semibold' : 'text-on-surface');
        });
    }
    tasteCards.forEach(function (c) {
        c.addEventListener('click', function () { hfTaste.value = c.getAttribute('data-val'); paintTaste(hfTaste.value); });
    });

    // 3. Ngân sách thực tế (45k - 150k)
    var slider = $('budget-slider'), budgetVal = $('budget-val'), budgetBar = $('budget-progress');
    var chips = [].slice.call(document.querySelectorAll('.budget-chip'));
    var C_ON = 'budget-chip px-2.5 py-1 rounded bg-primary-container text-on-primary font-label-sm text-label-sm whitespace-nowrap';
    var C_OFF = 'budget-chip px-2.5 py-1 rounded bg-surface-container hover:bg-surface-variant font-label-sm text-label-sm text-on-surface whitespace-nowrap';
    function paintBudget(val) {
        var num = parseInt(val, 10) || 75000;
        if (num < 45000) num = 45000;
        if (num > 150000) num = 150000;
        hfBudget.value = num; slider.value = num;
        budgetVal.textContent = num >= 150000 ? '<%= BunDauQR.KH.NgonNguKH.T("Thoải mái", "Unlimited") %>' : num.toLocaleString('vi-VN') + 'đ';
        budgetBar.style.width = Math.min(100, Math.max(8, ((num - 45000) / 105000) * 100)) + '%';
        chips.forEach(function (c) { c.className = parseInt(c.getAttribute('data-amount'), 10) === num ? C_ON : C_OFF; });
    }
    slider.addEventListener('input', function (e) { paintBudget(e.target.value); });
    chips.forEach(function (c) { c.addEventListener('click', function () { paintBudget(c.getAttribute('data-amount')); }); });

    // 4. Lưu ý mắm tôm & khẩu vị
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

    $('<%= btnRun.ClientID %>').addEventListener('click', function () {
        this.innerHTML = '<span class="material-symbols-outlined animate-spin text-secondary-container">sync</span><span><%= BunDauQR.KH.NgonNguKH.T("Đang Tạo 3 Gói Combo...", "Building 3 Combos...") %></span>';
    });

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

    paintDiners(hfDiners.value || '2');
    paintTaste(hfTaste.value || 'bestseller');
    paintBudget(hfBudget.value || '75000');
    paintOpts();
})();
</script>
</asp:Content>

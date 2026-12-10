<%@ Page Title="Thực Đơn" Language="C#" MasterPageFile="~/KH/GDC.Master" AutoEventWireup="true" CodeBehind="Menu.aspx.cs" Inherits="BunDauQR.KH.Menu" MaintainScrollPositionOnPostBack="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script>
        document.documentElement.classList.add('customer-menu-page');
        window.addEventListener('pageshow', function (ev) { if (ev.persisted) window.location.reload(); });
    </script>
    <style>
        .customer-menu-page {
            --menu-bg: #faf7f5;
            --menu-paper: #ffffff;
            --menu-wine: #780016;
            --menu-olive: #253d20;
            --menu-ink: #1c1917;
            --menu-border: #e5d8d4;
            --menu-header-height: 4.5rem;
            scroll-padding: calc(var(--menu-header-height) + 4rem) 0 calc(var(--menu-cart-height, 0px) + 1.5rem);
        }
        .customer-menu-page *, .customer-menu-page *::before, .customer-menu-page *::after { box-sizing: border-box; }
        .customer-menu-page body { background: var(--menu-bg); color: var(--menu-ink); font-family: 'Be Vietnam Pro', system-ui, sans-serif; overscroll-behavior: auto; }
        .customer-menu-page #form1 { min-height: 100vh; display: flex; flex-direction: column; }
        .customer-menu-page .customer-main { width: 100%; max-width: 90rem; margin-inline: auto; padding: var(--menu-header-height) clamp(1rem, 4vw, 3.5rem) 0; background: transparent; flex: 1; }
        .customer-menu-page .customer-footer { background: #f6f1ef; margin-top: 1.5rem; padding-bottom: var(--menu-cart-height, 0px); }
        .customer-menu-page a:focus-visible, .customer-menu-page button:focus-visible, .customer-menu-page summary:focus-visible,
        .customer-menu-page textarea:focus-visible, .customer-menu-page input:focus-visible { outline: 2px solid var(--menu-wine); outline-offset: 3px; }
        .customer-menu-page .customer-header { position: fixed; inset: 0 0 auto; z-index: 50; }
        .customer-menu-page .customer-header-inner { max-width: 90rem; height: var(--menu-header-height); display: grid; grid-template-columns: minmax(0, 1fr) auto minmax(0, 1fr); align-items: center; gap: .55rem; margin-inline: auto; padding-inline: clamp(1rem, 4vw, 3.5rem); }
        .customer-menu-page .customer-brand-group { display: flex; align-items: center; min-width: 0; gap: .6rem; }
        .customer-menu-page .customer-brand-link { display: flex; flex-direction: column; flex: none; text-decoration: none; }
        .customer-menu-page .customer-header-brand { font-weight: 800; white-space: nowrap; }
        .customer-menu-page .customer-header-caption { font-size: .65rem; font-weight: 700; }
        .customer-menu-page .customer-table-badge { min-width: 0; display: inline-flex; align-items: center; gap: .24rem; border-radius: 999px; padding: .25rem .48rem; background: #ffffff; color: var(--menu-wine); font-size: .72rem; font-weight: 700; }
        .customer-menu-page .customer-table-badge svg, .menu-ai svg { width: 1.05rem; height: 1.05rem; flex: none; }
        .customer-menu-page .customer-table-text { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .customer-menu-page .customer-nav { min-width: 0; display: flex; align-items: center; gap: .2rem; overflow-x: auto; scrollbar-width: none; padding: .2rem; background: #ffffff; border-radius: .75rem; }
        .customer-menu-page .customer-nav a { flex: none; display: inline-flex; align-items: center; min-height: 2rem; padding: .25rem .58rem; border-radius: .55rem; color: #645352; font-size: .86rem; font-weight: 650; text-decoration: none; white-space: nowrap; }
        .customer-menu-page .customer-nav a:hover { background: #f6f1ef; }
        .customer-menu-page .customer-nav a.bg-primary-container { background: var(--menu-wine); color: #fff; }
        .customer-menu-page .customer-cart-slot { justify-self: end; display: flex; align-items: center; gap: .4rem; }
        .customer-menu-page .customer-cart-link { display: inline-flex; align-items: center; justify-content: center; min-height: 44px; gap: .3rem; padding: .3rem .65rem; border-radius: .58rem; font-weight: 750; font-size: .8rem; text-decoration: none; white-space: nowrap; }
        .customer-menu-page #customerHeaderCartSummary { display: inline; }
        .customer-menu-page .customer-header a:focus-visible { outline-color: #fff3dc; }
        .customer-menu-page .customer-nav a:focus-visible { outline: 2px solid var(--menu-wine); outline-offset: -2px; }
        .menu-intro { padding-top: clamp(.8rem, 2.2vw, 1.65rem); margin-bottom: .45rem; }
        .menu-heading { display: flex; align-items: center; justify-content: space-between; gap: .55rem; flex-wrap: wrap; }
        .menu-heading h1 { margin: 0; color: var(--menu-wine); font-size: clamp(1.65rem, 5.9vw, 2.6rem); font-weight: 800; line-height: 1.12; letter-spacing: -.035em; }
        .menu-location, .menu-qr-hint { margin: .27rem 0 0; color: #5d4b43; font-size: .81rem; }
        .menu-ai { min-height: 44px; display: inline-flex; align-items: center; justify-content: center; gap: .35rem; border: 1px solid var(--menu-olive); border-radius: 999px; color: var(--menu-olive); font-size: .84rem; font-weight: 800; padding: .35rem .7rem; text-decoration: none; }
        .menu-ai:hover { background: #eaf0df; }
        .menu-recent { display: inline-flex; align-items: center; min-height: 44px; color: var(--menu-wine); font-weight: 700; text-decoration: underline; }
        .menu-category-bar { position: sticky; top: var(--menu-header-height); z-index: 45; background: var(--menu-bg); border-bottom: 1px solid var(--menu-border); margin: 0 0 .85rem; }
        .menu-categories { display: flex; gap: .45rem; overflow-x: auto; padding: .35rem .2rem; margin-inline: -.2rem; scrollbar-width: none; }
        .category-pill { position: relative; flex: none; min-height: 44px; padding: .4rem .8rem; background: #ffffff; color: var(--menu-ink); border: 1px solid #d6c8c4; border-radius: 999px; font: inherit; font-size: .88rem; font-weight: 650; cursor: pointer; }
        .category-pill:hover { background: #f6f1ef; }
        .category-pill[aria-pressed="true"] { color: #fff; background: var(--menu-wine); border-color: var(--menu-wine); }
        .menu-grid { display: grid; grid-template-columns: minmax(0, 1fr); gap: 1rem; }
        .dish-card { min-width: 0; display: grid; grid-template-columns: minmax(0, 1fr) auto; align-items: start; background: var(--menu-paper); border: 1px solid var(--menu-border); border-radius: .9rem; }
        #customer-menu [hidden], .menu-cart-mini [hidden], #pnlCartMini[hidden] { display: none; }
        .menu-dish-image { position: relative; grid-column: 1 / -1; aspect-ratio: 16 / 8.5; overflow: hidden; background: #efe9e6; border-radius: .85rem .85rem 0 0; }
        .menu-dish-image img { display: block; width: 100%; height: 100%; object-fit: cover; }
        .menu-unavailable .menu-dish-image img { opacity: .6; }
        .menu-dish-copy { min-width: 0; padding: .65rem 0 0 .85rem; }
        .menu-dish-title { margin: 0; line-height: 1.22; font-size: clamp(1rem, 1.6vw, 1.25rem); font-weight: 800; overflow-wrap: anywhere; }
        .menu-dish-price { display: block; margin-top: .25rem; color: var(--menu-wine); font-size: 1rem; font-weight: 800; }
        .menu-add-place { align-self: center; padding: .65rem .85rem .2rem .5rem; }
        .menu-add { display: grid; place-items: center; width: 44px; height: 44px; border-radius: 50%; background: var(--menu-wine); color: #fff; font-size: 1.65rem; line-height: 1; text-decoration: none; }
        .menu-add:hover { background: #55000d; }
        .menu-add[aria-busy="true"] { opacity: .65; cursor: progress; }
        .menu-sold-out { display: block; font-size: .75rem; font-weight: 800; color: var(--menu-wine); }
        .dish-options { grid-column: 1 / -1; padding: 0 .85rem .2rem; }
        .dish-options summary { display: list-item; width: fit-content; padding: .6rem .1rem; color: #5d4b43; font-size: .78rem; cursor: pointer; }
        .dish-options-body { display: flex; flex-wrap: wrap; align-items: center; gap: .55rem; margin-bottom: .55rem; }
        .dish-qty { display: flex; align-items: center; border: 1px solid var(--menu-border); border-radius: .55rem; background: #f6f1ef; }
        .dish-qty button { min-width: 44px; min-height: 44px; border: 0; color: var(--menu-wine); background: transparent; font-size: 1.12rem; font-weight: 750; cursor: pointer; }
        .qty-counter { min-width: 1.4rem; text-align: center; }
        .dish-note { flex: 1 1 10rem; min-width: 0; min-height: 44px; padding: .55rem .6rem; border: 1px solid #cec0a6; border-radius: .55rem; font: inherit; font-size: 1rem; background: #fff; }
        .menu-alert, #pnlMsg { border: 1px solid var(--menu-border); border-radius: .75rem; padding: .65rem .8rem; margin-top: .7rem; }
        .menu-alert { background: #fff2e5; color: var(--menu-wine); }
        .menu-alert h2, .menu-alert p, .menu-empty h2 { margin: 0; }
        .menu-alert h2, .menu-empty h2 { font-size: 1rem; font-weight: 750; }
        .menu-alert p { margin-top: .2rem; }
        .menu-empty { text-align: center; border: 1px solid var(--menu-border); border-radius: .75rem; padding: 1.4rem 1rem; }
        .menu-empty button { display: inline-flex; align-items: center; min-height: 44px; color: var(--menu-wine); font: inherit; font-weight: 650; text-decoration: underline; background: transparent; border: 0; cursor: pointer; }
        .menu-cart-mini { position: fixed; z-index: 55; right: max(1rem, env(safe-area-inset-right)); bottom: max(1rem, env(safe-area-inset-bottom)); width: min(19rem, calc(100% - 2rem)); background: var(--menu-paper); color: var(--menu-ink); border: 1px solid #d9c6ac; border-radius: .95rem; box-shadow: 0 6px 26px #361d1926; padding: .45rem .7rem; }
        .menu-cart-mini a:focus-visible { outline: 2px solid var(--menu-wine); outline-offset: 2px; }
        .menu-cart-header, .menu-cart-actions { display: flex; justify-content: space-between; align-items: center; gap: .4rem; }
        .menu-cart-header { color: #5d4b43; font-size: .76rem; font-weight: 650; }
        #menuUndo a { display: inline-flex; align-items: center; min-height: 44px; color: var(--menu-wine); text-decoration: underline; }
        .menu-cart-line { display: flex; gap: .25rem; align-items: baseline; padding: .2rem 0; font-size: .83rem; font-weight: 700; }
        .menu-cart-item-name { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .menu-cart-actions { border-top: 1px solid var(--menu-border); padding-top: .25rem; }
        .menu-cart-total { font-size: 1rem; color: var(--menu-wine); line-height: 1.15; }
        .menu-cart-total small { display: block; font-size: .65rem; }
        .menu-cart-open { min-height: 44px; display: inline-flex; align-items: center; gap: .2rem; white-space: nowrap; padding: .3rem .7rem; border-radius: .58rem; color: #fff; background: var(--menu-wine); font-size: .82rem; font-weight: 800; text-decoration: none; }
        .menu-cart-error { position: fixed; z-index: 56; right: 1rem; bottom: calc(var(--menu-cart-height, 0px) + 1.5rem); max-width: min(24rem, calc(100% - 2rem)); background: #ffede2; color: var(--menu-wine); border: 1px solid #c9938b; border-radius: .65rem; padding: .6rem .8rem; box-shadow: 0 4px 15px #361d1926; }
        .menu-sr-only { position: absolute; top: 0; left: 0; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); white-space: nowrap; }

        @media (min-width: 700px) { .menu-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
        @media (min-width: 1050px) { .menu-grid { grid-template-columns: repeat(3, minmax(0, 1fr)); } }
        @media (max-width: 1099px) {
            .customer-menu-page { --menu-header-height: 6.25rem; }
            .customer-menu-page .customer-header-inner { grid-template-columns: minmax(0, 1fr) auto; grid-template-rows: 3.1rem 2.95rem; row-gap: 0; }
            .customer-menu-page .customer-nav { grid-row: 2; grid-column: 1 / -1; width: max-content; max-width: 100%; }
            .customer-menu-page .customer-nav a { min-height: 44px; }
        }
        @media (max-width: 699px) {
            .customer-menu-page .customer-header-inner { padding-inline: .75rem; }
            .customer-menu-page .customer-brand-group { gap: .25rem; }
            .customer-menu-page .customer-header-brand { font-size: .86rem; }
            .customer-menu-page .customer-header-caption { display: none; }
            .customer-menu-page .customer-table-badge { padding-inline: .3rem; }
            .customer-menu-page .customer-table-badge svg { width: .8rem; height: .8rem; }
            .customer-menu-page .customer-nav a { font-size: .8rem; padding-inline: .46rem; }
            .customer-menu-page .customer-cart-slot { gap: .3rem; }
            .customer-menu-page .customer-cart-link { display: flex; flex-direction: column; gap: 0; padding: .24rem .45rem; line-height: 1.18; }
            .customer-menu-page #customerHeaderCartSummary { font-size: .65rem; }
            .menu-intro { margin-bottom: .4rem; }
            .menu-grid { gap: 0; }
            .dish-card { grid-template-columns: clamp(4rem, 22vw, 5.2rem) minmax(0, 1fr) auto; column-gap: .6rem; background: transparent; border: 0; border-bottom: 1px solid var(--menu-border); border-radius: 0; padding: .6rem 0 .28rem; }
            .menu-dish-image { grid-column: 1; grid-row: 1; aspect-ratio: 1.08; border-radius: .65rem; }
            .menu-dish-copy { grid-column: 2; align-self: center; padding: 0; }
            .menu-add-place { grid-column: 3; padding: 0; }
            .dish-options { grid-column: 2 / -1; padding: 0; }
            .dish-options summary { padding: .28rem .12rem .44rem; }
            .menu-cart-mini { display: grid; grid-template-columns: minmax(0, 1fr) auto; column-gap: .45rem; right: 0; left: 0; bottom: 0; width: auto; padding: .35rem max(.65rem, env(safe-area-inset-right)) calc(.38rem + env(safe-area-inset-bottom)) max(.65rem, env(safe-area-inset-left)); border-radius: .9rem .9rem 0 0; }
            .menu-cart-header { grid-column: 1 / -1; }
            #menuUndo a { min-height: 34px; }
            .menu-cart-line { font-size: .78rem; }
            .menu-cart-actions { border-top: 0; border-left: 1px solid var(--menu-border); padding: 0 0 0 .45rem; }
            .menu-cart-open { padding-inline: .47rem; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div id="customer-menu" data-cart-url='<%: ResolveUrl("~/KH/Menu.aspx/CapNhatGio") %>'
         data-cart-table='<%: BunDauQR.XuLy.BanHienTai?.MaQR.ToString("D") ?? "" %>'>
        <div class="menu-intro">
            <div class="menu-heading">
                <div>
                    <h1><%= BunDauQR.KH.NgonNguKH.T("Thực đơn", "Menu") %></h1>
                    <% if (BunDauQR.XuLy.BanHienTai != null) { %>
                        <p class="menu-location"><asp:Literal ID="litKhuVucTop" runat="server" /></p>
                    <% } %>
                </div>
                <a class="menu-ai" href='<%: ResolveUrl("~/KH/AI.aspx") %>'>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" aria-hidden="true">
                        <path d="M20 4c-8 0-13 3-13 8a5 5 0 0 0 5 5c5 0 8-5 8-13Z"/><path d="M4 20c2-4 5-7 10-10"/>
                    </svg>
                    <%= BunDauQR.KH.NgonNguKH.T("Gợi ý món", "AI Picks") %>
                </a>
            </div>
            <% if (BunDauQR.XuLy.BanHienTai == null && !pnlQrError.Visible) { %>
                <p class="menu-qr-hint"><%= BunDauQR.KH.NgonNguKH.T("Quét mã QR trên bàn để gửi món.", "Scan the QR code on your table to place an order.") %></p>
            <% } %>
            <% if (UrlLuotGanNhat != null) { %>
                <a class="menu-recent" href='<%: ResolveUrl(UrlLuotGanNhat) %>'><%= BunDauQR.KH.NgonNguKH.T("Xem lượt đã gửi", "View recent order") %></a>
            <% } %>

            <asp:Panel ID="pnlQrError" runat="server" Visible="false" CssClass="menu-alert" role="alert">
                <h2><asp:Literal ID="litQrError" runat="server" /></h2>
                <p><%= BunDauQR.KH.NgonNguKH.T("Vui lòng quét lại mã QR tại bàn hoặc liên hệ nhân viên.", "Please scan the table QR code again or ask a staff member for help.") %></p>
            </asp:Panel>
            <asp:Panel ID="pnlDoiBan" runat="server" Visible="false" CssClass="menu-alert" role="region">
                <h2><%= BunDauQR.KH.NgonNguKH.T("Bạn vừa quét mã QR của một bàn trống khác", "You scanned another empty table's QR code") %></h2>
                <p><asp:Literal ID="litDoiBanDesc" runat="server" /></p>
                <div style="display:flex;flex-wrap:wrap;gap:.5rem;margin-top:.6rem;">
                    <asp:LinkButton ID="btnXacNhanDoiBanKH" runat="server" OnClick="btnXacNhanDoiBanKH_Click" CausesValidation="false"
                        style="display:inline-flex;align-items:center;min-height:40px;padding:.35rem .85rem;border-radius:.55rem;background:#780016;color:#fff;font-weight:700;font-size:.84rem;text-decoration:none;">
                        <asp:Literal ID="litBtnDoiBan" runat="server" />
                    </asp:LinkButton>
                    <asp:LinkButton ID="btnBoQuaDoiBanKH" runat="server" OnClick="btnBoQuaDoiBanKH_Click" CausesValidation="false"
                        style="display:inline-flex;align-items:center;min-height:40px;padding:.35rem .85rem;border-radius:.55rem;background:#fff;color:#780016;border:1px solid #d6c8c4;font-weight:650;font-size:.84rem;text-decoration:none;">
                        <%= BunDauQR.KH.NgonNguKH.T("Bỏ qua, mở bàn mới", "Skip, start fresh") %>
                    </asp:LinkButton>
                </div>
            </asp:Panel>
            <asp:Panel ID="pnlMsg" runat="server" ClientIDMode="Static" Visible="false" role="status"><asp:Literal ID="litMsg" runat="server" /></asp:Panel>

        </div>

        <div class="menu-category-bar">
            <div id="categoryFilterContainer" class="menu-categories" role="group" aria-label='<%= BunDauQR.KH.NgonNguKH.T("Danh mục món", "Menu categories") %>'>
                <button type="button" data-category="all" aria-pressed="true" class="category-pill">
                    <%= BunDauQR.KH.NgonNguKH.T("Tất cả", "All") %> <span class="menu-sr-only">(<asp:Literal ID="litAllCount" runat="server" /> <%= BunDauQR.KH.NgonNguKH.T("món", "items") %>)</span>
                </button>
                <asp:Repeater ID="rptCategory" runat="server">
                    <ItemTemplate>
                        <button type="button" data-category="<%# Eval("MaDanhMuc") %>" aria-pressed="false" class="category-pill"><%#: BunDauQR.KH.NgonNguKH.DichDanhMuc(Eval("TenDanhMuc")) %></button>
                    </ItemTemplate>
                </asp:Repeater>
                <button type="button" data-category="topping" aria-pressed="false" class="category-pill">
                    <%= BunDauQR.KH.NgonNguKH.T("Topping", "Toppings") %> <span class="menu-sr-only">(<asp:Literal ID="litToppingCount" runat="server" /> <%= BunDauQR.KH.NgonNguKH.T("món", "items") %>)</span>
                </button>
            </div>
        </div>

        <div id="dishGrid" class="menu-grid">
            <asp:Repeater ID="rptDishes" runat="server" OnItemCommand="rptDishes_ItemCommand">
                <ItemTemplate>
                    <article class='dish-card <%# (bool)Eval("HetMon") ? "menu-unavailable" : "" %>'
                             data-category='<%# (bool)Eval("LaTopping") ? "topping" : Eval("MaDanhMuc").ToString() %>'
                             data-dish-id="<%# Eval("MaMon") %>">
                        <div class="menu-dish-image">
                            <img alt="" src='<%#: LayDuongDanAnh(Eval("HinhAnh")) %>' width="480" height="255" loading='<%# Container.ItemIndex < 3 ? "eager" : "lazy" %>' decoding="async" />
                        </div>
                        <div class="menu-dish-copy">
                            <h2 class="menu-dish-title"><%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %></h2>
                            <span class="menu-dish-price"><%# BunDauQR.XuLy.Vnd(Eval("Gia")) %></span>
                        </div>
                        <div class="menu-add-place">
                            <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("HetMon") %>'>
                                <span class="menu-sold-out"><%= BunDauQR.KH.NgonNguKH.T("Hết món", "Sold out") %></span>
                            </asp:PlaceHolder>
                            <asp:LinkButton ID="btnAdd" runat="server" CommandName="add" CommandArgument='<%# Eval("MaMon") %>'
                                Visible='<%# !(bool)Eval("HetMon") %>' CssClass="menu-add js-add-to-cart"
                                aria-label='<%# BunDauQR.KH.NgonNguKH.LaTiengAnh ? ("Add " + BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) + " to cart") : ("Thêm " + Eval("TenMon") + " vào giỏ") %>'><span aria-hidden="true">+</span></asp:LinkButton>
                        </div>
                        <input type="hidden" id="hfQty" runat="server" class="qty-hidden" value="1" />
                        <asp:PlaceHolder runat="server" Visible='<%# !(bool)Eval("HetMon") %>'>
                            <details class="dish-options">
                                <summary><%# (bool)Eval("LaTopping") ? BunDauQR.KH.NgonNguKH.T("Số lượng", "Quantity") : BunDauQR.KH.NgonNguKH.T("Số lượng và ghi chú", "Quantity & note") %></summary>
                                <div class="dish-options-body">
                                    <div class="dish-qty">
                                        <button type="button" aria-label='<%= BunDauQR.KH.NgonNguKH.T("Giảm số lượng", "Decrease quantity") %>' class="btn-qty-minus">−</button>
                                        <output class="qty-counter" aria-label='<%= BunDauQR.KH.NgonNguKH.T("Số lượng", "Quantity") %>' aria-live="polite">1</output>
                                        <button type="button" aria-label='<%= BunDauQR.KH.NgonNguKH.T("Tăng số lượng", "Increase quantity") %>' class="btn-qty-plus">+</button>
                                    </div>
                                    <asp:PlaceHolder runat="server" Visible='<%# !(bool)Eval("LaTopping") %>'>
                                        <asp:TextBox ID="txtNote" runat="server" MaxLength="150" aria-label='<%# BunDauQR.KH.NgonNguKH.T("Ghi chú cho món", "Note for dish") %>'
                                            placeholder='<%# BunDauQR.KH.NgonNguKH.T("Ví dụ: ít cay, không hành", "e.g., less spicy, no scallions") %>' CssClass="dish-note" />
                                    </asp:PlaceHolder>
                                </div>
                            </details>
                        </asp:PlaceHolder>
                    </article>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <div id="noResultsState" class="menu-empty" hidden>
            <h2 id="emptyCategoryText"><%= BunDauQR.KH.NgonNguKH.T("Chưa có món trong mục này", "No dishes in this category") %></h2>
            <button type="button" id="resetSearchBtn"><%= BunDauQR.KH.NgonNguKH.T("Xem toàn bộ thực đơn", "View full menu") %></button>
        </div>

        <div id="menuCartError" class="menu-cart-error" role="alert" hidden></div>
    </div>

    <asp:Panel ID="pnlCartMini" runat="server" ClientIDMode="Static" CssClass="menu-cart-mini" role="region" aria-label="Giỏ hàng đang chọn">
        <div class="menu-cart-header">
            <span><%= BunDauQR.KH.NgonNguKH.T("Giỏ hàng · ", "Cart · ") %><span id="menuCartCount"><asp:Literal ID="litBadge" runat="server" /></span></span>
            <span id="menuUndo" hidden><asp:LinkButton ID="btnHoanTac" runat="server" OnClick="btnHoanTac_Click">Hoàn tác</asp:LinkButton></span>
        </div>
        <div class="menu-cart-lines">
            <asp:Repeater ID="rptCart" runat="server">
                <ItemTemplate>
                    <div class="menu-cart-line">
                        <span><%#: Eval("SoLuong") %> ×</span>
                        <span class="menu-cart-item-name" title="<%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %>"><%#: BunDauQR.KH.NgonNguKH.DichMon(Eval("TenMon")) %></span>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
        <div class="menu-cart-actions">
            <div class="menu-cart-total"><strong id="menuCartTotal"><asp:Literal ID="litTotal" runat="server" /></strong> <small><%= BunDauQR.KH.NgonNguKH.T("gồm VAT", "incl. VAT") %></small></div>
            <a class="menu-cart-open" href='<%: ResolveUrl("~/KH/GioHang.aspx") %>'><%= BunDauQR.KH.NgonNguKH.T("Xem giỏ", "View cart") %> <span aria-hidden="true">›</span></a>
        </div>
    </asp:Panel>

    <span id="cartUpdate" role="status" class="menu-sr-only"></span>

    <script>
        (function () {
            var menu = document.getElementById('customer-menu');
            var key = 'menuState';
            var pills = Array.prototype.slice.call(document.querySelectorAll('.category-pill'));
            var grid = document.getElementById('dishGrid');
            var cards = Array.prototype.slice.call(grid.querySelectorAll('.dish-card'));
            var noResults = document.getElementById('noResultsState');
            var isEn = <%= BunDauQR.KH.NgonNguKH.LaTiengAnh ? "true" : "false" %>;
            var i18n = isEn ? {
                emptyTopping: 'No standalone toppings available',
                emptyCategory: 'No dishes in this category',
                cartError: 'No confirmation received. Please check your cart before trying again.',
                partLabel: function (n) { return n === 1 ? '1 item' : n + ' items'; },
                dishLabel: function (n) { return n === 1 ? '1 item' : n + ' items'; }
            } : {
                emptyTopping: 'Chưa có topping để gọi riêng',
                emptyCategory: 'Chưa có món trong mục này',
                cartError: 'Chưa nhận được xác nhận. Vui lòng kiểm tra giỏ hàng trước khi thử lại.',
                partLabel: function (n) { return n + ' phần'; },
                dishLabel: function (n) { return n + ' món'; }
            };
            var selected = 'all';

            function setCategory(category) {
                selected = category;
                var visible = 0;
                cards.forEach(function (card) {
                    card.hidden = category !== 'all' && card.dataset.category !== category;
                    if (!card.hidden) visible++;
                });
                pills.forEach(function (pill) {
                    pill.setAttribute('aria-pressed', String(pill.dataset.category === category));
                });
                noResults.hidden = visible !== 0;
                document.getElementById('emptyCategoryText').textContent =
                    category === 'topping' ? i18n.emptyTopping : i18n.emptyCategory;
                try { sessionStorage.setItem(key, category); } catch (e) { }
            }

            function revealResults() {
                var bar = document.querySelector('.menu-category-bar');
                var distance = grid.getBoundingClientRect().top - bar.getBoundingClientRect().bottom - 8;
                if (distance < 0) window.scrollBy(0, distance);
            }
            pills.forEach(function (pill) {
                pill.addEventListener('click', function () {
                    setCategory(pill.dataset.category);
                    revealResults();
                });
            });
            document.getElementById('resetSearchBtn').addEventListener('click', function () {
                setCategory('all');
                revealResults();
                pills[0].focus();
            });

            grid.addEventListener('click', function (event) {
                var button = event.target.closest('.btn-qty-plus, .btn-qty-minus');
                if (!button) return;
                var card = button.closest('.dish-card');
                var quantity = card.querySelector('.qty-hidden');
                var delta = button.classList.contains('btn-qty-plus') ? 1 : -1;
                quantity.value = Math.max(1, Math.min(99, (parseInt(quantity.value, 10) || 1) + delta));
                card.querySelector('.qty-counter').textContent = quantity.value;
            });

            cards.forEach(function (card) {
                var options = card.querySelector('.dish-options');
                if (!options) return;
                var quantity = card.querySelector('.qty-hidden').value;
                var note = card.querySelector('.dish-note');
                card.querySelector('.qty-counter').textContent = quantity;
                options.open = quantity !== '1' || Boolean(note && note.value);
            });

            var undo = document.getElementById('menuUndo'), undoTimer;
            window.showAdded = function (text) {
                document.getElementById('cartUpdate').textContent = text;
                if (!undo) return;
                undo.hidden = false;
                clearTimeout(undoTimer);
                undoTimer = setTimeout(function () {
                    if (!undo.contains(document.activeElement)) undo.hidden = true;
                }, 8000);
            };

            var cart = document.getElementById('pnlCartMini');
            function measureCart() {
                document.documentElement.style.setProperty('--menu-cart-height', cart.offsetHeight + 'px');
            }
            if (cart) {
                measureCart();
                if ('ResizeObserver' in window) new ResizeObserver(measureCart).observe(cart);
                window.addEventListener('resize', measureCart);
            }

            if (window.fetch && cart) {
                var error = document.getElementById('menuCartError');
                var errorTimer, lastAddButton, pending = 0;
                var queue = Promise.resolve();
                var undoLink = undo.querySelector('a');

                function showError(message) {
                    error.textContent = message;
                    error.hidden = false;
                    clearTimeout(errorTimer);
                    errorTimer = setTimeout(function () { error.hidden = true; }, 8000);
                }

                function renderCart(result) {
                    var list = cart.querySelector('.menu-cart-lines');
                    var rows = document.createDocumentFragment();
                    result.lines.forEach(function (line) {
                        var row = document.createElement('div');
                        row.className = 'menu-cart-line';
                        var quantity = document.createElement('span');
                        quantity.textContent = line.quantity + ' ×';
                        var name = document.createElement('span');
                        name.className = 'menu-cart-item-name';
                        name.textContent = name.title = line.name;
                        row.appendChild(quantity);
                        row.appendChild(name);
                        rows.appendChild(row);
                    });
                    list.textContent = '';
                    list.appendChild(rows);
                    document.getElementById('menuCartCount').textContent = i18n.partLabel(result.count);
                    document.getElementById('menuCartTotal').textContent = result.total;
                    document.getElementById('customerHeaderCartSummary').textContent = i18n.dishLabel(result.count) + ' • ' + result.subtotal;
                    cart.hidden = result.count === 0;
                    measureCart();
                }

                function changeCart(button, payload, onSuccess) {
                    if (button.getAttribute('aria-busy') === 'true') return;
                    button.setAttribute('aria-busy', 'true');
                    pending++;
                    undoLink.setAttribute('aria-disabled', 'true');
                    payload.maQR = menu.dataset.cartTable;
                    queue = queue.then(async function () {
                        try {
                            var response = await fetch(menu.dataset.cartUrl, {
                                method: 'POST', credentials: 'same-origin',
                                headers: { 'Content-Type': 'application/json; charset=utf-8' },
                                body: JSON.stringify(payload)
                            });
                            if (!response.ok) throw new Error('Cart request failed');
                            var result = (await response.json()).d;
                            if (result.lines) renderCart(result);
                            if (result.ok) {
                                error.hidden = true;
                                onSuccess(result.message);
                            } else {
                                showError(result.message);
                            }
                        } catch (e) {
                            showError(i18n.cartError);
                        } finally {
                            pending--;
                            button.removeAttribute('aria-busy');
                            if (!pending) undoLink.removeAttribute('aria-disabled');
                        }
                    });
                }

                grid.addEventListener('click', function (event) {
                    var button = event.target.closest('.js-add-to-cart');
                    if (!button) return;
                    event.preventDefault();
                    var card = button.closest('.dish-card');
                    var quantity = card.querySelector('.qty-hidden');
                    var note = card.querySelector('.dish-note');
                    var noteValue = note ? note.value : '';
                    var quantityValue = quantity.value;
                    changeCart(button, { maMon: Number(card.dataset.dishId), soLuong: Number(quantityValue), ghiChu: noteValue, hoanTac: false }, function (message) {
                        if (quantity.value === quantityValue) {
                            quantity.value = '1';
                            card.querySelector('.qty-counter').textContent = '1';
                        }
                        if (note && note.value === noteValue) note.value = '';
                        lastAddButton = button;
                        window.showAdded(message);
                    });
                });

                undoLink.addEventListener('click', function (event) {
                    event.preventDefault();
                    if (pending) return;
                    changeCart(undoLink, { maMon: 0, soLuong: 0, ghiChu: '', hoanTac: true }, function (message) {
                        if (document.activeElement === undoLink && lastAddButton) lastAddButton.focus({ preventScroll: true });
                        undo.hidden = true;
                        document.getElementById('cartUpdate').textContent = message;
                    });
                });

                document.querySelectorAll('.menu-cart-open, .customer-cart-link, .customer-nav a[href$="/KH/GioHang.aspx"]').forEach(function (link) {
                    link.addEventListener('click', function (event) {
                        if (!pending) return;
                        event.preventDefault();
                        queue.then(function () { window.location.assign(link.href); });
                    });
                });
            }
            if (<%= IsPostBack ? "true" : "false" %>) {
                try {
                    var saved = sessionStorage.getItem(key);
                    if (pills.some(function (pill) { return pill.dataset.category === saved; })) selected = saved;
                } catch (e) { }
            } else if (new URLSearchParams(window.location.search).get('muc') === 'topping') {
                selected = 'topping';
            }
            setCategory(selected);
        })();
    </script>
</asp:Content>

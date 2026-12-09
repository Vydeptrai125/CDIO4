<%@ Page Title="Báo cáo thống kê" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="false"
    CodeBehind="BaoCaoThongKe.aspx.cs" Inherits="BunDauQR.Admin.BaoCaoThongKe" %>

<asp:Content ID="ReportHead" ContentPlaceHolderID="head" runat="server">
    <style>
        .bc-report .bc-card {
            min-width: 0;
            padding: 1.25rem;
            background: white;
            border: 1px solid #e5d8d4;
            border-radius: 1rem;
            box-shadow: 0 1px 2px rgba(28, 25, 23, .04), 0 6px 20px -4px rgba(92, 0, 22, .05);
        }

        .bc-report .bc-input {
            min-height: 2.5rem;
            max-width: 100%;
            color: #302723;
            background: #fff;
            border: 1px solid #e8dfdc;
            border-radius: .75rem;
            padding: .45rem .65rem;
            font-size: .875rem;
        }

        .bc-report .bc-dates { display: flex; flex-wrap: wrap; gap: .75rem; }
        .bc-report [hidden] { display: none !important; }
        .bc-report :is(a, button, select, input, canvas, [tabindex]):focus-visible {
            outline: 2px solid #850024;
            outline-offset: 3px;
        }

        .bc-report .bc-section-title { font-size: 1rem; font-weight: 800; }
        .bc-report .bc-metric-title { margin-top: .6rem; font-size: .75rem; font-weight: 700; }
        .bc-report .bc-metric-value {
            margin: .25rem 0 .35rem;
            font-size: 1.5rem;
            font-weight: 800;
            line-height: 1.15;
            font-variant-numeric: tabular-nums;
            overflow-wrap: anywhere;
        }
        .bc-report .bc-metric-note { margin-top: .25rem; font-size: .75rem; color: #625650; overflow-wrap: anywhere; }
        .bc-report .bc-metric-icon, .bc-report .bc-activity-icon {
            width: 2rem;
            height: 2rem;
            flex: 0 0 2rem;
            display: inline-grid;
            place-items: center;
            border-radius: .65rem;
            font-size: 19px;
        }
        .bc-report .bc-metric-icon, .bc-report .bc-filter[aria-current="true"] { color: #850024; background: #fff0f3; }
        .bc-report .bc-progress {
            appearance: none;
            display: block;
            width: 100%;
            height: .45rem;
            margin: .55rem 0;
            border: 0;
            border-radius: 1rem;
            overflow: hidden;
            background: #efe9e6;
            color: #850024;
        }
        .bc-report .bc-progress::-webkit-progress-bar { background: #efe9e6; }
        .bc-report .bc-progress::-webkit-progress-value { background: #850024; border-radius: 1rem; }
        .bc-report .bc-progress::-moz-progress-bar { background: #850024; border-radius: 1rem; }
        .bc-report .bc-empty { padding: 1.5rem .25rem; text-align: center; font-size: .875rem; color: #625650; }

        .bc-report .bc-filter {
            display: inline-flex;
            align-items: center;
            padding: .35rem .65rem;
            border: 1px solid #e8dfdc;
            border-radius: .6rem;
            color: #625650;
            font-size: .75rem;
            font-weight: 600;
        }
        .bc-report .bc-filter:hover { background: #f9f6f5; color: #850024; }
        .bc-report .bc-filter[aria-current="true"] { border-color: #efc6d0; }
        .bc-report .bc-food-photo {
            position: relative;
            display: grid;
            place-items: center;
            height: 2.5rem;
            flex: 0 0 2.5rem;
            border-radius: .65rem;
            overflow: hidden;
            color: #850024;
            background: #fff0f3;
        }
        .bc-report .bc-food-photo img { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; }
        .bc-report .bc-table { width: 100%; border-collapse: collapse; font-size: .8125rem; }
        .bc-report .bc-table { min-width: 22rem; }
        .bc-report .bc-table :is(th, td) {
            padding: .65rem .5rem;
            border-bottom: 1px solid #e8dfdc;
            text-align: left;
        }
        .bc-report .bc-table th { background: #f9f6f5; color: #625650; }
        .bc-report .bc-table .bc-number {
            text-align: right;
            white-space: nowrap;
            font-variant-numeric: tabular-nums;
        }

        .bc-report .bc-chart-wrap { position: relative; width: 100%; height: 15rem; margin-top: .75rem; }
        .bc-report #bc-revenue-chart { display: block; width: 100%; height: 100%; }
        .bc-report .bc-chart-detail { min-height: 2rem; }
        .bc-report .bc-chart-swatch { display: inline-block; width: .65rem; height: .65rem; margin-right: .35rem; border-radius: .15rem; }
        .bc-report .bc-chart-tooltip {
            position: absolute;
            top: 0;
            max-width: min(19rem, 100%);
            padding: .55rem .65rem;
            border: 1px solid #e5d8d4;
            border-radius: .65rem;
            background: #fff;
            box-shadow: 0 4px 12px rgba(28, 25, 23, .1);
            font-size: .75rem;
            pointer-events: none;
        }
        .bc-report .bc-invoice-dialog {
            width: min(46rem, calc(100% - 2rem));
            max-height: 90vh;
            margin: auto;
            border-radius: 1rem;
            border: 1px solid #e8dfdc;
            background: #fff;
            color: #302723;
        }
        .bc-report .bc-invoice-dialog::backdrop { background: rgba(28, 25, 23, .58); }
        .bc-report .bc-invoice-dialog iframe:not([hidden]) { display: block; width: 100%; height: min(65vh, 37rem); border: 0; }
    </style>
</asp:Content>

<asp:Content ID="ReportBreadcrumb" ContentPlaceHolderID="BreadcrumbContent" runat="server">
    Báo cáo thống kê
</asp:Content>

<asp:Content ID="ReportContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="bc-report max-w-7xl mx-auto flex flex-col gap-6">
        <section class="relative overflow-hidden rounded-2xl bg-gradient-to-r from-primary via-[#75001d] to-primary-container px-6 py-6 sm:px-8 text-white shadow-card">
            <div class="absolute -right-12 -top-12 w-56 h-56 rounded-full bg-white/10 blur-2xl pointer-events-none"></div>
            <div class="absolute right-32 -bottom-16 w-44 h-44 rounded-full bg-amber-300/15 blur-2xl pointer-events-none"></div>
            <div class="relative flex items-start sm:items-center gap-4">
                <span class="w-12 h-12 rounded-2xl bg-white/15 border border-white/20 flex items-center justify-center shrink-0">
                    <span class="material-symbols-outlined text-[26px]" aria-hidden="true">analytics</span>
                </span>
                <div>
                    <h1 class="font-display font-extrabold text-xl sm:text-2xl tracking-tight">Báo cáo thống kê</h1>
                    <p class="text-xs sm:text-sm text-white/80 mt-0.5">Theo dõi doanh thu, đơn hàng và hoạt động kinh doanh của nhà hàng.</p>
                </div>
            </div>
        </section>

        <section class="bg-white rounded-2xl border border-outline-variant/60 shadow-card p-4 sm:p-5" aria-label="Lọc báo cáo">
            <div class="flex flex-wrap items-end gap-3">
                <label class="grid gap-1 text-xs font-semibold" for="report-period">
                    Khoảng thời gian
                    <select id="report-period" name="reportPeriod" class="bc-input">
                        <option value="today" <%= LuaChon("today") %>>Hôm nay</option>
                        <option value="yesterday" <%= LuaChon("yesterday") %>>Hôm qua</option>
                        <option value="7days" <%= LuaChon("7days") %>>7 ngày qua</option>
                        <option value="30days" <%= LuaChon("30days") %>>30 ngày qua</option>
                        <option value="month" <%= LuaChon("month") %>>Tháng này</option>
                        <option value="custom" <%= LuaChon("custom") %>>Tùy chỉnh khoảng thời gian</option>
                    </select>
                </label>
                <div id="report-dates" class="bc-dates">
                    <label class="grid gap-1 text-xs font-semibold" for="report-from">
                        Từ ngày
                        <input id="report-from" type="date" name="reportFrom" value="<%: Tu %>" class="bc-input" />
                    </label>
                    <label class="grid gap-1 text-xs font-semibold" for="report-to">
                        Đến ngày
                        <input id="report-to" type="date" name="reportTo" value="<%: Den %>" class="bc-input" />
                    </label>
                </div>
                <button type="submit" name="reportApply" value="1" class="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl bg-primary-container hover:bg-primary text-white text-sm font-semibold">
                    <span class="material-symbols-outlined text-[18px]" aria-hidden="true">filter_alt</span> Áp dụng
                </button>
                <% if (ChoPhepThu) { %>
                <a class="text-xs font-semibold text-primary underline py-2.5" href="<%: LienKet(Loai, 1, false, !ThuTrong) %>"><%: ThuTrong ? "Quay về dữ liệu thực" : "Thử chế độ Không có dữ liệu" %></a>
                <% } %>
            </div>
            <% if (Khoang != null) { %>
                <p class="mt-3 text-xs text-on-surface-variant">Từ <%: Khoang.TuNgay.ToString("dd/MM/yyyy", Vi) %> đến <%: Khoang.DenTruoc.AddDays(-1).ToString("dd/MM/yyyy", Vi) %> · Ngày theo đồng hồ cơ sở dữ liệu</p>
            <% } %>
            <% if (ThuTrong) { %>
                <p role="status" class="mt-3 text-sm font-semibold text-amber-800">Đang xem trạng thái trống trong chế độ kiểm thử.</p>
            <% } %>
        </section>

        <% if (Loi != null) { %>
            <p role="alert" class="rounded-2xl border border-rose-200 bg-rose-50 p-4 text-sm font-semibold text-rose-800"><%: Loi %></p>
        <% } else if (KetQua != null) { %>
            <section class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4" aria-label="Chỉ số tổng quan">
                <article class="bc-card">
                    <span class="bc-metric-icon material-symbols-outlined" aria-hidden="true">payments</span>
                    <h2 class="bc-metric-title">Tổng doanh thu</h2>
                    <p class="bc-metric-value"><%: Tien(KetQua.DoanhThu) %></p>
                    <p class="bc-metric-note"><%: SoSanhDoanhThu() %></p>
                    <p class="bc-metric-note"><%: So(KetQua.SoDonDaTra) %> đơn đã thanh toán trong kỳ</p>
                    <% if (KetQua.SoDonThieuNgayTra > 0) { %>
                        <p class="bc-metric-note text-amber-800"><%: So(KetQua.SoDonThieuNgayTra) %> đơn tạo trong kỳ thiếu ngày thanh toán và chưa được tính vào doanh thu.</p>
                    <% } %>
                </article>
                <article class="bc-card">
                    <span class="bc-metric-icon material-symbols-outlined" aria-hidden="true">receipt_long</span>
                    <h2 class="bc-metric-title">Tổng số đơn hàng</h2>
                    <p class="bc-metric-value"><%: So(KetQua.SoDon) %></p>
                    <p class="bc-metric-note"><%: KetQua.SoDon == 0 ? "Không phát sinh đơn" : "Đơn tạo trong kỳ, đã loại đơn hủy" %></p>
                    <p class="bc-metric-note">TB mỗi đơn đã trả: <%: Tien(KetQua.SoDonDaTra == 0 ? 0 : KetQua.DoanhThu / KetQua.SoDonDaTra) %></p>
                </article>
                <article class="bc-card">
                    <span class="bc-metric-icon material-symbols-outlined" aria-hidden="true">table_restaurant</span>
                    <h2 class="bc-metric-title">Tỷ lệ phủ bàn hiện tại</h2>
                    <p class="bc-metric-value"><%: PhanTramPhuBan() %>%</p>
                    <p class="bc-metric-note"><%: So(KetQua.BanDangDung) %>/<%: So(KetQua.TongBan) %> bàn đang sử dụng</p>
                    <progress class="bc-progress" aria-label="Tỷ lệ phủ bàn" max="<%: Math.Max(1, KetQua.TongBan) %>" value="<%: KetQua.BanDangDung %>"></progress>
                    <p class="bc-metric-note"><%: So(KetQua.DonDangPhucVu) %> đơn đang phục vụ · <%: Tien(KetQua.TienDangPhucVu) %> chưa thu</p>
                </article>
                <article class="bc-card">
                    <span class="bc-metric-icon material-symbols-outlined" aria-hidden="true">groups</span>
                    <h2 class="bc-metric-title">Số khách trung bình mỗi đơn</h2>
                    <p class="bc-metric-value">—</p>
                    <p class="bc-metric-note">Hệ thống chưa ghi nhận số khách.</p>
                </article>
            </section>

            <section class="bc-card" aria-labelledby="bc-revenue-title">
                <div class="flex flex-wrap justify-between items-start gap-3">
                    <div>
                        <h2 id="bc-revenue-title" class="bc-section-title">Biến động doanh thu</h2>
                        <p class="bc-metric-note">Theo <%: Khoang.TheoGio ? "giờ" : (Khoang.NgayMoiNhom == 1 ? "ngày" : "nhóm " + Khoang.NgayMoiNhom + " ngày") %> thanh toán</p>
                    </div>
                    <p class="text-sm font-bold text-primary">Tổng cộng <%: Tien(KetQua.DoanhThu) %></p>
                </div>
                <% if (KetQua.SoDonDaTra == 0) { %>
                    <p class="bc-empty">Không có đơn đã thanh toán trong kỳ.</p>
                <% } else { %>
                    <div id="bc-chart-legend" class="flex flex-wrap gap-x-4 gap-y-1 text-xs mt-4" aria-label="Chú giải"></div>
                    <div class="bc-chart-wrap">
                        <canvas id="bc-revenue-chart" tabindex="0" aria-label="Biểu đồ doanh thu. Dùng mũi tên trái hoặc phải để xem từng mốc." aria-describedby="bc-chart-detail"></canvas>
                        <div id="bc-chart-tooltip" class="bc-chart-tooltip" aria-hidden="true" hidden></div>
                    </div>
                    <p id="bc-chart-detail" class="bc-metric-note bc-chart-detail" aria-live="polite">Di chuột, chạm hoặc dùng phím mũi tên để xem doanh thu từng mốc.</p>
                    <script type="application/json" id="bc-chart-data"><%= DuLieuBieuDo() %></script>
                <% } %>
            </section>

            <div class="grid grid-cols-1 xl:grid-cols-[minmax(0,3fr)_minmax(0,2fr)] gap-6 items-start">
                <section class="bc-card" aria-labelledby="bc-top-title">
                    <h2 id="bc-top-title" class="bc-section-title"><%: KetQua.HienThiMonChoThanhToan ? "Top 10 món được gọi" : "Top 10 món bán chạy" %></h2>
                    <% if (KetQua.HienThiMonChoThanhToan) { %>
                        <p class="bc-metric-note">Chưa có món từ đơn đã thanh toán trong kỳ. Bảng dưới hiển thị số phần đã gọi từ đơn chờ thanh toán theo ngày tạo đơn.</p>
                    <% } else { %>
                        <p class="bc-metric-note">Theo số lượng đã bán. Doanh thu món gồm topping đi kèm, trước thuế.</p>
                    <% } %>
                    <% if (KetQua.Mon.Count == 0) { %>
                        <p class="bc-empty">Không có món bán ra từ đơn đã thanh toán trong kỳ.</p>
                    <% } else { %>
                        <div class="overflow-x-auto mt-4" tabindex="0" role="region" aria-label="<%: KetQua.HienThiMonChoThanhToan ? "Bảng món đã gọi, chờ thanh toán" : "Bảng món bán chạy" %>">
                            <table class="bc-table">
                                <thead><tr>
                                    <th scope="col">Hạng</th><th scope="col">Món</th>
                                    <th scope="col" class="bc-number"><%: KetQua.HienThiMonChoThanhToan ? "Đã gọi" : "Đã bán" %></th>
                                    <% if (!KetQua.HienThiMonChoThanhToan) { %><th scope="col" class="bc-number">Doanh thu</th><% } %>
                                </tr></thead>
                                <tbody>
                                <% for (int i = 0; i < KetQua.Mon.Count; i++) {
                                       var mon = KetQua.Mon[i];
                                       var anh = DuongDanAnh(mon.Anh); %>
                                    <tr>
                                        <td class="font-semibold text-primary"><%: i + 1 %></td>
                                        <td>
                                            <div class="flex items-center gap-2.5">
                                                <span class="bc-food-photo" aria-hidden="true">
                                                    <span class="material-symbols-outlined text-[20px]">restaurant_menu</span>
                                                    <% if (anh != null) { %><img src="<%: anh %>" alt="" loading="lazy" /><% } %>
                                                </span>
                                                <span class="font-semibold"><%: mon.Ten %></span>
                                            </div>
                                        </td>
                                        <td class="bc-number"><%: So(mon.SoLuong) %></td>
                                        <% if (!KetQua.HienThiMonChoThanhToan) { %>
                                            <td class="bc-number font-semibold"><%: Tien(mon.Tien) %></td>
                                        <% } %>
                                    </tr>
                                <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } %>
                </section>

                <section id="bao-cao-hoat-dong" class="bc-card scroll-mt-24" aria-labelledby="bc-activity-title">
                    <h2 id="bc-activity-title" class="bc-section-title">Hoạt động gần đây</h2>
                    <p class="bc-metric-note">15 ngày gần nhất tính đến hôm nay · Cập nhật khi tải trang</p>
                    <nav aria-label="Lọc hoạt động" class="flex flex-wrap gap-2 mt-4">
                        <a class="bc-filter" aria-current="<%: Loai == "all" ? "true" : "false" %>" href="<%: LienKet("all", 1) %>">Tất cả</a>
                        <a class="bc-filter" aria-current="<%: Loai == "payment" ? "true" : "false" %>" href="<%: LienKet("payment", 1) %>">Thanh toán</a>
                        <a class="bc-filter" aria-current="<%: Loai == "stock" ? "true" : "false" %>" href="<%: LienKet("stock", 1) %>">Nhập kho</a>
                    </nav>
                    <% if (KetQua.HoatDong.Count == 0) { %>
                        <p class="bc-empty"><%: Trang == 1 ? "Chưa có hoạt động phù hợp trong 15 ngày gần nhất." : "Trang này không có hoạt động." %></p>
                    <% } else { %>
                        <ul class="mt-2 divide-y divide-outline-variant/60">
                        <% foreach (var muc in KetQua.HoatDong) { %>
                            <li class="flex items-start gap-3 py-3">
                                <span class="bc-activity-icon material-symbols-outlined <%: muc.LaThanhToan ? "bg-primary-soft text-primary" : "bg-emerald-50 text-emerald-800" %>" aria-hidden="true"><%: muc.LaThanhToan ? "payments" : "inventory_2" %></span>
                                <div class="min-w-0 flex-1 break-words">
                                    <% if (muc.LaThanhToan) { %>
                                        <a data-bc-invoice href="<%: LienKetHoaDon(muc.Ma) %>" class="text-sm font-semibold text-primary hover:underline">Thanh toán HD-<%: muc.Ma %> · <%: muc.Ten %></a>
                                        <p class="bc-metric-note"><%: TenPhuongThuc(muc.PhuongThuc) %> · <%: Tien(muc.Tien.GetValueOrDefault()) %></p>
                                    <% } else { %>
                                        <p class="text-sm font-semibold">Nhập kho · <%: muc.Ten %></p>
                                        <p class="bc-metric-note"><%: muc.SoLuong.GetValueOrDefault().ToString("0.###", Vi) %> <%: muc.DonVi %> · <%: muc.Tien.HasValue ? Tien(muc.Tien.Value) : "Chưa có đơn giá nhập" %></p>
                                        <% if (!string.IsNullOrWhiteSpace(muc.NguoiNhap)) { %><p class="bc-metric-note">Người nhập: <%: muc.NguoiNhap %></p><% } %>
                                    <% } %>
                                    <time class="bc-metric-note" datetime="<%: muc.Luc.ToString("s", BatBien) %>"><%: NgayGio(muc.Luc) %></time>
                                </div>
                            </li>
                        <% } %>
                        </ul>
                    <% } %>
                    <% if (Trang > 1 || KetQua.ConHoatDong) { %>
                        <nav aria-label="Trang hoạt động" class="flex flex-wrap items-center gap-2 mt-3">
                            <% if (Trang > 1) { %><a class="bc-filter" href="<%: LienKet(Loai, Trang - 1) %>">Trang trước</a><% } %>
                            <span class="text-xs">Trang <%: So(Trang) %></span>
                            <% if (KetQua.ConHoatDong && Trang < int.MaxValue) { %><a class="bc-filter" href="<%: LienKet(Loai, Trang + 1) %>">Trang sau</a><% } %>
                        </nav>
                    <% } %>
                </section>
            </div>

            <dialog id="bc-invoice-dialog" class="bc-invoice-dialog" aria-labelledby="bc-invoice-title">
                <header class="flex items-center justify-between gap-4 border-b border-outline-variant p-4">
                    <h2 class="bc-section-title" id="bc-invoice-title">Chi tiết hóa đơn</h2>
                    <button type="button" data-bc-close class="bc-filter" aria-label="Đóng chi tiết hóa đơn" autofocus>
                        <span class="material-symbols-outlined text-[20px]" aria-hidden="true">close</span>
                    </button>
                </header>
                <p data-bc-loading role="status" class="bc-empty">Đang tải hóa đơn…</p>
                <p data-bc-receipt-error role="status" class="bc-empty" hidden>
                    Khung không tải được hóa đơn.
                    <a class="underline" target="_blank" rel="noopener">Mở hóa đơn ở tab mới</a>
                </p>
                <iframe title="Nội dung hóa đơn" hidden></iframe>
            </dialog>
        <% } %>
    </div>

    <script>
        (() => {
            "use strict";

            const period = document.getElementById("report-period");
            const dates = document.getElementById("report-dates");
            if (period && dates) {
                const updateDates = () => {
                    const custom = period.value === "custom";
                    dates.hidden = !custom;
                    dates.querySelectorAll("input").forEach(input => { input.disabled = !custom; });
                };
                period.addEventListener("change", updateDates);
                updateDates();
            }

            document.querySelectorAll(".bc-food-photo img").forEach(img => {
                img.addEventListener("error", () => img.remove());
                if (img.complete && !img.naturalWidth) img.remove();
            });

            const dialog = document.getElementById("bc-invoice-dialog");
            if (dialog && typeof dialog.showModal === "function") {
                const frame = dialog.querySelector("iframe");
                const loading = dialog.querySelector("[data-bc-loading]");
                const receiptError = dialog.querySelector("[data-bc-receipt-error]");
                let source;
                document.querySelectorAll("[data-bc-invoice]").forEach(link => {
                    link.addEventListener("click", event => {
                        if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
                        event.preventDefault();
                        source = link;
                        frame.hidden = true;
                        receiptError.hidden = true;
                        receiptError.querySelector("a").href = link.href;
                        loading.hidden = false;
                        frame.src = link.href;
                        dialog.showModal();
                    });
                });
                frame.addEventListener("load", () => {
                    if (!dialog.open) return;
                    const receiptDocument = frame.contentDocument;
                    if (receiptDocument && receiptDocument.URL === "about:blank") return;
                    loading.hidden = true;
                    frame.hidden = false;
                    receiptError.hidden = Boolean(receiptDocument && receiptDocument.querySelector("[data-receipt-ready]"));
                    if (receiptDocument) {
                        receiptDocument.addEventListener("keydown", event => {
                            if (event.key === "Escape") dialog.close();
                        });
                    }
                });
                dialog.querySelector("[data-bc-close]").addEventListener("click", () => dialog.close());
                dialog.addEventListener("click", event => {
                    if (event.target === dialog) dialog.close();
                });
                dialog.addEventListener("close", () => {
                    frame.removeAttribute("src");
                    if (source) source.focus();
                });
            }

            const canvas = document.getElementById("bc-revenue-chart");
            if (!canvas) return;
            const context = canvas.getContext("2d");
            if (!context) return;

            const { labels, totals, series } = JSON.parse(document.getElementById("bc-chart-data").textContent);
            const legend = document.getElementById("bc-chart-legend");
            const detail = document.getElementById("bc-chart-detail");
            const tooltip = document.getElementById("bc-chart-tooltip");
            const colors = ["#850024", "#176452", "#776577"];
            const axisMoney = new Intl.NumberFormat("vi-VN", { notation: "compact", maximumFractionDigits: 1 });
            const highest = Math.max(0, ...labels.map((_, i) => series.reduce((sum, item) => sum + Math.max(0, item.values[i]), 0)));
            const lowest = Math.min(0, ...labels.map((_, i) => series.reduce((sum, item) => sum + Math.min(0, item.values[i]), 0)));
            const range = highest - lowest || 1;
            const increment = 10 ** Math.max(0, Math.floor(Math.log10(range / 4)));
            const step = Math.ceil(range / 4 / increment) * increment || 1;
            const axisTop = Math.ceil(highest / step) * step || (lowest === 0 ? step : 0);
            const axisBottom = Math.floor(lowest / step) * step;
            const plotLeft = 60;
            const paddingRight = 12;
            let selected = -1;

            series.forEach((item, i) => {
                const label = document.createElement("span");
                const swatch = document.createElement("span");
                swatch.className = "bc-chart-swatch";
                swatch.style.backgroundColor = colors[i];
                label.append(swatch, item.name);
                legend.append(label);
            });

            function draw() {
                const width = canvas.clientWidth;
                const height = canvas.clientHeight;
                if (width <= plotLeft + paddingRight || height <= 40) return;
                const density = window.devicePixelRatio || 1;
                canvas.width = Math.round(width * density);
                canvas.height = Math.round(height * density);
                context.setTransform(density, 0, 0, density, 0, 0);
                context.font = "11px " + getComputedStyle(canvas).fontFamily;
                const top = 12;
                const bottom = height - 30;
                const plotWidth = width - plotLeft - paddingRight;
                const slot = plotWidth / labels.length;
                const bar = Math.min(32, Math.max(1, slot * .7));
                const y = value => bottom - (value - axisBottom) * (bottom - top) / (axisTop - axisBottom);

                const tickCount = Math.round((axisTop - axisBottom) / step);
                for (let tick = 0; tick <= tickCount; tick++) {
                    const value = axisBottom + tick * step;
                    const lineY = y(value);
                    context.strokeStyle = value === 0 ? "#cbbdb6" : "#eee6e2";
                    context.beginPath();
                    context.moveTo(plotLeft, lineY);
                    context.lineTo(width - paddingRight, lineY);
                    context.stroke();
                    context.fillStyle = "#625650";
                    context.textAlign = "right";
                    context.fillText(axisMoney.format(value) + " đ", plotLeft - 6, lineY + 4, plotLeft - 9);
                }

                const labelWidth = Math.max(...labels.map(label => context.measureText(label).width));
                const labelEvery = Math.max(1, Math.ceil((labelWidth + 14) / slot));
                labels.forEach((label, i) => {
                    const x = plotLeft + slot * i;
                    if (i === selected) {
                        context.fillStyle = "#f7e8ed";
                        context.fillRect(x, top, slot, bottom - top);
                    }
                    let positive = 0;
                    let negative = 0;
                    series.forEach((item, j) => {
                        const value = item.values[i];
                        const start = value < 0 ? negative : positive;
                        const end = start + value;
                        context.fillStyle = colors[j];
                        context.fillRect(x + (slot - bar) / 2, Math.min(y(start), y(end)), bar, Math.abs(y(start) - y(end)));
                        if (value < 0) negative = end;
                        else positive = end;
                    });
                    if (i % labelEvery === 0) {
                        context.textAlign = "center";
                        context.fillStyle = "#625650";
                        const center = Math.max(labelWidth / 2, Math.min(width - labelWidth / 2, x + slot / 2));
                        context.fillText(label, center, height - 10, width);
                    }
                });
            }

            function selectBucket(index) {
                const bucket = Math.min(labels.length - 1, Math.max(0, index));
                if (bucket === selected) return;
                selected = bucket;
                const rows = series.map(item => item.name + " " + item.amounts[bucket]);
                detail.textContent = [labels[bucket], ...rows, "Tổng " + totals[bucket]].join(" · ");
                draw();
            }

            const selectPoint = event => {
                const box = canvas.getBoundingClientRect();
                const x = event.clientX - box.left;
                const chartWidth = box.width - plotLeft - paddingRight;
                const isPlot = chartWidth > 0 && x >= plotLeft && x <= box.width - paddingRight;
                tooltip.hidden = !isPlot || event.pointerType === "touch";
                if (!isPlot) return;
                selectBucket(Math.floor((x - plotLeft) * labels.length / chartWidth));
                if (!tooltip.hidden) {
                    tooltip.textContent = detail.textContent;
                    tooltip.style.left = Math.max(0, Math.min(box.width - tooltip.offsetWidth, x + 12)) + "px";
                }
            };
            canvas.addEventListener("pointermove", selectPoint);
            canvas.addEventListener("pointerdown", selectPoint);
            canvas.addEventListener("pointerleave", () => { tooltip.hidden = true; });
            canvas.addEventListener("keydown", event => {
                if (event.key !== "ArrowLeft" && event.key !== "ArrowRight") return;
                event.preventDefault();
                tooltip.hidden = true;
                selectBucket(selected + (event.key === "ArrowLeft" ? -1 : 1));
            });
            if ("ResizeObserver" in window) new ResizeObserver(draw).observe(canvas);
            else window.addEventListener("resize", draw);
            draw();
        })();
    </script>
</asp:Content>

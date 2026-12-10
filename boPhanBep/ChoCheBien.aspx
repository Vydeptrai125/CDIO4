<%@ Page Title="Chờ chế biến" Language="C#" MasterPageFile="~/boPhanBep/DashboardBep.Master" AutoEventWireup="true" CodeBehind="ChoCheBien.aspx.cs" Inherits="BunDauQR.boPhanBep.ChoCheBien" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server" />

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActions" runat="server" />

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Thanh tổng hợp nhanh + chuyển chế độ xem -->
    <section class="flex flex-col gap-3">
        <div class="flex flex-wrap items-center justify-between gap-3">
            <div role="tablist" aria-label="Chế độ hiển thị bếp"
                 class="inline-flex items-center gap-1.5 p-1.5 rounded-2xl bg-[#f2f4f6] border border-[#e6e8ea]">
                <button type="button" id="btnModeBatch" onclick="ChoCheBienPage.chonCheDo('batch')"
                        class="min-h-[42px] px-4 py-2 rounded-xl text-[14px] bg-[#881337] text-[#ffffff] font-bold shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all inline-flex items-center gap-2">
                    <span class="material-symbols-outlined text-[19px]">layers</span>
                    <span>Gom theo món (Nấu mẻ)</span>
                </button>
                <button type="button" id="btnModeTable" onclick="ChoCheBienPage.chonCheDo('table')"
                        class="min-h-[42px] px-4 py-2 rounded-xl text-[14px] text-[#574144] hover:text-[#191c1e] hover:bg-[#ffffff] font-semibold transition-all inline-flex items-center gap-2">
                    <span class="material-symbols-outlined text-[19px]">table_rows</span>
                    <span>Danh sách từng bàn</span>
                </button>
            </div>

            <div id="batchSummaryHint" class="text-[13px] font-semibold text-[#574144]"></div>
        </div>

        <!-- Thanh tổng hợp số phần theo từng món (All-Day Summary) -->
        <div id="allDaySummaryBar" class="hidden flex flex-wrap items-center gap-2 p-3 rounded-2xl bg-[#ffffff] border border-[#e6e8ea] shadow-sm"></div>
    </section>

    <!-- Chế độ 1: Gom theo món (Nấu mẻ) -->
    <section id="batchGrid" class="hidden grid grid-cols-1 lg:grid-cols-2 gap-4"></section>

    <!-- Chế độ 2: Bảng danh sách từng bàn -->
    <section id="tableSection" class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm overflow-hidden">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse min-w-[820px]">
                <thead>
                    <tr class="bg-[#f2f4f6]/80 border-b border-[#e6e8ea]">
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144] w-[165px]">BÀN</th>
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144]">MÓN</th>
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144] w-[240px]">GHI CHÚ CỦA KHÁCH</th>
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144] w-[140px]">ĐÃ CHỜ</th>
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144] text-right w-[330px]">THAO TÁC</th>
                    </tr>
                </thead>

                <!-- Khung chờ tải dữ liệu (skeleton) -->
                <tbody id="skeletonBody" class="divide-y divide-[#e6e8ea]">
                    <tr class="animate-pulse">
                        <td class="py-5 px-5"><div class="h-7 w-20 bg-[#f2f4f6] rounded-lg"></div><div class="h-3.5 w-28 bg-[#f2f4f6] rounded mt-2"></div></td>
                        <td class="py-5 px-5"><div class="h-5 w-48 bg-[#f2f4f6] rounded"></div><div class="h-4 w-36 bg-[#f2f4f6] rounded mt-2"></div></td>
                        <td class="py-5 px-5"><div class="h-5 w-36 bg-[#f2f4f6] rounded"></div></td>
                        <td class="py-5 px-5"><div class="h-8 w-20 bg-[#f2f4f6] rounded-full"></div></td>
                        <td class="py-5 px-5"><div class="flex justify-end gap-2"><div class="h-11 w-40 bg-[#f2f4f6] rounded-xl"></div><div class="h-11 w-28 bg-[#f2f4f6] rounded-xl"></div></div></td>
                    </tr>
                </tbody>

                <!-- Dữ liệu món chờ chế biến -->
                <tbody id="choCheBienBody" class="divide-y divide-[#e6e8ea] hidden"></tbody>
            </table>
        </div>
    </section>

    <!-- Trạng thái trống -->
    <section id="emptyState" class="hidden bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm py-16 px-6 text-center flex flex-col items-center justify-center gap-3">
        <div class="w-16 h-16 rounded-2xl bg-[#f2f4f6] text-[#574144] flex items-center justify-center">
            <span class="material-symbols-outlined text-[36px]">skillet</span>
        </div>
        <p class="text-[17px] font-bold tracking-tight text-[#191c1e]">
            Hiện không có món cần xử lý
        </p>
    </section>

    <!-- Chú giải màu thời gian chờ -->
    <div class="px-5 py-3.5 rounded-2xl bg-[#ffffff] border border-[#e6e8ea] flex flex-wrap items-center gap-x-6 gap-y-2 text-[13px] font-medium text-[#574144]">
        <span class="font-bold text-[#191c1e]">Chú giải thời gian chờ:</span>
        <span class="inline-flex items-center gap-2">
            <span class="w-3 h-3 rounded-full bg-emerald-600 shrink-0"></span>
            <span>Dưới 5 phút: <strong class="text-emerald-800">Bình thường</strong></span>
        </span>
        <span class="inline-flex items-center gap-2">
            <span class="w-3 h-3 rounded-full bg-amber-500 shrink-0"></span>
            <span>5–8 phút: <strong class="text-amber-800">Cần chú ý</strong></span>
        </span>
        <span class="inline-flex items-center gap-2">
            <span class="w-3 h-3 rounded-full bg-[#ba1a1a] shrink-0"></span>
            <span>Trên 8 phút: <strong class="text-[#93000a]">Khẩn cấp</strong></span>
        </span>
    </div>

    <!-- Hộp thoại xác nhận Báo hết món -->
    <div id="outOfStockModal" role="dialog" aria-modal="true" aria-labelledby="outOfStockTitle"
         class="fixed inset-0 z-50 hidden items-center justify-center p-4 bg-[#191c1e]/50 backdrop-blur-[2px]">
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-xl w-full max-w-md overflow-hidden">
            <div class="p-6">
                <div class="w-12 h-12 rounded-2xl bg-[#ffdad6] text-[#93000a] flex items-center justify-center mb-4">
                    <span class="material-symbols-outlined text-[26px]">block</span>
                </div>
                <h2 id="outOfStockTitle" class="text-[19px] font-bold tracking-tight text-[#191c1e]">
                    Báo hết món?
                </h2>
                <p class="text-[14px] text-[#574144] mt-2 leading-relaxed">
                    Món sẽ được ẩn khỏi thực đơn của khách, và các phần đang chờ chế biến sẽ bị hủy.
                </p>
            </div>

            <div class="px-6 py-4 bg-[#f2f4f6]/70 border-t border-[#e6e8ea] flex items-center justify-end gap-3">
                <button type="button" onclick="ChoCheBienPage.dongBaoHet()"
                        class="min-h-[46px] px-5 py-2.5 bg-[#f2f4f6] text-[#191c1e] hover:bg-[#eceef0] border border-[#e6e8ea] rounded-xl font-semibold text-[15px] transition-all active:scale-[0.98]">
                    Hủy
                </button>
                <button type="button" id="btnConfirmOutOfStock" onclick="ChoCheBienPage.xacNhanBaoHet()"
                        class="min-h-[46px] px-5 py-2.5 bg-[#881337] hover:bg-[#640023] text-[#ffffff] rounded-xl font-bold text-[15px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98]">
                    Xác nhận
                </button>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="ContentScripts" ContentPlaceHolderID="Scripts" runat="server">
    <script>
        window.ChoCheBienPage = (function () {
            "use strict";

            const POLL_MS = 3000;
            const MODE_KEY = "bep_che_do_xem_cho";
            let state = {
                items: [],
                lastFetchAt: Date.now(),
                isLoading: true,
                isPolling: false,
                busyIds: new Set(),
                knownItemIds: new Set(),
                pendingOutOfStock: null,
                viewMode: (function () {
                    try { return localStorage.getItem(MODE_KEY) || "batch"; } catch (e) { return "batch"; }
                })(),
                selectedDishId: 0
            };

            function chonCheDo(mode) {
                state.viewMode = mode === "table" ? "table" : "batch";
                try { localStorage.setItem(MODE_KEY, state.viewMode); } catch (e) { }
                capNhatNutCheDo();
                veBang();
            }

            function capNhatNutCheDo() {
                const btnBatch = document.getElementById("btnModeBatch");
                const btnTable = document.getElementById("btnModeTable");
                const activeCls = "min-h-[42px] px-4 py-2 rounded-xl text-[14px] bg-[#881337] text-[#ffffff] font-bold shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all inline-flex items-center gap-2";
                const idleCls = "min-h-[42px] px-4 py-2 rounded-xl text-[14px] text-[#574144] hover:text-[#191c1e] hover:bg-[#ffffff] font-semibold transition-all inline-flex items-center gap-2";
                if (btnBatch) btnBatch.className = state.viewMode === "batch" ? activeCls : idleCls;
                if (btnTable) btnTable.className = state.viewMode === "table" ? activeCls : idleCls;
            }

            function chonMonLoc(maMon) {
                state.selectedDishId = state.selectedDishId === maMon ? 0 : maMon;
                veBang();
            }

            function gomTheoMon(items) {
                const map = new Map();
                items.forEach(function (it) {
                    if (!map.has(it.maMon)) {
                        map.set(it.maMon, {
                            maMon: it.maMon,
                            tenMon: it.tenMon,
                            tram: it.tram,
                            tongPhan: 0,
                            maxWait: 0,
                            rows: []
                        });
                    }
                    const g = map.get(it.maMon);
                    g.tongPhan += Number(it.soLuong || 1);
                    if (it.soGiayDaCho > g.maxWait) g.maxWait = it.soGiayDaCho;
                    g.rows.push(it);
                });
                const groups = Array.from(map.values());
                groups.forEach(function (g) {
                    // FIFO: đặt trước xếp trước
                    g.rows.sort(function (a, b) {
                        if (b.soGiayDaCho !== a.soGiayDaCho) return b.soGiayDaCho - a.soGiayDaCho;
                        return a.maChiTiet - b.maChiTiet;
                    });
                });
                groups.sort(function (a, b) {
                    if (b.maxWait !== a.maxWait) return b.maxWait - a.maxWait;
                    return b.tongPhan - a.tongPhan;
                });
                return groups;
            }

            function veThanhTongHop(allFiltered) {
                const bar = document.getElementById("allDaySummaryBar");
                const hint = document.getElementById("batchSummaryHint");
                if (!bar) return;

                if (allFiltered.length === 0) {
                    bar.classList.add("hidden");
                    bar.innerHTML = "";
                    if (hint) hint.textContent = "";
                    return;
                }

                const groups = gomTheoMon(allFiltered);
                const totalPortions = groups.reduce(function (s, g) { return s + g.tongPhan; }, 0);
                if (hint) hint.textContent = "Tổng đang chờ: " + totalPortions + " phần (" + groups.length + " món)";

                if (state.selectedDishId && !groups.some(function (g) { return g.maMon === state.selectedDishId; })) {
                    state.selectedDishId = 0;
                }

                bar.classList.remove("hidden");
                bar.innerHTML =
                    '<span class="text-[12px] font-bold uppercase tracking-wider text-[#574144] mr-1">Tổng hợp nhanh:</span>' +
                    groups.map(function (g) {
                        const active = state.selectedDishId === g.maMon;
                        const cls = active
                            ? "px-3 py-1.5 rounded-xl bg-[#881337] text-white text-[13px] font-bold inline-flex items-center gap-1.5 transition-all"
                            : "px-3 py-1.5 rounded-xl bg-[#f7f9fb] hover:bg-[#f2f4f6] text-[#191c1e] border border-[#e6e8ea] text-[13px] font-semibold inline-flex items-center gap-1.5 transition-all";
                        const badgeCls = active
                            ? "px-2 py-0.5 rounded-full bg-[#640023] text-[#ff93a6] text-[12px] font-extrabold tabular-nums"
                            : "px-2 py-0.5 rounded-full bg-[#881337]/10 text-[#881337] text-[12px] font-extrabold tabular-nums";
                        return (
                            '<button type="button" onclick="ChoCheBienPage.chonMonLoc(' + g.maMon + ')" class="' + cls + '">' +
                                '<span>' + BepCommon.escapeHtml(g.tenMon) + '</span>' +
                                '<span class="' + badgeCls + '">' + g.tongPhan + '</span>' +
                            '</button>'
                        );
                    }).join("") +
                    (state.selectedDishId
                        ? '<button type="button" onclick="ChoCheBienPage.chonMonLoc(0)" class="px-2.5 py-1.5 rounded-xl text-[12px] font-bold text-[#881337] hover:underline">Hiện tất cả</button>'
                        : "");
            }

            function veBang() {
                const skeleton = document.getElementById("skeletonBody");
                const tbody = document.getElementById("choCheBienBody");
                const tableSection = document.getElementById("tableSection");
                const batchGrid = document.getElementById("batchGrid");
                const empty = document.getElementById("emptyState");

                capNhatNutCheDo();

                if (state.isLoading) {
                    tableSection.classList.remove("hidden");
                    skeleton.classList.remove("hidden");
                    tbody.classList.add("hidden");
                    batchGrid.classList.add("hidden");
                    empty.classList.add("hidden");
                    return;
                }

                skeleton.classList.add("hidden");

                const stationFiltered = state.items.filter(BepCommon.dungQuay);
                veThanhTongHop(stationFiltered);

                const filtered = state.selectedDishId
                    ? stationFiltered.filter(function (it) { return it.maMon === state.selectedDishId; })
                    : stationFiltered;

                const sorted = filtered.slice().sort(function (a, b) {
                    if (b.soGiayDaCho !== a.soGiayDaCho) return b.soGiayDaCho - a.soGiayDaCho;
                    return a.maChiTiet - b.maChiTiet;
                });

                if (sorted.length === 0) {
                    tbody.innerHTML = "";
                    batchGrid.innerHTML = "";
                    tableSection.classList.add("hidden");
                    batchGrid.classList.add("hidden");
                    empty.classList.remove("hidden");
                    return;
                }

                empty.classList.add("hidden");

                if (state.viewMode === "batch") {
                    tableSection.classList.add("hidden");
                    batchGrid.classList.remove("hidden");
                    veCheDoGomMon(sorted, batchGrid);
                    return;
                }

                batchGrid.classList.add("hidden");
                tableSection.classList.remove("hidden");
                tbody.classList.remove("hidden");

                tbody.innerHTML = sorted.map(function (it) {
                    const isBusy = state.busyIds.has(it.maChiTiet);
                    const waitSec = BepCommon.tinhSoGiayHienTai(it.soGiayDaCho, state.lastFetchAt);
                    const style = BepCommon.layLopThoiGianCho(waitSec);
                    const toppingHtml = (it.toppings && it.toppings.length > 0)
                        ? '<div class="text-[14px] text-[#574144] mt-1 font-medium">+ ' + BepCommon.escapeHtml(it.toppings.join(", ")) + '</div>'
                        : "";
                    const noteHtml = it.ghiChu
                        ? '<div class="inline-flex items-start gap-2 text-[15px] text-[#191c1e] font-medium">' +
                          '<span class="material-symbols-outlined text-[20px] text-[#881337] shrink-0 mt-0.5">edit_note</span>' +
                          '<span class="leading-snug">' + BepCommon.escapeHtml(it.ghiChu) + '</span></div>'
                        : '<span class="text-[15px] text-[#574144] font-medium">—</span>';

                    return (
                        '<tr class="bg-[#ffffff] hover:bg-[#f7f9fb] transition-colors">' +
                            '<td class="py-4 px-5 align-top">' +
                                '<div class="inline-flex items-center px-3 py-1 rounded-xl bg-[#f2f4f6] text-[#191c1e] text-[15px] font-bold">' + BepCommon.escapeHtml(it.tenBan) + '</div>' +
                                '<div class="text-[13px] text-[#574144] font-medium mt-1.5 leading-snug">' + BepCommon.escapeHtml(it.khuVuc) + '</div>' +
                            '</td>' +
                            '<td class="py-4 px-5 align-top">' +
                                '<div class="flex items-center gap-2 flex-wrap">' +
                                    '<span class="text-[17px] font-bold tracking-tight text-[#191c1e]">' + BepCommon.escapeHtml(it.tenMon) + '</span>' +
                                    '<span class="text-[14px] font-bold px-2.5 py-0.5 rounded-full bg-[#881337]/10 text-[#881337]">×' + it.soLuong + '</span>' +
                                '</div>' +
                                toppingHtml +
                                '<div class="text-[13px] text-[#574144] font-semibold mt-1.5">Đơn #' + it.maDonHang + '</div>' +
                            '</td>' +
                            '<td class="py-4 px-5 align-top">' + noteHtml + '</td>' +
                            '<td class="py-4 px-5 align-top">' +
                                '<span data-wait-base="' + it.soGiayDaCho + '" class="inline-flex items-center gap-2 px-3 py-1.5 rounded-full text-[15px] font-bold tabular-nums ' + style.badgeClass + '">' +
                                    '<span data-wait-dot class="w-2.5 h-2.5 rounded-full shrink-0 ' + style.dotClass + '"></span>' +
                                    '<span data-wait-text>' + BepCommon.dinhDangPhutGiay(waitSec) + '</span>' +
                                '</span>' +
                            '</td>' +
                            '<td class="py-4 px-5 align-top text-right">' +
                                '<div class="flex flex-wrap items-center justify-end gap-2">' +
                                    '<button type="button" ' + (isBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.batDau(' + it.maChiTiet + ')" ' +
                                        'class="min-h-[44px] px-4 py-2 bg-[#881337] hover:bg-[#640023] disabled:opacity-60 text-[#ffffff] rounded-xl font-bold text-[14px] inline-flex items-center gap-1.5">' +
                                        '<span class="material-symbols-outlined text-[19px]">local_fire_department</span><span>Bắt đầu nấu</span></button>' +
                                    '<button type="button" ' + (isBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.huyMon(' + it.maChiTiet + ')" ' +
                                        'class="min-h-[44px] px-3 py-2 bg-rose-50 hover:bg-rose-600 text-rose-700 hover:text-white border border-rose-200 rounded-xl font-semibold text-[13px] inline-flex items-center gap-1">' +
                                        '<span class="material-symbols-outlined text-[18px]">cancel</span><span>Hủy</span></button>' +
                                    '<button type="button" onclick="ChoCheBienPage.moBaoHet(' + it.maMon + ')" ' +
                                        'class="min-h-[44px] px-3 py-2 bg-[#ffdad6]/70 hover:bg-[#ffdad6] text-[#93000a] border border-[#ba1a1a]/25 rounded-xl font-semibold text-[13px] inline-flex items-center gap-1">' +
                                        '<span class="material-symbols-outlined text-[18px]">block</span><span>Báo hết</span></button>' +
                                '</div>' +
                            '</td>' +
                        '</tr>'
                    );
                }).join("");
            }

            function veCheDoGomMon(sorted, container) {
                const groups = gomTheoMon(sorted);
                container.innerHTML = groups.map(function (g) {
                    const maxWaitSec = BepCommon.tinhSoGiayHienTai(g.maxWait, state.lastFetchAt);
                    const maxStyle = BepCommon.layLopThoiGianCho(maxWaitSec);
                    const allIds = g.rows.map(function (r) { return r.maChiTiet; });
                    const allBusy = allIds.every(function (id) { return state.busyIds.has(id); });
                    const isDrink = g.tram === "Bar";
                    const stationPill = isDrink
                        ? '<span class="text-[11px] font-bold px-2.5 py-0.5 rounded-full bg-sky-50 text-sky-800 border border-sky-200">Quầy nước</span>'
                        : '<span class="text-[11px] font-bold px-2.5 py-0.5 rounded-full bg-amber-50 text-amber-900 border border-amber-200">Bếp nóng</span>';

                    const rowsHtml = g.rows.map(function (it) {
                        const isBusy = state.busyIds.has(it.maChiTiet);
                        const wSec = BepCommon.tinhSoGiayHienTai(it.soGiayDaCho, state.lastFetchAt);
                        const wStyle = BepCommon.layLopThoiGianCho(wSec);
                        const hasSpecial = (it.toppings && it.toppings.length > 0) || !!it.ghiChu;
                        const specialHtml = hasSpecial
                            ? '<div class="mt-1 flex flex-wrap gap-1.5">' +
                                (it.toppings && it.toppings.length > 0
                                    ? '<span class="text-[12px] font-semibold px-2 py-0.5 rounded-lg bg-amber-100/80 text-amber-950">+ ' + BepCommon.escapeHtml(it.toppings.join(", ")) + '</span>'
                                    : '') +
                                (it.ghiChu
                                    ? '<span class="text-[12px] font-bold px-2 py-0.5 rounded-lg bg-amber-100 text-amber-950 border border-amber-300">⚠ ' + BepCommon.escapeHtml(it.ghiChu) + '</span>'
                                    : '') +
                              '</div>'
                            : "";

                        return (
                            '<div class="flex items-center justify-between gap-2 py-2 px-3 rounded-xl ' + (hasSpecial ? "bg-amber-50/70 border border-amber-200" : "bg-[#f7f9fb] border border-[#e6e8ea]/80") + '">' +
                                '<div class="min-w-0 flex-1">' +
                                    '<div class="flex items-center gap-2 flex-wrap">' +
                                        '<span class="font-bold text-[14px] text-[#191c1e]">' + BepCommon.escapeHtml(it.tenBan) + '</span>' +
                                        '<span class="text-[13px] font-extrabold px-2 py-0.5 rounded-full bg-[#881337]/10 text-[#881337] tabular-nums">×' + it.soLuong + '</span>' +
                                        '<span data-wait-base="' + it.soGiayDaCho + '" class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[12px] font-bold tabular-nums ' + wStyle.badgeClass + '">' +
                                            '<span data-wait-dot class="w-1.5 h-1.5 rounded-full ' + wStyle.dotClass + '"></span>' +
                                            '<span data-wait-text>' + BepCommon.dinhDangPhutGiay(wSec) + '</span>' +
                                        '</span>' +
                                    '</div>' +
                                    specialHtml +
                                '</div>' +
                                '<div class="flex items-center gap-1.5 shrink-0">' +
                                    '<button type="button" ' + (isBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.batDau(' + it.maChiTiet + ')" ' +
                                        'class="min-h-[34px] px-2.5 py-1 rounded-lg bg-[#ffffff] hover:bg-[#881337] hover:text-white text-[#881337] border border-[#881337]/30 font-bold text-[12px] transition-all">Nhận</button>' +
                                    '<button type="button" ' + (isBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.huyMon(' + it.maChiTiet + ')" ' +
                                        'class="min-h-[34px] px-2 py-1 rounded-lg bg-rose-50 hover:bg-rose-600 text-rose-700 hover:text-white border border-rose-200 font-semibold text-[12px] transition-all">Hủy</button>' +
                                '</div>' +
                            '</div>'
                        );
                    }).join("");

                    const defaultBatch = Math.max(1, Math.min(g.tongPhan, Math.ceil(g.tongPhan / 2)));
                    const fifoControls = g.rows.length > 1
                        ? '<div class="flex items-center gap-1.5">' +
                            '<input id="fifo-cho-' + g.maMon + '" type="number" min="1" max="' + g.tongPhan + '" value="' + defaultBatch + '" ' +
                                'class="w-16 min-h-[42px] px-2 py-1 rounded-xl border border-[#d6c8c4] text-center font-bold text-[14px] text-[#191c1e]" title="Số phần nhận nấu trước (FIFO)" />' +
                            '<button type="button" ' + (allBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.nhanMeFifo(' + g.maMon + ')" ' +
                                'class="min-h-[42px] px-3 py-2 rounded-xl bg-[#f2f4f6] hover:bg-[#e6e8ea] text-[#191c1e] border border-[#d6c8c4] font-bold text-[13px] whitespace-nowrap">Nhận mẻ</button>' +
                          '</div>'
                        : "";

                    return (
                        '<article class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-5 flex flex-col justify-between gap-4">' +
                            '<div class="flex flex-col gap-3">' +
                                '<div class="flex items-start justify-between gap-2 pb-3 border-b border-[#e6e8ea]">' +
                                    '<div class="min-w-0">' +
                                        '<div class="flex items-center gap-2 flex-wrap">' +
                                            '<h2 class="text-[18px] font-extrabold text-[#191c1e] leading-snug">' + BepCommon.escapeHtml(g.tenMon) + '</h2>' +
                                            stationPill +
                                        '</div>' +
                                        '<div class="mt-1.5 flex items-center gap-2 flex-wrap">' +
                                            '<span class="text-[13px] font-extrabold px-2.5 py-0.5 rounded-full bg-[#881337] text-white tabular-nums">Tổng ' + g.tongPhan + ' phần · ' + g.rows.length + ' lượt</span>' +
                                            '<span data-wait-base="' + g.maxWait + '" class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[12px] font-bold tabular-nums ' + maxStyle.badgeClass + '">' +
                                                '<span data-wait-dot class="w-2 h-2 rounded-full ' + maxStyle.dotClass + '"></span>' +
                                                '<span data-wait-text>' + BepCommon.dinhDangPhutGiay(maxWaitSec) + '</span>' +
                                            '</span>' +
                                        '</div>' +
                                    '</div>' +
                                    '<button type="button" onclick="ChoCheBienPage.moBaoHet(' + g.maMon + ')" title="Báo hết món này" ' +
                                        'class="shrink-0 min-h-[36px] px-2.5 py-1 rounded-xl bg-[#ffdad6]/70 hover:bg-[#ffdad6] text-[#93000a] text-[12px] font-bold inline-flex items-center gap-1">' +
                                        '<span class="material-symbols-outlined text-[16px]">block</span><span>Báo hết</span>' +
                                    '</button>' +
                                '</div>' +
                                '<div class="flex flex-col gap-1.5">' + rowsHtml + '</div>' +
                            '</div>' +
                            '<div class="flex flex-wrap items-center gap-2 pt-2 border-t border-[#e6e8ea]">' +
                                fifoControls +
                                '<button type="button" ' + (allBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.batDauNhieu([' + allIds.join(",") + '])" ' +
                                    'class="flex-1 min-h-[44px] px-4 py-2 bg-[#881337] hover:bg-[#640023] disabled:opacity-60 text-[#ffffff] rounded-xl font-bold text-[14px] shadow-sm inline-flex items-center justify-center gap-1.5">' +
                                    '<span class="material-symbols-outlined text-[20px]">local_fire_department</span>' +
                                    '<span>Nhận nấu tất cả (' + g.tongPhan + ' phần)</span>' +
                                '</button>' +
                            '</div>' +
                        '</article>'
                    );
                }).join("");
            }

            async function taiDuLieu(laLanDau) {
                if (state.isPolling || (!laLanDau && state.busyIds.size > 0)) return;
                state.isPolling = true;
                try {
                    const res = await BepCommon.goiWebMethod("ChoCheBien.aspx/LayChoCheBien", {});
                    if (!res || !res.ok) {
                        BepCommon.capNhatTrangThaiKetNoi(false);
                        if (laLanDau) { state.isLoading = false; veBang(); }
                        return;
                    }

                    BepCommon.capNhatTrangThaiKetNoi(true);
                    state.lastFetchAt = Date.now();
                    state.items = Array.isArray(res.danhSach) ? res.danhSach : [];

                    let coMonMoi = false;
                    const seen = BepCommon.layDaXemIds();
                    state.items.forEach(function (it) {
                        const id = Number(it.maChiTiet);
                        if (!state.knownItemIds.has(id)) {
                            state.knownItemIds.add(id);
                            if (!laLanDau && !seen.has(id)) coMonMoi = true;
                        }
                    });

                    state.isLoading = false;
                    veBang();
                    BepCommon.capNhatSoLuongMenu(res);
                    if (coMonMoi) BepCommon.phatAmBao(false);
                } catch (e) {
                    BepCommon.capNhatTrangThaiKetNoi(false);
                    if (laLanDau) { state.isLoading = false; veBang(); }
                } finally {
                    state.isPolling = false;
                }
            }

            async function batDau(maChiTiet) {
                return batDauNhieu([maChiTiet]);
            }

            function nhanMeFifo(maMon) {
                const input = document.getElementById("fifo-cho-" + maMon);
                const targetQty = Math.max(1, parseInt(input ? input.value : "1", 10) || 1);
                const rows = state.items
                    .filter(function (it) { return it.maMon === maMon && BepCommon.dungQuay(it) && !state.busyIds.has(it.maChiTiet); })
                    .sort(function (a, b) {
                        if (b.soGiayDaCho !== a.soGiayDaCho) return b.soGiayDaCho - a.soGiayDaCho;
                        return a.maChiTiet - b.maChiTiet;
                    });
                const picked = [];
                let acc = 0;
                for (let i = 0; i < rows.length; i++) {
                    if (picked.length > 0 && acc + rows[i].soLuong > targetQty) break;
                    picked.push(rows[i].maChiTiet);
                    acc += rows[i].soLuong;
                    if (acc >= targetQty) break;
                }
                if (picked.length > 0) batDauNhieu(picked);
            }

            async function batDauNhieu(ids) {
                const validIds = (ids || []).filter(function (id) { return id > 0 && !state.busyIds.has(id); });
                if (validIds.length === 0) return;

                validIds.forEach(function (id) { state.busyIds.add(id); });
                veBang();

                try {
                    const res = validIds.length === 1
                        ? await BepCommon.goiWebMethod("ChoCheBien.aspx/BatDauCheBien", { maChiTiet: validIds[0] })
                        : await BepCommon.goiWebMethod("ChoCheBien.aspx/BatDauCheBienNhieu", { maChiTiets: validIds });
                    BepCommon.capNhatTrangThaiKetNoi(true);

                    if (res && res.ok) {
                        BepCommon.danhDauDaXem(validIds);
                        const doneSet = new Set(validIds);
                        state.items = state.items.filter(function (it) { return !doneSet.has(it.maChiTiet); });
                        BepCommon.capNhatSoLuongMenu(res);
                        BepCommon.hienThongBao(res.thongBao || "Đã nhận làm món", "thanh-cong");
                    } else {
                        if (res) BepCommon.capNhatSoLuongMenu(res);
                        BepCommon.hienThongBao((res && res.thongBao) || "Món không còn ở trạng thái chờ chế biến.", "loi");
                        taiDuLieu(false);
                    }
                } catch (e) {
                    BepCommon.capNhatTrangThaiKetNoi(false);
                    BepCommon.hienThongBao("Không thể cập nhật, vui lòng thử lại.", "loi", {
                        onRetry: function () { batDauNhieu(validIds); }
                    });
                } finally {
                    validIds.forEach(function (id) { state.busyIds.delete(id); });
                    veBang();
                }
            }

            function moBaoHet(maMon) {
                const item = state.items.find(function (it) { return it.maMon === maMon; });
                const tenMon = item ? item.tenMon : "";
                state.pendingOutOfStock = { maMon: maMon, tenMon: tenMon };
                document.getElementById("outOfStockTitle").textContent = "Báo hết món “" + tenMon + "”?";

                const modal = document.getElementById("outOfStockModal");
                modal.classList.remove("hidden");
                modal.classList.add("flex");
            }

            function dongBaoHet() {
                const modal = document.getElementById("outOfStockModal");
                modal.classList.add("hidden");
                modal.classList.remove("flex");
                state.pendingOutOfStock = null;
            }

            async function xacNhanBaoHet() {
                if (!state.pendingOutOfStock) return;
                const maMon = state.pendingOutOfStock.maMon;
                const tenMon = state.pendingOutOfStock.tenMon;
                const btn = document.getElementById("btnConfirmOutOfStock");
                if (btn) btn.disabled = true;

                try {
                    const res = await BepCommon.goiWebMethod("ChoCheBien.aspx/BaoHetMon", { maMon: maMon });
                    BepCommon.capNhatTrangThaiKetNoi(true);
                    dongBaoHet();
                    if (res && res.ok) {
                        BepCommon.capNhatSoLuongMenu(res);
                        BepCommon.hienThongBao(res.thongBao || ("Đã báo hết món “" + tenMon + "”."), "thanh-cong");
                        taiDuLieu(false);
                    } else {
                        if (res) BepCommon.capNhatSoLuongMenu(res);
                        BepCommon.hienThongBao((res && res.thongBao) || "Món đã được báo hết trước đó.", "loi");
                        taiDuLieu(false);
                    }
                } catch (e) {
                    BepCommon.capNhatTrangThaiKetNoi(false);
                    dongBaoHet();
                    BepCommon.hienThongBao("Không thể cập nhật, vui lòng thử lại.", "loi");
                } finally {
                    if (btn) btn.disabled = false;
                }
            }

            async function huyMon(maChiTiet) {
                if (state.busyIds.has(maChiTiet)) return;
                const lyDo = window.prompt("Nhập lý do hủy món (khi chưa làm):", "Khách đổi ý");
                if (lyDo === null) return;
                state.busyIds.add(maChiTiet);
                veBang();
                try {
                    const res = await BepCommon.goiWebMethod("ChoCheBien.aspx/HuyMon", { maChiTiet: maChiTiet, lyDo: lyDo });
                    BepCommon.capNhatTrangThaiKetNoi(true);
                    if (res && res.ok) {
                        state.items = state.items.filter(function (x) { return x.maChiTiet !== maChiTiet; });
                        BepCommon.capNhatSoLuongMenu(res);
                        BepCommon.hienThongBao(res.thongBao || "Đã hủy món.", "thanh-cong");
                    } else {
                        BepCommon.hienThongBao((res && res.thongBao) || "Không thể hủy món.", "loi");
                    }
                } catch (e) {
                    BepCommon.capNhatTrangThaiKetNoi(false);
                    BepCommon.hienThongBao("Không thể kết nối máy chủ.", "loi");
                } finally {
                    state.busyIds.delete(maChiTiet);
                    veBang();
                }
            }

            document.addEventListener("DOMContentLoaded", function () {
                const st = document.getElementById("kitchenStation");
                if (st) st.addEventListener("change", veBang);
                const modal = document.getElementById("outOfStockModal");
                if (modal) modal.addEventListener("click", function (e) { if (e.target === modal) dongBaoHet(); });
                document.addEventListener("keydown", function (e) { if (e.key === "Escape") dongBaoHet(); });
                window.addEventListener("online", function () {
                    BepCommon.capNhatTrangThaiKetNoi(true);
                    taiDuLieu(false);
                });

                taiDuLieu(true);
                setInterval(function () { BepCommon.capNhatDongHoMoiGiay(state.lastFetchAt); }, 1000);
                setInterval(function () { taiDuLieu(false); }, POLL_MS);
            });

            return {
                chonCheDo: chonCheDo,
                chonMonLoc: chonMonLoc,
                batDau: batDau,
                batDauNhieu: batDauNhieu,
                nhanMeFifo: nhanMeFifo,
                huyMon: huyMon,
                moBaoHet: moBaoHet,
                dongBaoHet: dongBaoHet,
                xacNhanBaoHet: xacNhanBaoHet
            };
        })();
    </script>
</asp:Content>

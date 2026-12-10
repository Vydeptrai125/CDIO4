<%@ Page Title="Món chờ phục vụ" Language="C#" MasterPageFile="~/nhanVienPhucVu/DashboardNhanVien.Master" AutoEventWireup="true" CodeBehind="ChoPhucVu.aspx.cs" Inherits="BunDauQR.nhanVienPhucVu.ChoPhucVu" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server" />

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActions" runat="server">
    <button type="button" id="btnToggleSound" onclick="ChoPhucVuPage.chuyenDoiAmBao()"
            class="min-h-[44px] px-3.5 sm:px-4 py-2 rounded-xl bg-[#ffffff] text-[#191c1e] hover:bg-[#f2f4f6] font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center gap-2 border border-[#e6e8ea] shadow-sm">
        <span id="soundIcon" class="material-symbols-outlined text-[21px] text-[#881337]">volume_up</span>
        <span>Âm báo</span>
    </button>
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Thanh bộ lọc: Nhóm món (Tất cả / Đồ ăn / Nước uống) + Khu vực -->
    <section class="flex flex-wrap items-center justify-between gap-3">
        <div id="categoryFilterBar" role="tablist" aria-label="Lọc theo nhóm món"
             class="inline-flex flex-wrap items-center gap-1.5 p-1.5 rounded-2xl bg-[#f2f4f6] border border-[#e6e8ea]">
            <button type="button" data-cat="all" onclick="ChoPhucVuPage.chonNhom('all')"
                    class="cat-tab min-h-[42px] px-4 py-2 rounded-xl text-[14px] bg-[#881337] text-[#ffffff] font-bold shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all inline-flex items-center gap-2">
                <span>Tất cả</span>
                <span id="countCatAll" class="text-[11px] font-bold px-2 py-0.5 rounded-full bg-[#640023] text-[#ff93a6] tabular-nums">0</span>
            </button>
            <button type="button" data-cat="food" onclick="ChoPhucVuPage.chonNhom('food')"
                    class="cat-tab min-h-[42px] px-4 py-2 rounded-xl text-[14px] text-[#574144] hover:text-[#191c1e] hover:bg-[#ffffff] font-semibold transition-all inline-flex items-center gap-2">
                <span class="material-symbols-outlined text-[18px] text-amber-700">restaurant</span>
                <span>Đồ ăn</span>
                <span id="countCatFood" class="text-[11px] font-bold px-2 py-0.5 rounded-full bg-[#ffffff] text-[#191c1e] tabular-nums">0</span>
            </button>
            <button type="button" data-cat="drink" onclick="ChoPhucVuPage.chonNhom('drink')"
                    class="cat-tab min-h-[42px] px-4 py-2 rounded-xl text-[14px] text-[#574144] hover:text-[#191c1e] hover:bg-[#ffffff] font-semibold transition-all inline-flex items-center gap-2">
                <span class="material-symbols-outlined text-[18px] text-sky-700">local_cafe</span>
                <span>Nước uống</span>
                <span id="countCatDrink" class="text-[11px] font-bold px-2 py-0.5 rounded-full bg-[#ffffff] text-[#191c1e] tabular-nums">0</span>
            </button>
        </div>

        <div class="flex flex-wrap items-center gap-2" id="zoneFilterBar" aria-label="Lọc theo khu vực"></div>
    </section>

    <!-- Khung chờ tải dữ liệu (skeleton) -->
    <section id="skeletonGrid" class="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-5 animate-pulse flex flex-col gap-4">
            <div class="flex items-center justify-between gap-3">
                <div class="h-7 w-32 bg-[#f2f4f6] rounded-xl"></div>
                <div class="h-6 w-24 bg-[#f2f4f6] rounded-full"></div>
            </div>
            <div class="space-y-2.5">
                <div class="h-10 w-full bg-[#f2f4f6] rounded-xl"></div>
                <div class="h-10 w-full bg-[#f2f4f6] rounded-xl"></div>
                <div class="h-10 w-full bg-[#f2f4f6] rounded-xl"></div>
            </div>
            <div class="h-12 w-full bg-[#f2f4f6] rounded-xl mt-2"></div>
        </div>
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-5 animate-pulse flex flex-col gap-4">
            <div class="flex items-center justify-between gap-3">
                <div class="h-7 w-32 bg-[#f2f4f6] rounded-xl"></div>
                <div class="h-6 w-24 bg-[#f2f4f6] rounded-full"></div>
            </div>
            <div class="space-y-2.5">
                <div class="h-10 w-full bg-[#f2f4f6] rounded-xl"></div>
                <div class="h-10 w-full bg-[#f2f4f6] rounded-xl"></div>
            </div>
            <div class="h-12 w-full bg-[#f2f4f6] rounded-xl mt-2"></div>
        </div>
    </section>

    <!-- Danh sách thẻ gom theo bàn (Giao diện 3: Tách Nước uống & Đồ ăn) -->
    <section id="cardsGrid" class="hidden grid grid-cols-1 lg:grid-cols-2 gap-4"></section>

    <details id="cancelledItems" class="hidden rounded-2xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-950">
        <summary id="cancelledSummary" class="cursor-pointer font-bold">Món đã hủy trong các bàn đang mở</summary>
        <ul id="cancelledList" class="mt-2 list-disc pl-5"></ul>
    </details>

    <!-- Trạng thái trống -->
    <section id="emptyState" class="hidden bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm py-16 px-6 text-center flex flex-col items-center justify-center gap-3">
        <div class="w-16 h-16 rounded-2xl bg-[#f2f4f6] text-[#574144] flex items-center justify-center">
            <span class="material-symbols-outlined text-[36px]">room_service</span>
        </div>
        <p class="text-[17px] font-bold tracking-tight text-[#191c1e]">
            Chưa có món nào chờ phục vụ
        </p>
    </section>
</asp:Content>

<asp:Content ID="ContentScripts" ContentPlaceHolderID="Scripts" runat="server">
    <script>
        window.ChoPhucVuPage = (function () {
            "use strict";

            const POLL_MS = 3000;
            let state = {
                items: [],
                khuVucs: [],
                selectedZone: "",
                selectedCat: "all", // all | food | drink
                isLoading: true,
                isPolling: false,
                knownIds: new Set(),
                cancelledIds: new Set(),
                newlyArrivedIds: new Set(),
                busyIds: new Set()
            };

            function laNuocUong(it) {
                return (it.tram || "") === "Bar";
            }

            function capNhatNutAmBao() {
                const btn = document.getElementById("btnToggleSound");
                const icon = document.getElementById("soundIcon");
                if (!btn || !icon) return;
                const on = PhucVuCommon.amBaoDangBat();
                if (on) {
                    icon.textContent = "volume_up";
                    icon.className = "material-symbols-outlined text-[21px] text-[#881337]";
                    btn.className = "min-h-[44px] px-3.5 sm:px-4 py-2 rounded-xl bg-[#ffffff] text-[#191c1e] hover:bg-[#f2f4f6] font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center gap-2 border border-[#e6e8ea] shadow-sm";
                    btn.setAttribute("aria-pressed", "true");
                } else {
                    icon.textContent = "volume_off";
                    icon.className = "material-symbols-outlined text-[21px] text-[#574144]";
                    btn.className = "min-h-[44px] px-3.5 sm:px-4 py-2 rounded-xl bg-[#f2f4f6] text-[#574144] hover:bg-[#eceef0] font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center gap-2 border border-[#e6e8ea]";
                    btn.setAttribute("aria-pressed", "false");
                }
            }

            function chuyenDoiAmBao() {
                const next = !PhucVuCommon.amBaoDangBat();
                PhucVuCommon.datAmBao(next);
                capNhatNutAmBao();
                if (next) {
                    PhucVuCommon.khoiTaoAudio();
                    PhucVuCommon.phatAmBao(true);
                }
            }

            function capNhatTabNhom() {
                const zoneItems = state.selectedZone
                    ? state.items.filter(function (it) { return it.khuVuc === state.selectedZone; })
                    : state.items;

                const drinkCount = zoneItems.filter(laNuocUong).length;
                const foodCount = zoneItems.length - drinkCount;

                document.getElementById("countCatAll").textContent = zoneItems.length;
                document.getElementById("countCatFood").textContent = foodCount;
                document.getElementById("countCatDrink").textContent = drinkCount;

                document.querySelectorAll(".cat-tab").forEach(function (btn) {
                    const key = btn.getAttribute("data-cat");
                    const isActive = key === state.selectedCat;
                    const badge = btn.querySelector("span[id^='countCat']");
                    if (isActive) {
                        btn.className = "cat-tab min-h-[42px] px-4 py-2 rounded-xl text-[14px] bg-[#881337] text-[#ffffff] font-bold shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all inline-flex items-center gap-2";
                        if (badge) badge.className = "text-[11px] font-bold px-2 py-0.5 rounded-full bg-[#640023] text-[#ff93a6] tabular-nums";
                    } else {
                        btn.className = "cat-tab min-h-[42px] px-4 py-2 rounded-xl text-[14px] text-[#574144] hover:text-[#191c1e] hover:bg-[#ffffff] font-semibold transition-all inline-flex items-center gap-2";
                        if (badge) badge.className = "text-[11px] font-bold px-2 py-0.5 rounded-full bg-[#ffffff] text-[#191c1e] tabular-nums";
                    }
                });
            }

            function veBoLocKhuVuc() {
                const bar = document.getElementById("zoneFilterBar");
                if (!bar) return;

                const zones = [""].concat(state.khuVucs || []);
                bar.innerHTML = zones.map(function (kv) {
                    const isActive = state.selectedZone === kv;
                    const label = kv === "" ? "Tất cả khu vực" : kv;
                    const cls = isActive
                        ? "min-h-[42px] px-3.5 py-2 rounded-xl bg-[#191c1e] text-[#ffffff] font-bold text-[13px] transition-all active:scale-[0.98]"
                        : "min-h-[42px] px-3.5 py-2 rounded-xl bg-[#ffffff] text-[#574144] hover:bg-[#f2f4f6] hover:text-[#191c1e] border border-[#e6e8ea] font-semibold text-[13px] transition-all active:scale-[0.98]";
                    return '<button type="button" data-zone="' + PhucVuCommon.escapeHtml(kv) + '" class="' + cls + '">' + PhucVuCommon.escapeHtml(label) + '</button>';
                }).join("");

                bar.querySelectorAll("button[data-zone]").forEach(function (btn) {
                    btn.onclick = function () { chonKhuVuc(btn.getAttribute("data-zone") || ""); };
                });
            }

            function chonKhuVuc(zone) {
                state.selectedZone = zone || "";
                veBoLocKhuVuc();
                capNhatTabNhom();
                veDanhSachThe();
            }

            function chonNhom(cat) {
                state.selectedCat = cat || "all";
                capNhatTabNhom();
                veDanhSachThe();
            }

            function veDongMon(it) {
                const isBusy = state.busyIds.has(it.maChiTiet);
                const isNew = state.newlyArrivedIds.has(it.maChiTiet);
                const toppingHtml = (it.toppings && it.toppings.length > 0)
                    ? '<div class="text-[12px] text-[#574144] font-medium mt-0.5">+ ' + PhucVuCommon.escapeHtml(it.toppings.join(", ")) + '</div>'
                    : "";
                const noteHtml = it.ghiChu
                    ? '<div class="mt-1 inline-flex items-center gap-1 text-[12px] font-semibold text-amber-900 bg-amber-50 border border-amber-200 px-2 py-0.5 rounded-lg">' +
                        '<span class="material-symbols-outlined text-[14px] text-amber-700">sticky_note_2</span>' +
                        '<span>' + PhucVuCommon.escapeHtml(it.ghiChu) + '</span>' +
                      '</div>'
                    : "";
                const newDot = isNew
                    ? '<span class="w-2 h-2 rounded-full bg-[#881337] animate-pulse shrink-0" title="Vừa ra món"></span>'
                    : "";

                return (
                    '<div id="row-' + it.maChiTiet + '" class="flex items-center justify-between gap-3 py-2 px-3 rounded-xl bg-[#f7f9fb] border border-[#e6e8ea]/80 transition-all">' +
                        '<div class="min-w-0 flex-1">' +
                            '<div class="flex items-center gap-2 flex-wrap">' +
                                newDot +
                                '<span class="text-[15px] font-bold text-[#191c1e] leading-snug">' + PhucVuCommon.escapeHtml(it.tenMon) + '</span>' +
                                '<span class="text-[13px] font-bold px-2 py-0.5 rounded-full bg-[#881337]/10 text-[#881337] tabular-nums">×' + it.soLuong + '</span>' +
                            '</div>' +
                            toppingHtml +
                            noteHtml +
                        '</div>' +
                        '<button type="button" ' + (isBusy ? "disabled" : "") +
                            ' onclick="ChoPhucVuPage.xacNhanPhucVu(' + it.maChiTiet + ')" ' +
                            ' title="Xác nhận đã bưng món này" ' +
                            ' class="shrink-0 min-h-[38px] px-3 py-1.5 rounded-xl bg-[#ffffff] hover:bg-emerald-50 text-emerald-800 border border-emerald-200 font-bold text-[12px] inline-flex items-center gap-1 transition-all active:scale-[0.97] disabled:opacity-50">' +
                            '<span class="material-symbols-outlined text-[17px]">check</span>' +
                            '<span>Đã bưng</span>' +
                        '</button>' +
                    '</div>'
                );
            }

            function veDanhSachThe() {
                const skeleton = document.getElementById("skeletonGrid");
                const grid = document.getElementById("cardsGrid");
                const empty = document.getElementById("emptyState");

                if (state.isLoading) {
                    skeleton.classList.remove("hidden");
                    grid.classList.add("hidden");
                    empty.classList.add("hidden");
                    return;
                }

                skeleton.classList.add("hidden");

                const filtered = state.items.filter(function (it) {
                    if (state.selectedZone && it.khuVuc !== state.selectedZone) return false;
                    if (state.selectedCat === "drink" && !laNuocUong(it)) return false;
                    if (state.selectedCat === "food" && laNuocUong(it)) return false;
                    return true;
                });

                if (filtered.length === 0) {
                    grid.innerHTML = "";
                    grid.classList.add("hidden");
                    empty.classList.remove("hidden");
                    return;
                }

                empty.classList.add("hidden");
                grid.classList.remove("hidden");

                // Gom theo bàn
                const tableMap = new Map();
                filtered.forEach(function (it) {
                    const key = it.maBan || it.tenBan;
                    if (!tableMap.has(key)) {
                        tableMap.set(key, {
                            maBan: it.maBan,
                            tenBan: it.tenBan,
                            khuVuc: it.khuVuc,
                            drinks: [],
                            foods: [],
                            allIds: [],
                            hasNew: false,
                            maxWait: 0
                        });
                    }
                    const grp = tableMap.get(key);
                    if (laNuocUong(it)) grp.drinks.push(it);
                    else grp.foods.push(it);
                    grp.allIds.push(it.maChiTiet);
                    if (state.newlyArrivedIds.has(it.maChiTiet)) grp.hasNew = true;
                    if (it.soGiayDaCho > grp.maxWait) grp.maxWait = it.soGiayDaCho;
                });

                const groups = Array.from(tableMap.values()).sort(function (a, b) {
                    if (a.hasNew !== b.hasNew) return a.hasNew ? -1 : 1;
                    if (b.maxWait !== a.maxWait) return b.maxWait - a.maxWait;
                    return (a.tenBan || "").localeCompare(b.tenBan || "", "vi");
                });

                grid.innerHTML = groups.map(function (grp) {
                    const totalItems = grp.allIds.length;
                    const allBusy = grp.allIds.every(function (id) { return state.busyIds.has(id); });
                    const cardCls = grp.hasNew
                        ? "bg-[#ffffff] rounded-2xl border-2 border-[#881337]/60 shadow-sm p-5 flex flex-col justify-between gap-4 new-card-pulse"
                        : "bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-5 flex flex-col justify-between gap-4";

                    let sectionsHtml = "";

                    // Nhóm Nước uống
                    if (grp.drinks.length > 0) {
                        const drinkIds = grp.drinks.map(function (x) { return x.maChiTiet; }).join(",");
                        sectionsHtml +=
                            '<div class="flex flex-col gap-2">' +
                                '<div class="flex items-center justify-between gap-2">' +
                                    '<span class="inline-flex items-center gap-1.5 text-[12px] font-bold uppercase tracking-wider text-sky-800 bg-sky-50 border border-sky-200 px-2.5 py-1 rounded-full">' +
                                        '<span class="material-symbols-outlined text-[15px]">local_cafe</span>' +
                                        '<span>Nước uống (' + grp.drinks.length + ')</span>' +
                                    '</span>' +
                                    (grp.drinks.length > 1 || grp.foods.length > 0
                                        ? '<button type="button" onclick="ChoPhucVuPage.xacNhanNhieu([' + drinkIds + '])" ' +
                                            'class="min-h-[34px] px-3 py-1 rounded-lg bg-sky-600 hover:bg-sky-700 text-white font-bold text-[12px] inline-flex items-center gap-1 transition-all active:scale-[0.97]">' +
                                            '<span class="material-symbols-outlined text-[15px]">done_all</span>' +
                                            '<span>Bưng nước (' + grp.drinks.length + ')</span>' +
                                          '</button>'
                                        : '') +
                                '</div>' +
                                '<div class="flex flex-col gap-1.5">' + grp.drinks.map(veDongMon).join("") + '</div>' +
                            '</div>';
                    }

                    // Nhóm Đồ ăn
                    if (grp.foods.length > 0) {
                        const foodIds = grp.foods.map(function (x) { return x.maChiTiet; }).join(",");
                        sectionsHtml +=
                            '<div class="flex flex-col gap-2">' +
                                '<div class="flex items-center justify-between gap-2">' +
                                    '<span class="inline-flex items-center gap-1.5 text-[12px] font-bold uppercase tracking-wider text-amber-900 bg-amber-50 border border-amber-200 px-2.5 py-1 rounded-full">' +
                                        '<span class="material-symbols-outlined text-[15px]">restaurant</span>' +
                                        '<span>Đồ ăn (' + grp.foods.length + ')</span>' +
                                    '</span>' +
                                    (grp.foods.length > 1 || grp.drinks.length > 0
                                        ? '<button type="button" onclick="ChoPhucVuPage.xacNhanNhieu([' + foodIds + '])" ' +
                                            'class="min-h-[34px] px-3 py-1 rounded-lg bg-amber-600 hover:bg-amber-700 text-white font-bold text-[12px] inline-flex items-center gap-1 transition-all active:scale-[0.97]">' +
                                            '<span class="material-symbols-outlined text-[15px]">done_all</span>' +
                                            '<span>Bưng đồ ăn (' + grp.foods.length + ')</span>' +
                                          '</button>'
                                        : '') +
                                '</div>' +
                                '<div class="flex flex-col gap-1.5">' + grp.foods.map(veDongMon).join("") + '</div>' +
                            '</div>';
                    }

                    const allIdsStr = grp.allIds.join(",");
                    const newBadge = grp.hasNew
                        ? '<span class="text-[11px] font-bold px-2.5 py-1 rounded-full bg-[#881337] text-[#ffffff]">Mới</span>'
                        : "";

                    return (
                        '<article class="' + cardCls + '">' +
                            '<div class="flex flex-col gap-3.5">' +
                                '<div class="flex items-start justify-between gap-3 pb-3 border-b border-[#e6e8ea]">' +
                                    '<div>' +
                                        '<div class="flex items-center gap-2">' +
                                            '<span class="inline-flex items-center px-3 py-1 rounded-xl bg-[#f2f4f6] text-[#191c1e] text-[16px] font-extrabold tracking-tight">' +
                                                PhucVuCommon.escapeHtml(grp.tenBan) +
                                            '</span>' +
                                            newBadge +
                                        '</div>' +
                                        '<div class="text-[13px] text-[#574144] font-medium mt-1">' + PhucVuCommon.escapeHtml(grp.khuVuc) + '</div>' +
                                    '</div>' +
                                    '<span class="text-[12px] font-bold px-3 py-1 rounded-full bg-emerald-50 text-emerald-800 border border-emerald-200 whitespace-nowrap">' +
                                        totalItems + ' món sẵn sàng' +
                                    '</span>' +
                                '</div>' +
                                sectionsHtml +
                            '</div>' +
                            '<button type="button" ' + (allBusy ? "disabled" : "") +
                                ' onclick="ChoPhucVuPage.xacNhanNhieu([' + allIdsStr + '])" ' +
                                ' class="w-full min-h-[46px] px-4 py-2.5 bg-[#881337] hover:bg-[#640023] disabled:opacity-60 text-[#ffffff] rounded-xl font-bold text-[15px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-2">' +
                                '<span class="material-symbols-outlined text-[21px]">check_circle</span>' +
                                '<span>Phục vụ cả bàn (' + totalItems + ' món)</span>' +
                            '</button>' +
                        '</article>'
                    );
                }).join("");
            }

            async function taiDuLieu(laLanDau) {
                if (state.isPolling || (!laLanDau && state.busyIds.size > 0)) return;
                state.isPolling = true;

                try {
                    const res = await PhucVuCommon.goiWebMethod("ChoPhucVu.aspx/LayDanhSachChoPhucVu", {});
                    if (!res || !res.ok) {
                        PhucVuCommon.capNhatTrangThaiKetNoi(false);
                        if (laLanDau) {
                            state.isLoading = false;
                            veDanhSachThe();
                        }
                        return;
                    }

                    PhucVuCommon.capNhatTrangThaiKetNoi(true);

                    const daHuy = Array.isArray(res.danhSachDaHuy) ? res.danhSachDaHuy : [];
                    document.getElementById("cancelledItems").classList.toggle("hidden", daHuy.length === 0);
                    document.getElementById("cancelledSummary").textContent = "Món đã hủy trong các bàn đang mở (" + daHuy.length + ")";
                    const noiDungHuy = daHuy.map(function (it) {
                        const li = document.createElement("li");
                        li.textContent = it.tenBan + " · " + it.tenMon + " × " + it.soLuong;
                        if (!laLanDau && !state.cancelledIds.has(it.maChiTiet)) {
                            PhucVuCommon.hienThongBao("Món đã hủy: " + li.textContent, "moi");
                        }
                        return li;
                    });
                    state.cancelledIds = new Set(daHuy.map(function (it) { return it.maChiTiet; }));
                    document.getElementById("cancelledList").replaceChildren(...noiDungHuy);

                    const danhSachMoi = Array.isArray(res.danhSach) ? res.danhSach : [];
                    if (PhucVuCommon.luuDanhSachMonDaThay) {
                        PhucVuCommon.luuDanhSachMonDaThay(danhSachMoi.map(function (it) { return it.maChiTiet; }));
                    }
                    state.khuVucs = Array.isArray(res.khuVucs) ? res.khuVucs : [];

                    if (state.selectedZone && state.khuVucs.indexOf(state.selectedZone) === -1) {
                        state.selectedZone = "";
                    }

                    const activeSet = new Set(danhSachMoi.map(function (it) { return it.maChiTiet; }));
                    Array.from(state.newlyArrivedIds).forEach(function (id) {
                        if (!activeSet.has(id)) state.newlyArrivedIds.delete(id);
                    });

                    const newArrivals = [];
                    danhSachMoi.forEach(function (it) {
                        if (!state.knownIds.has(it.maChiTiet)) {
                            state.knownIds.add(it.maChiTiet);
                            if (!laLanDau) {
                                state.newlyArrivedIds.add(it.maChiTiet);
                                newArrivals.push(it);
                            }
                        }
                    });

                    state.items = danhSachMoi;
                    state.isLoading = false;

                    PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                    veBoLocKhuVuc();
                    capNhatTabNhom();
                    veDanhSachThe();

                    if (newArrivals.length > 0) {
                        PhucVuCommon.phatAmBao(false);
                        if (newArrivals.length === 1) {
                            const it = newArrivals[0];
                            PhucVuCommon.hienThongBao(it.tenBan + " vừa có món sẵn sàng: " + it.tenMon + " ×" + it.soLuong, "moi");
                        } else {
                            const bans = Array.from(new Set(newArrivals.map(function (x) { return x.tenBan; })));
                            PhucVuCommon.hienThongBao("Vừa có " + newArrivals.length + " món mới sẵn sàng (" + bans.join(", ") + ")", "moi");
                        }
                    }
                } catch (e) {
                    PhucVuCommon.capNhatTrangThaiKetNoi(false);
                    if (laLanDau) {
                        state.isLoading = false;
                        veDanhSachThe();
                    }
                } finally {
                    state.isPolling = false;
                }
            }

            async function xacNhanPhucVu(maChiTiet) {
                return xacNhanNhieu([maChiTiet]);
            }

            async function xacNhanNhieu(ids) {
                const validIds = (ids || []).filter(function (id) { return id > 0 && !state.busyIds.has(id); });
                if (validIds.length === 0) return;

                validIds.forEach(function (id) { state.busyIds.add(id); });
                veDanhSachThe();

                try {
                    const res = validIds.length === 1
                        ? await PhucVuCommon.goiWebMethod("ChoPhucVu.aspx/XacNhanPhucVu", { maChiTiet: validIds[0] })
                        : await PhucVuCommon.goiWebMethod("ChoPhucVu.aspx/XacNhanPhucVuNhieu", { maChiTiets: validIds });
                    PhucVuCommon.capNhatTrangThaiKetNoi(true);

                    if (res && res.ok) {
                        const doneSet = new Set(validIds);
                        validIds.forEach(function (id) {
                            state.newlyArrivedIds.delete(id);
                            state.busyIds.delete(id);
                        });
                        state.items = state.items.filter(function (it) { return !doneSet.has(it.maChiTiet); });
                        PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                        PhucVuCommon.hienThongBao(res.thongBao || "Đã xác nhận phục vụ.", "thanh-cong");
                        veBoLocKhuVuc();
                        capNhatTabNhom();
                        veDanhSachThe();
                        return;
                    }

                    validIds.forEach(function (id) { state.busyIds.delete(id); });
                    if (res) PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                    PhucVuCommon.hienThongBao((res && res.thongBao) || "Không thể xác nhận phục vụ.", "loi");
                    taiDuLieu(false);
                } catch (e) {
                    validIds.forEach(function (id) { state.busyIds.delete(id); });
                    PhucVuCommon.capNhatTrangThaiKetNoi(false);
                    veDanhSachThe();
                    PhucVuCommon.hienThongBao("Không thể cập nhật, vui lòng thử lại.", "loi", {
                        onRetry: function () { xacNhanNhieu(validIds); }
                    });
                }
            }

            document.addEventListener("DOMContentLoaded", function () {
                capNhatNutAmBao();
                window.addEventListener("online", function () {
                    PhucVuCommon.capNhatTrangThaiKetNoi(true);
                    taiDuLieu(false);
                });
                taiDuLieu(true);
                setInterval(function () { taiDuLieu(false); }, POLL_MS);
            });

            return {
                chuyenDoiAmBao: chuyenDoiAmBao,
                chonKhuVuc: chonKhuVuc,
                chonNhom: chonNhom,
                xacNhanPhucVu: xacNhanPhucVu,
                xacNhanNhieu: xacNhanNhieu
            };
        })();
    </script>
</asp:Content>

<%@ Page Title="Bàn & dọn bàn" Language="C#" MasterPageFile="~/nhanVienPhucVu/DashboardNhanVien.Master" AutoEventWireup="true" CodeBehind="Ban.aspx.cs" Inherits="BunDauQR.nhanVienPhucVu.Ban" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server" />

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActions" runat="server" />

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Bộ lọc trạng thái & khu vực -->
    <section class="flex flex-col gap-3">
        <!-- Lọc theo trạng thái -->
        <div class="flex flex-wrap items-center justify-between gap-3">
            <div id="statusFilterBar" role="tablist" aria-label="Lọc theo trạng thái bàn"
                 class="inline-flex flex-wrap items-center gap-1.5 p-1.5 rounded-2xl bg-[#f2f4f6] border border-[#e6e8ea]">
                <button type="button" data-status="tat-ca" onclick="BanPage.chonTrangThai('tat-ca')"
                        class="status-tab min-h-[44px] px-4 py-2 rounded-xl text-[14px] bg-[#881337] text-[#ffffff] font-bold shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98]">
                    Tất cả (<span id="countBanAll">0</span>)
                </button>
                <button type="button" data-status="co-khach" onclick="BanPage.chonTrangThai('co-khach')"
                        class="status-tab min-h-[44px] px-4 py-2 rounded-xl text-[14px] text-[#574144] hover:text-[#191c1e] hover:bg-[#ffffff] font-semibold transition-all active:scale-[0.98]">
                    Đang có khách (<span id="countBanOccupied">0</span>)
                </button>
                <button type="button" data-status="trong" onclick="BanPage.chonTrangThai('trong')"
                        class="status-tab min-h-[44px] px-4 py-2 rounded-xl text-[14px] text-[#574144] hover:text-[#191c1e] hover:bg-[#ffffff] font-semibold transition-all active:scale-[0.98]">
                    Trống (<span id="countBanEmpty">0</span>)
                </button>
            </div>

            <button type="button" id="btnQuickCleanAll" onclick="BanPage.donNhanhTatCa()"
                    class="hidden min-h-[44px] px-4 py-2 rounded-xl bg-emerald-700 hover:bg-emerald-800 text-white font-bold text-[14px] shadow-sm inline-flex items-center gap-2 transition-all active:scale-[0.98]">
                <span class="material-symbols-outlined text-[20px]">cleaning_services</span>
                <span>Dọn nhanh (<span id="countBanReadyClean">0</span> bàn đã xong)</span>
            </button>
        </div>

        <!-- Lọc theo khu vực (lấy động từ bảng Ban) -->
        <div id="zoneFilterBar" class="flex flex-wrap items-center gap-2" aria-label="Lọc theo khu vực"></div>
    </section>

    <!-- Khung chờ tải dữ liệu (skeleton) -->
    <section id="skeletonGrid" class="grid grid-cols-2 lg:grid-cols-4 gap-3.5 sm:gap-4">
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-4 sm:p-5 animate-pulse flex flex-col gap-4">
            <div class="h-6 w-20 bg-[#f2f4f6] rounded-lg"></div>
            <div class="h-4 w-28 bg-[#f2f4f6] rounded"></div>
            <div class="h-6 w-24 bg-[#f2f4f6] rounded-full"></div>
            <div class="h-11 w-full bg-[#f2f4f6] rounded-xl mt-2"></div>
        </div>
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-4 sm:p-5 animate-pulse flex flex-col gap-4">
            <div class="h-6 w-20 bg-[#f2f4f6] rounded-lg"></div>
            <div class="h-4 w-28 bg-[#f2f4f6] rounded"></div>
            <div class="h-6 w-24 bg-[#f2f4f6] rounded-full"></div>
            <div class="h-11 w-full bg-[#f2f4f6] rounded-xl mt-2"></div>
        </div>
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-4 sm:p-5 animate-pulse flex flex-col gap-4">
            <div class="h-6 w-20 bg-[#f2f4f6] rounded-lg"></div>
            <div class="h-4 w-28 bg-[#f2f4f6] rounded"></div>
            <div class="h-6 w-24 bg-[#f2f4f6] rounded-full"></div>
            <div class="h-11 w-full bg-[#f2f4f6] rounded-xl mt-2"></div>
        </div>
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-4 sm:p-5 animate-pulse flex flex-col gap-4">
            <div class="h-6 w-20 bg-[#f2f4f6] rounded-lg"></div>
            <div class="h-4 w-28 bg-[#f2f4f6] rounded"></div>
            <div class="h-6 w-24 bg-[#f2f4f6] rounded-full"></div>
            <div class="h-11 w-full bg-[#f2f4f6] rounded-xl mt-2"></div>
        </div>
    </section>

    <!-- Lưới thẻ bàn (2 cột điện thoại, 4 cột máy tính) -->
    <section id="tablesGrid" class="hidden grid grid-cols-2 lg:grid-cols-4 gap-3.5 sm:gap-4"></section>

    <!-- Trạng thái trống -->
    <section id="emptyState" class="hidden bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm py-16 px-6 text-center flex flex-col items-center justify-center gap-3">
        <div class="w-16 h-16 rounded-2xl bg-[#f2f4f6] text-[#574144] flex items-center justify-center">
            <span class="material-symbols-outlined text-[36px]">table_restaurant</span>
        </div>
        <p class="text-[17px] font-bold tracking-tight text-[#191c1e]">
            Không có bàn nào phù hợp bộ lọc
        </p>
    </section>

    <!-- Hộp thoại xác nhận Dọn bàn -->
    <div id="cleanTableModal" role="dialog" aria-modal="true" aria-labelledby="cleanModalTitle"
         class="fixed inset-0 z-50 hidden items-center justify-center p-4 bg-[#191c1e]/50 backdrop-blur-[2px]">
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-xl w-full max-w-md overflow-hidden">
            <div class="p-6">
                <div class="w-12 h-12 rounded-2xl bg-[#881337]/10 text-[#881337] flex items-center justify-center mb-4">
                    <span class="material-symbols-outlined text-[26px]">cleaning_services</span>
                </div>
                <h2 id="cleanModalTitle" class="text-[19px] font-bold tracking-tight text-[#191c1e]">
                    Dọn bàn?
                </h2>
                <p class="text-[14px] text-[#574144] mt-2 leading-relaxed">
                    Phiên của khách cũ sẽ được đóng và bàn chuyển về trạng thái Trống.
                </p>

                <!-- Khung lỗi đỏ khi bàn chưa thanh toán -->
                <div id="cleanModalError" role="alert"
                     class="hidden mt-4 rounded-xl bg-[#ffdad6] text-[#93000a] border border-[#ba1a1a]/30 px-4 py-3 flex items-start gap-2.5">
                    <span class="material-symbols-outlined text-[20px] text-[#ba1a1a] shrink-0 mt-0.5">error</span>
                    <span id="cleanModalErrorText" class="text-[14px] font-bold leading-snug">
                        Bàn chưa thanh toán, không thể dọn bàn.
                    </span>
                </div>
            </div>

            <div class="px-6 py-4 bg-[#f2f4f6]/70 border-t border-[#e6e8ea] flex items-center justify-end gap-3">
                <button type="button" onclick="BanPage.dongDonBan()"
                        class="min-h-[46px] px-5 py-2.5 bg-[#f2f4f6] text-[#191c1e] hover:bg-[#eceef0] border border-[#e6e8ea] rounded-xl font-semibold text-[15px] transition-all active:scale-[0.98]">
                    Hủy
                </button>
                <button type="button" id="btnConfirmClean" onclick="BanPage.xacNhanDonBan()"
                        class="min-h-[46px] px-5 py-2.5 bg-[#881337] hover:bg-[#640023] disabled:opacity-60 text-[#ffffff] rounded-xl font-bold text-[15px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98]">
                    Xác nhận
                </button>
            </div>
        </div>
    </div>

    <!-- Hộp thoại Dời bàn -->
    <div id="moveTableModal" role="dialog" aria-modal="true" aria-labelledby="moveModalTitle"
         class="fixed inset-0 z-50 hidden items-center justify-center p-4 bg-[#191c1e]/50 backdrop-blur-[2px]">
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-xl w-full max-w-md overflow-hidden">
            <div class="p-6">
                <div class="w-12 h-12 rounded-2xl bg-[#881337]/10 text-[#881337] flex items-center justify-center mb-4">
                    <span class="material-symbols-outlined text-[26px]">move_up</span>
                </div>
                <h2 id="moveModalTitle" class="text-[19px] font-bold tracking-tight text-[#191c1e]">
                    Dời bàn
                </h2>
                <p class="text-[14px] text-[#574144] mt-1.5 leading-relaxed">
                    Chọn bàn đang <strong>Trống</strong> để chuyển toàn bộ món đang nấu và hóa đơn sang bàn mới.
                </p>

                <div class="mt-4">
                    <label for="moveTargetSelect" class="block text-xs font-bold uppercase tracking-wider text-[#574144] mb-1.5">Bàn đích (đang trống)</label>
                    <select id="moveTargetSelect"
                            class="w-full min-h-[46px] px-3.5 py-2.5 rounded-xl border border-[#d6c8c4] bg-white text-[15px] font-semibold text-[#191c1e] focus:outline-none focus:ring-2 focus:ring-[#881337]/30">
                    </select>
                </div>

                <div id="moveModalError" role="alert"
                     class="hidden mt-4 rounded-xl bg-[#ffdad6] text-[#93000a] border border-[#ba1a1a]/30 px-4 py-3 flex items-start gap-2.5">
                    <span class="material-symbols-outlined text-[20px] text-[#ba1a1a] shrink-0 mt-0.5">error</span>
                    <span id="moveModalErrorText" class="text-[14px] font-bold leading-snug"></span>
                </div>
            </div>

            <div class="px-6 py-4 bg-[#f2f4f6]/70 border-t border-[#e6e8ea] flex items-center justify-end gap-3">
                <button type="button" onclick="BanPage.dongDoiBan()"
                        class="min-h-[46px] px-5 py-2.5 bg-[#f2f4f6] text-[#191c1e] hover:bg-[#eceef0] border border-[#e6e8ea] rounded-xl font-semibold text-[15px] transition-all active:scale-[0.98]">
                    Hủy
                </button>
                <button type="button" id="btnConfirmMove" onclick="BanPage.xacNhanDoiBan()"
                        class="min-h-[46px] px-5 py-2.5 bg-[#881337] hover:bg-[#640023] disabled:opacity-60 text-[#ffffff] rounded-xl font-bold text-[15px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98]">
                    Xác nhận dời bàn
                </button>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="ContentScripts" ContentPlaceHolderID="Scripts" runat="server">
    <script>
        window.BanPage = (function () {
            "use strict";

            const POLL_MS = 4000;
            let state = {
                tables: [],
                khuVucs: [],
                selectedZone: "",
                selectedStatus: "tat-ca",
                isLoading: true,
                isPolling: false,
                pendingTable: null
            };

            function capNhatTabTrangThai() {
                const zoneFiltered = state.selectedZone
                    ? state.tables.filter(function (b) { return b.khuVuc === state.selectedZone; })
                    : state.tables;

                const allCount = zoneFiltered.length;
                const occCount = zoneFiltered.filter(function (b) { return b.dangCoKhach; }).length;
                const emptyCount = zoneFiltered.filter(function (b) { return !b.dangCoKhach; }).length;
                const readyCleanCount = state.tables.filter(function (b) { return b.coTheDon; }).length;

                document.getElementById("countBanAll").textContent = allCount;
                document.getElementById("countBanOccupied").textContent = occCount;
                document.getElementById("countBanEmpty").textContent = emptyCount;

                const btnQuick = document.getElementById("btnQuickCleanAll");
                const countReady = document.getElementById("countBanReadyClean");
                if (btnQuick && countReady) {
                    countReady.textContent = readyCleanCount;
                    if (readyCleanCount > 0) btnQuick.classList.remove("hidden");
                    else btnQuick.classList.add("hidden");
                }

                document.querySelectorAll(".status-tab").forEach(function (btn) {
                    const key = btn.getAttribute("data-status");
                    if (key === state.selectedStatus) {
                        btn.className = "status-tab min-h-[44px] px-4 py-2 rounded-xl text-[14px] bg-[#881337] text-[#ffffff] font-bold shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98]";
                    } else {
                        btn.className = "status-tab min-h-[44px] px-4 py-2 rounded-xl text-[14px] text-[#574144] hover:text-[#191c1e] hover:bg-[#ffffff] font-semibold transition-all active:scale-[0.98]";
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
                        ? "min-h-[44px] px-4 py-2 rounded-xl bg-[#881337] text-[#ffffff] font-bold text-[14px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98]"
                        : "min-h-[44px] px-4 py-2 rounded-xl bg-[#ffffff] text-[#574144] hover:bg-[#f2f4f6] hover:text-[#191c1e] border border-[#e6e8ea] font-semibold text-[14px] transition-all active:scale-[0.98]";
                    return '<button type="button" data-zone="' + PhucVuCommon.escapeHtml(kv) + '" class="' + cls + '">' + PhucVuCommon.escapeHtml(label) + '</button>';
                }).join("");

                bar.querySelectorAll("button[data-zone]").forEach(function (btn) {
                    btn.onclick = function () {
                        state.selectedZone = btn.getAttribute("data-zone") || "";
                        veBoLocKhuVuc();
                        capNhatTabTrangThai();
                        veLuoiBan();
                    };
                });
            }

            function chonTrangThai(statusKey) {
                state.selectedStatus = statusKey;
                capNhatTabTrangThai();
                veLuoiBan();
            }

            function veLuoiBan() {
                const skeleton = document.getElementById("skeletonGrid");
                const grid = document.getElementById("tablesGrid");
                const empty = document.getElementById("emptyState");

                if (state.isLoading) {
                    skeleton.classList.remove("hidden");
                    grid.classList.add("hidden");
                    empty.classList.add("hidden");
                    return;
                }

                skeleton.classList.add("hidden");

                let list = state.tables.slice();
                if (state.selectedZone) {
                    list = list.filter(function (b) { return b.khuVuc === state.selectedZone; });
                }
                if (state.selectedStatus === "co-khach") {
                    list = list.filter(function (b) { return b.dangCoKhach; });
                } else if (state.selectedStatus === "trong") {
                    list = list.filter(function (b) { return !b.dangCoKhach; });
                }

                if (list.length === 0) {
                    grid.innerHTML = "";
                    grid.classList.add("hidden");
                    empty.classList.remove("hidden");
                    return;
                }

                empty.classList.add("hidden");
                grid.classList.remove("hidden");

                grid.innerHTML = list.map(function (b) {
                    const statusBadge = b.dangCoKhach
                        ? '<span class="text-[11px] font-bold px-2.5 py-1 rounded-full bg-[#881337]/10 text-[#881337]">Đang có khách</span>'
                        : '<span class="text-[11px] font-bold px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-800 border border-emerald-200/80">Trống</span>';

                    let occupiedMeta = "";
                    if (b.dangCoKhach) {
                        const paymentBadge = b.chuaCoDon
                            ? '<span class="text-xs font-bold text-[#574144]">Chưa có món được gửi</span>'
                            : b.chuaThanhToan
                            ? '<span class="text-[11px] font-bold px-2.5 py-1 rounded-full bg-amber-50 text-amber-800 border border-amber-300/80">Chưa thanh toán</span>'
                            : '<span class="text-[11px] font-bold px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-800 border border-emerald-200/80">Đã thanh toán</span>';

                        const readyTextCls = b.soMonChoPhucVu > 0
                            ? "text-[#881337] font-bold"
                            : "text-[#574144] font-medium";

                        const buocTiepTheo = b.coTheDon ? "Có thể dọn bàn"
                            : !b.maPhien ? "Bàn chưa có phiên mở."
                            : b.chuaThanhToan ? "Xác nhận các hóa đơn còn chờ thanh toán."
                            : b.soMonChoCheBien > 0 ? "Bếp cần nhận làm và báo hoàn thành món."
                            : b.soMonDangCheBien > 0 ? "Chờ bếp báo hoàn thành món."
                            : "Xác nhận đã mang món ra bàn.";
                        occupiedMeta = '<div class="mt-2">' + paymentBadge + '</div>' +
                            '<ul class="mt-2 space-y-1 text-[13px] text-[#574144]">' +
                                (b.soMonChoCheBien ? '<li>' + b.soMonChoCheBien + ' món chờ chế biến</li>' : '') +
                                (b.soMonDangCheBien ? '<li>' + b.soMonDangCheBien + ' món đang chế biến</li>' : '') +
                                (b.soMonChoPhucVu ? '<li class="' + readyTextCls + '">' + b.soMonChoPhucVu + ' món sẵn sàng phục vụ</li>' : '') +
                            '</ul>' +
                            '<p class="mt-2 text-xs ' + (b.coTheDon ? 'text-emerald-800' : 'text-amber-800') + '">' + buocTiepTheo + '</p>';
                    } else {
                        occupiedMeta =
                            '<div class="mt-2.5 text-[13px] text-[#574144]">Sẵn sàng đón khách</div>';
                    }

                    const moveBtnHtml = (b.dangCoKhach && b.maPhien)
                        ? '<button type="button" onclick="BanPage.moDoiBan(' + b.maBan + ')" ' +
                            'class="w-full min-h-[44px] px-3.5 py-2.5 bg-[#fff1f3] text-[#881337] hover:bg-[#881337] hover:text-white border border-[#881337]/20 rounded-xl font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-1.5">' +
                            '<span class="material-symbols-outlined text-[19px]">move_up</span>' +
                            '<span>Dời bàn</span>' +
                          '</button>'
                        : '';

                    const btnHtml = b.coTheDon
                        ? '<button type="button" onclick="BanPage.moDonBan(' + b.maBan + ')" ' +
                            'class="w-full min-h-[44px] px-3.5 py-2.5 bg-[#f2f4f6] text-[#191c1e] hover:bg-[#eceef0] rounded-xl font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-1.5">' +
                            '<span class="material-symbols-outlined text-[19px]">cleaning_services</span>' +
                            '<span>Dọn bàn</span>' +
                          '</button>'
                        : '<button type="button" disabled ' +
                            'class="w-full min-h-[44px] px-3.5 py-2.5 bg-[#f2f4f6] text-[#574144] opacity-45 cursor-not-allowed rounded-xl font-semibold text-[14px] inline-flex items-center justify-center gap-1.5">' +
                            '<span class="material-symbols-outlined text-[19px]">cleaning_services</span>' +
                            '<span>Dọn bàn</span>' +
                          '</button>';

                    return (
                        '<article class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-4 sm:p-5 flex flex-col justify-between gap-4">' +
                            '<div>' +
                                '<div class="flex items-start justify-between gap-2 flex-wrap">' +
                                    '<h2 class="text-[18px] font-bold tracking-tight text-[#191c1e]">' + PhucVuCommon.escapeHtml(b.tenBan) + '</h2>' +
                                    statusBadge +
                                '</div>' +
                                '<div class="text-[13px] text-[#574144] font-medium mt-1">' + PhucVuCommon.escapeHtml(b.khuVuc) + '</div>' +
                                (b.maXacNhan ? '<p class="mt-2 text-sm">Mã xác nhận cho khách <strong class="font-mono tracking-wider">' +
                                    PhucVuCommon.escapeHtml(b.maXacNhan) + '</strong></p>' : '') +
                                occupiedMeta +
                            '</div>' +
                            (b.maHoaDonCho > 0
                                ? '<a href="<%= ResolveUrl("~/Admin/QuanLyThanhToan.aspx") %>?khu=phuc-vu&id=' + b.maHoaDonCho + '#chi-tiet-hoa-don" class="text-sm font-bold text-[#881337] hover:underline">Mở hóa đơn chờ thanh toán</a>'
                                : "") +
                            (b.soMonChoPhucVu
                                ? '<a href="<%= ResolveUrl("~/nhanVienPhucVu/ChoPhucVu.aspx") %>" class="text-sm font-bold text-[#881337] hover:underline">Mở món chờ phục vụ</a>'
                                : "") +
                            '<a href="<%= ResolveUrl("~/KH/Menu.aspx") %>?qr=' + encodeURIComponent(b.maQr) + '" class="text-sm font-bold text-[#881337] hover:underline">Gọi món cho bàn</a>' +
                            (b.coTheMoGoiMon ? '<button type="button" class="min-h-[44px] rounded-xl bg-[#881337] text-white font-bold" onclick="BanPage.moGoiMon(' +
                                b.maBan + ', this)">Mở phiên gọi món</button>' : '') +
                            moveBtnHtml +
                            btnHtml +
                        '</article>'
                    );
                }).join("");
            }

            function moDoiBan(maBan) {
                const ban = state.tables.find(function (b) { return b.maBan === maBan; });
                if (!ban || !ban.dangCoKhach || !ban.maPhien) return;

                const emptyTables = state.tables.filter(function (b) { return !b.dangCoKhach && b.maBan !== maBan; });
                const sel = document.getElementById("moveTargetSelect");
                const btn = document.getElementById("btnConfirmMove");
                const errBox = document.getElementById("moveModalError");
                const errText = document.getElementById("moveModalErrorText");
                if (errBox) errBox.classList.add("hidden");

                state.pendingMoveTable = ban;
                document.getElementById("moveModalTitle").textContent = "Dời " + ban.tenBan + " sang bàn khác";

                if (emptyTables.length === 0) {
                    sel.innerHTML = '<option value="">-- Không còn bàn trống nào --</option>';
                    sel.disabled = true;
                    if (btn) btn.disabled = true;
                    if (errText) errText.textContent = "Hiện không có bàn trống nào để dời sang.";
                    if (errBox) errBox.classList.remove("hidden");
                } else {
                    sel.disabled = false;
                    if (btn) btn.disabled = false;
                    sel.innerHTML = emptyTables.map(function (t) {
                        return '<option value="' + t.maBan + '">' + PhucVuCommon.escapeHtml(t.tenBan + " • " + t.khuVuc) + '</option>';
                    }).join("");
                }

                const modal = document.getElementById("moveTableModal");
                modal.classList.remove("hidden");
                modal.classList.add("flex");
            }

            function dongDoiBan() {
                const modal = document.getElementById("moveTableModal");
                modal.classList.add("hidden");
                modal.classList.remove("flex");
                state.pendingMoveTable = null;
            }

            async function xacNhanDoiBan() {
                if (!state.pendingMoveTable) return;
                const sel = document.getElementById("moveTargetSelect");
                const maBanMoi = parseInt(sel && sel.value, 10) || 0;
                if (!maBanMoi) return;

                const btn = document.getElementById("btnConfirmMove");
                const errBox = document.getElementById("moveModalError");
                const errText = document.getElementById("moveModalErrorText");
                if (errBox) errBox.classList.add("hidden");
                if (btn) btn.disabled = true;

                try {
                    const res = await PhucVuCommon.goiWebMethod("Ban.aspx/DoiBan", {
                        maBanCu: state.pendingMoveTable.maBan,
                        maPhien: state.pendingMoveTable.maPhien,
                        maBanMoi: maBanMoi
                    });
                    PhucVuCommon.capNhatTrangThaiKetNoi(true);

                    if (res && res.ok) {
                        dongDoiBan();
                        PhucVuCommon.hienThongBao(res.thongBao || "Đã dời bàn thành công.", "thanh-cong");
                        await taiDuLieu(false);
                    } else {
                        if (errText) errText.textContent = (res && res.thongBao) || "Không thể dời bàn.";
                        if (errBox) errBox.classList.remove("hidden");
                    }
                } catch (e) {
                    PhucVuCommon.capNhatTrangThaiKetNoi(false);
                    if (errText) errText.textContent = "Không thể kết nối máy chủ. Vui lòng thử lại.";
                    if (errBox) errBox.classList.remove("hidden");
                } finally {
                    if (btn) btn.disabled = false;
                }
            }

            function moDonBan(maBan) {
                const ban = state.tables.find(function (b) { return b.maBan === maBan; });
                if (!ban || !ban.coTheDon) return;

                state.pendingTable = ban;
                document.getElementById("cleanModalTitle").textContent = "Dọn " + ban.tenBan + "?";

                const errBox = document.getElementById("cleanModalError");
                if (errBox) errBox.classList.add("hidden");

                const modal = document.getElementById("cleanTableModal");
                modal.classList.remove("hidden");
                modal.classList.add("flex");
            }

            function dongDonBan() {
                const modal = document.getElementById("cleanTableModal");
                modal.classList.add("hidden");
                modal.classList.remove("flex");
                state.pendingTable = null;
            }

            async function xacNhanDonBan() {
                if (!state.pendingTable) return;
                const maBan = state.pendingTable.maBan;
                const maPhien = state.pendingTable.maPhien;

                const btn = document.getElementById("btnConfirmClean");
                const errBox = document.getElementById("cleanModalError");
                const errText = document.getElementById("cleanModalErrorText");
                if (errBox) errBox.classList.add("hidden");
                if (btn) btn.disabled = true;

                try {
                    const res = await PhucVuCommon.goiWebMethod("Ban.aspx/DonBan", { maBan: maBan, maPhien: maPhien });
                    PhucVuCommon.capNhatTrangThaiKetNoi(true);

                    if (res && res.ok) {
                        dongDonBan();
                        const target = state.tables.find(function (b) { return b.maBan === maBan; });
                        if (target) {
                            target.trangThai = "Trong";
                            target.dangCoKhach = false;
                            target.chuaThanhToan = false;
                            target.coTheDon = false;
                            target.maHoaDonCho = 0;
                            target.soMonChoPhucVu = 0;
                            target.soMonChoCheBien = 0;
                            target.soMonDangCheBien = 0;
                        }
                        PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                        capNhatTabTrangThai();
                        veLuoiBan();
                        PhucVuCommon.hienThongBao(res.thongBao || "Dọn bàn thành công", "thanh-cong");
                    } else {
                        if (res && typeof res.soChoPhucVu === "number") {
                            PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                        }
                        if (errText) {
                            errText.textContent = (res && res.thongBao) || "Bàn chưa thanh toán, không thể dọn bàn.";
                        }
                        if (errBox) errBox.classList.remove("hidden");
                    }
                } catch (e) {
                    PhucVuCommon.capNhatTrangThaiKetNoi(false);
                    if (errText) errText.textContent = "Không thể cập nhật, vui lòng thử lại.";
                    if (errBox) errBox.classList.remove("hidden");
                } finally {
                    if (btn) btn.disabled = false;
                }
            }

            async function moGoiMon(maBan, nut) {
                nut.disabled = true;
                try {
                    const res = await PhucVuCommon.goiWebMethod("Ban.aspx/MoGoiMon", { maBan: maBan });
                    PhucVuCommon.hienThongBao(res.thongBao, res.ok ? "thanh-cong" : "loi");
                    if (res.ok) await taiDuLieu(false);
                } catch (e) {
                    PhucVuCommon.hienThongBao("Chưa mở được phiên. Vui lòng thử lại.", "loi");
                } finally {
                    nut.disabled = false;
                }
            }

            async function taiDuLieu(laLanDau) {
                if (state.isPolling) return;
                state.isPolling = true;
                try {
                    const res = await PhucVuCommon.goiWebMethod("Ban.aspx/LayDanhSachBan", {});
                    if (!res || !res.ok) {
                        PhucVuCommon.capNhatTrangThaiKetNoi(false);
                        if (laLanDau) {
                            state.isLoading = false;
                            veLuoiBan();
                        }
                        return;
                    }

                    PhucVuCommon.capNhatTrangThaiKetNoi(true);
                    state.tables = Array.isArray(res.danhSachBan) ? res.danhSachBan : [];
                    state.khuVucs = Array.isArray(res.khuVucs) ? res.khuVucs : [];

                    if (state.selectedZone && state.khuVucs.indexOf(state.selectedZone) === -1) {
                        state.selectedZone = "";
                    }

                    state.isLoading = false;
                    PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                    veBoLocKhuVuc();
                    capNhatTabTrangThai();
                    veLuoiBan();
                } catch (e) {
                    PhucVuCommon.capNhatTrangThaiKetNoi(false);
                    if (laLanDau) {
                        state.isLoading = false;
                        veLuoiBan();
                    }
                } finally {
                    state.isPolling = false;
                }
            }

            document.addEventListener("DOMContentLoaded", function () {
                const modal = document.getElementById("cleanTableModal");
                if (modal) {
                    modal.addEventListener("click", function (e) {
                        if (e.target === modal) dongDonBan();
                    });
                }

                const moveModal = document.getElementById("moveTableModal");
                if (moveModal) {
                    moveModal.addEventListener("click", function (e) {
                        if (e.target === moveModal) dongDoiBan();
                    });
                }

                document.addEventListener("keydown", function (e) {
                    if (e.key === "Escape") { dongDonBan(); dongDoiBan(); }
                });

                window.addEventListener("online", function () {
                    PhucVuCommon.capNhatTrangThaiKetNoi(true);
                    taiDuLieu(false);
                });

                taiDuLieu(true);
                setInterval(function () { taiDuLieu(false); }, POLL_MS);
            });

            async function donNhanhTatCa() {
                const readyCount = state.tables.filter(function (b) { return b.coTheDon; }).length;
                if (readyCount <= 0) return;
                if (!window.confirm("Xác nhận dọn nhanh tất cả " + readyCount + " bàn đã thanh toán xong?")) return;

                const btn = document.getElementById("btnQuickCleanAll");
                if (btn) btn.disabled = true;
                try {
                    const res = await PhucVuCommon.goiWebMethod("Ban.aspx/DonTatCaBanDaXong", {});
                    PhucVuCommon.capNhatTrangThaiKetNoi(true);
                    if (res && res.ok) {
                        PhucVuCommon.hienThongBao(res.thongBao || "Đã dọn nhanh bàn xong.", "thanhcong");
                        if (typeof res.soChoPhucVu === "number") PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                        await taiDuLieu(false);
                    } else {
                        PhucVuCommon.hienThongBao((res && res.thongBao) || "Không thể dọn nhanh bàn.", "loi");
                    }
                } catch (e) {
                    PhucVuCommon.capNhatTrangThaiKetNoi(false);
                    PhucVuCommon.hienThongBao("Mất kết nối, không thể dọn nhanh bàn.", "loi");
                } finally {
                    if (btn) btn.disabled = false;
                }
            }

            return {
                moGoiMon: moGoiMon,
                chonTrangThai: chonTrangThai,
                moDonBan: moDonBan,
                dongDonBan: dongDonBan,
                xacNhanDonBan: xacNhanDonBan,
                donNhanhTatCa: donNhanhTatCa,
                moDoiBan: moDoiBan,
                dongDoiBan: dongDoiBan,
                xacNhanDoiBan: xacNhanDoiBan
            };
        })();
    </script>
</asp:Content>

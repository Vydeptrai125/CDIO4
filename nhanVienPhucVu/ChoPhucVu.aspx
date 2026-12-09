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
    <!-- Bộ lọc khu vực dạng nhãn (lấy động từ bảng Ban) -->
    <section class="flex flex-wrap items-center gap-2" id="zoneFilterBar" aria-label="Lọc theo khu vực">
        <button type="button" onclick="ChoPhucVuPage.chonKhuVuc('')"
                class="min-h-[44px] px-4 py-2 rounded-xl bg-[#881337] text-[#ffffff] font-bold text-[14px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98]">
            Tất cả
        </button>
    </section>

    <!-- Khung chờ tải dữ liệu (skeleton) -->
    <section id="skeletonGrid" class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-5 animate-pulse flex flex-col gap-4">
            <div class="flex items-start justify-between gap-3">
                <div>
                    <div class="h-7 w-24 bg-[#f2f4f6] rounded-xl"></div>
                    <div class="h-4 w-32 bg-[#f2f4f6] rounded mt-2"></div>
                </div>
                <div class="h-6 w-28 bg-[#f2f4f6] rounded-full"></div>
            </div>
            <div>
                <div class="h-6 w-48 bg-[#f2f4f6] rounded"></div>
                <div class="h-4 w-36 bg-[#f2f4f6] rounded mt-2"></div>
                <div class="h-4 w-24 bg-[#f2f4f6] rounded mt-2"></div>
            </div>
            <div class="h-12 w-full bg-[#f2f4f6] rounded-xl mt-auto"></div>
        </div>
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-5 animate-pulse flex flex-col gap-4">
            <div class="flex items-start justify-between gap-3">
                <div>
                    <div class="h-7 w-24 bg-[#f2f4f6] rounded-xl"></div>
                    <div class="h-4 w-28 bg-[#f2f4f6] rounded mt-2"></div>
                </div>
                <div class="h-6 w-28 bg-[#f2f4f6] rounded-full"></div>
            </div>
            <div>
                <div class="h-6 w-44 bg-[#f2f4f6] rounded"></div>
                <div class="h-4 w-32 bg-[#f2f4f6] rounded mt-2"></div>
            </div>
            <div class="h-12 w-full bg-[#f2f4f6] rounded-xl mt-auto"></div>
        </div>
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm p-5 animate-pulse hidden xl:flex flex-col gap-4">
            <div class="flex items-start justify-between gap-3">
                <div>
                    <div class="h-7 w-24 bg-[#f2f4f6] rounded-xl"></div>
                    <div class="h-4 w-36 bg-[#f2f4f6] rounded mt-2"></div>
                </div>
                <div class="h-6 w-28 bg-[#f2f4f6] rounded-full"></div>
            </div>
            <div>
                <div class="h-6 w-40 bg-[#f2f4f6] rounded"></div>
                <div class="h-4 w-28 bg-[#f2f4f6] rounded mt-2"></div>
            </div>
            <div class="h-12 w-full bg-[#f2f4f6] rounded-xl mt-auto"></div>
        </div>
    </section>

    <!-- Danh sách thẻ món chờ phục vụ -->
    <section id="cardsGrid" class="hidden grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4"></section>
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
                isLoading: true,
                isPolling: false,
                knownIds: new Set(),
                cancelledIds: new Set(),
                newlyArrivedIds: new Set(),
                arrivalOrder: [],
                busyIds: new Set()
            };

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

            function veBoLocKhuVuc() {
                const bar = document.getElementById("zoneFilterBar");
                if (!bar) return;

                const zones = [""].concat(state.khuVucs || []);
                bar.innerHTML = zones.map(function (kv) {
                    const isActive = state.selectedZone === kv;
                    const count = kv === ""
                        ? state.items.length
                        : state.items.filter(function (it) { return it.khuVuc === kv; }).length;
                    const label = kv === "" ? "Tất cả" : kv;

                    const cls = isActive
                        ? "min-h-[44px] px-4 py-2 rounded-xl bg-[#881337] text-[#ffffff] font-bold text-[14px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98] inline-flex items-center gap-2"
                        : "min-h-[44px] px-4 py-2 rounded-xl bg-[#ffffff] text-[#574144] hover:bg-[#f2f4f6] hover:text-[#191c1e] border border-[#e6e8ea] font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center gap-2";

                    const badgeCls = isActive
                        ? "text-[11px] font-bold px-2 py-0.5 rounded-full bg-[#640023] text-[#ff93a6] tabular-nums"
                        : "text-[11px] font-bold px-2 py-0.5 rounded-full bg-[#f2f4f6] text-[#191c1e] tabular-nums";

                    return (
                        '<button type="button" data-zone="' + PhucVuCommon.escapeHtml(kv) + '" class="' + cls + '">' +
                            '<span>' + PhucVuCommon.escapeHtml(label) + '</span>' +
                            '<span class="' + badgeCls + '">' + count + '</span>' +
                        '</button>'
                    );
                }).join("");

                bar.querySelectorAll("button[data-zone]").forEach(function (btn) {
                    btn.onclick = function () {
                        chonKhuVuc(btn.getAttribute("data-zone") || "");
                    };
                });
            }

            function chonKhuVuc(kv) {
                state.selectedZone = kv;
                veBoLocKhuVuc();
                veDanhSachThe();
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

                let filtered = state.selectedZone
                    ? state.items.filter(function (it) { return it.khuVuc === state.selectedZone; })
                    : state.items.slice();

                // Đưa các món mới báo từ bếp lên đầu danh sách
                filtered.sort(function (a, b) {
                    const aNew = state.newlyArrivedIds.has(a.maChiTiet);
                    const bNew = state.newlyArrivedIds.has(b.maChiTiet);
                    if (aNew !== bNew) return aNew ? -1 : 1;
                    if (aNew && bNew) {
                        return state.arrivalOrder.indexOf(b.maChiTiet) - state.arrivalOrder.indexOf(a.maChiTiet);
                    }
                    return a.tenBan.localeCompare(b.tenBan, "vi", { numeric: true }) || a.maChiTiet - b.maChiTiet;
                });

                if (filtered.length === 0) {
                    grid.innerHTML = "";
                    grid.classList.add("hidden");
                    empty.classList.remove("hidden");
                    return;
                }

                empty.classList.add("hidden");
                grid.classList.remove("hidden");

                grid.innerHTML = filtered.map(function (it) {
                    const isNew = state.newlyArrivedIds.has(it.maChiTiet);
                    const isBusy = state.busyIds.has(it.maChiTiet);

                    const cardBorder = isNew
                        ? "border-2 border-[#881337] new-card-pulse"
                        : "border border-[#e6e8ea]";

                    const newBadgeHtml = isNew
                        ? '<span class="text-[11px] font-bold px-2.5 py-1 rounded-full bg-[#881337] text-[#ffffff]">Mới</span>'
                        : "";

                    const toppingHtml = (it.toppings && it.toppings.length > 0)
                        ? '<div class="text-[14px] text-[#574144] font-medium mt-1.5">+ ' + PhucVuCommon.escapeHtml(it.toppings.join(", ")) + '</div>'
                        : "";

                    const noteHtml = it.ghiChu
                        ? '<div class="mt-2.5 px-3 py-2 rounded-xl bg-[#f2f4f6] inline-flex items-start gap-2 text-[14px] text-[#191c1e] font-medium w-full">' +
                          '<span class="material-symbols-outlined text-[19px] text-[#881337] shrink-0 mt-0.5">edit_note</span>' +
                          '<span class="leading-snug">' + PhucVuCommon.escapeHtml(it.ghiChu) + '</span>' +
                          '</div>'
                        : "";

                    return (
                        '<article id="card-' + it.maChiTiet + '" class="bg-[#ffffff] rounded-2xl ' + cardBorder + ' shadow-sm p-5 flex flex-col justify-between gap-4 transition-all duration-200">' +
                            '<div class="flex flex-col gap-3">' +
                                '<div class="flex items-start justify-between gap-2">' +
                                    '<div class="min-w-0">' +
                                        '<div class="inline-flex items-center px-3 py-1 rounded-xl bg-[#f2f4f6] text-[#191c1e] text-[15px] font-bold">' +
                                            PhucVuCommon.escapeHtml(it.tenBan) +
                                        '</div>' +
                                        '<div class="text-[13px] text-[#574144] font-medium mt-1 truncate">' +
                                            PhucVuCommon.escapeHtml(it.khuVuc) +
                                        '</div>' +
                                    '</div>' +
                                    '<div class="flex items-center gap-1.5 flex-wrap justify-end shrink-0">' +
                                        newBadgeHtml +
                                        '<span class="text-[11px] font-bold px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-800 border border-emerald-200/80 whitespace-nowrap">Sẵn sàng phục vụ</span>' +
                                    '</div>' +
                                '</div>' +

                                '<div class="pt-2 border-t border-[#e6e8ea]/80">' +
                                    '<div class="flex items-center gap-2 flex-wrap">' +
                                        '<h2 class="text-[18px] font-bold tracking-tight text-[#191c1e] leading-snug">' +
                                            PhucVuCommon.escapeHtml(it.tenMon) +
                                        '</h2>' +
                                        '<span class="text-[14px] font-bold px-2.5 py-0.5 rounded-full bg-[#881337]/10 text-[#881337]">x' + it.soLuong + '</span>' +
                                    '</div>' +
                                    toppingHtml +
                                    noteHtml +
                                    '<div class="text-[13px] text-[#574144] font-semibold mt-2.5">Đơn #' + it.maDonHang + '</div>' +
                                '</div>' +
                            '</div>' +

                            '<button type="button" ' + (isBusy ? "disabled" : "") + ' onclick="ChoPhucVuPage.xacNhanPhucVu(' + it.maChiTiet + ')" ' +
                                'class="w-full min-h-[46px] px-4 py-2.5 bg-[#881337] hover:bg-[#640023] disabled:opacity-60 text-[#ffffff] rounded-xl font-bold text-[15px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-2">' +
                                '<span class="material-symbols-outlined text-[21px]">check_circle</span>' +
                                '<span>Xác nhận phục vụ</span>' +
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
                    state.khuVucs = Array.isArray(res.khuVucs) ? res.khuVucs : [];

                    // Nếu khu vực đang chọn không còn trong DB thì đặt về Tất cả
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
                                state.arrivalOrder.push(it.maChiTiet);
                                newArrivals.push(it);
                            }
                        }
                    });

                    state.items = danhSachMoi;
                    state.isLoading = false;

                    PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                    veBoLocKhuVuc();
                    veDanhSachThe();

                    if (newArrivals.length > 0) {
                        PhucVuCommon.phatAmBao(false);
                        newArrivals.slice(0, 3).forEach(function (it) {
                            PhucVuCommon.hienThongBao(
                                it.tenBan + " vừa có món sẵn sàng: " + it.tenMon + " x" + it.soLuong,
                                "moi"
                            );
                        });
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
                if (state.busyIds.has(maChiTiet)) return;
                state.busyIds.add(maChiTiet);

                const card = document.getElementById("card-" + maChiTiet);
                if (card) {
                    const btn = card.querySelector("button");
                    if (btn) btn.disabled = true;
                }

                try {
                    const res = await PhucVuCommon.goiWebMethod("ChoPhucVu.aspx/XacNhanPhucVu", { maChiTiet: maChiTiet });
                    PhucVuCommon.capNhatTrangThaiKetNoi(true);

                    if (res && res.ok) {
                        state.newlyArrivedIds.delete(maChiTiet);
                        PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                        PhucVuCommon.hienThongBao(res.thongBao || "Đã xác nhận phục vụ", "thanh-cong");

                        if (card) {
                            card.style.opacity = "0";
                            card.style.transform = "scale(0.95)";
                        }

                        setTimeout(function () {
                            state.items = state.items.filter(function (it) { return it.maChiTiet !== maChiTiet; });
                            state.busyIds.delete(maChiTiet);
                            veBoLocKhuVuc();
                            veDanhSachThe();
                        }, 220);
                        return;
                    }

                    state.busyIds.delete(maChiTiet);
                    if (res) PhucVuCommon.capNhatBadgeChoPhucVu(res.soChoPhucVu);
                    PhucVuCommon.hienThongBao((res && res.thongBao) || "Món không còn ở trạng thái sẵn sàng phục vụ.", "loi");
                    taiDuLieu(false);
                } catch (e) {
                    state.busyIds.delete(maChiTiet);
                    PhucVuCommon.capNhatTrangThaiKetNoi(false);
                    veDanhSachThe();
                    PhucVuCommon.hienThongBao("Không thể cập nhật, vui lòng thử lại.", "loi", {
                        onRetry: function () { xacNhanPhucVu(maChiTiet); }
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
                xacNhanPhucVu: xacNhanPhucVu
            };
        })();
    </script>
</asp:Content>

<%@ Page Title="Đơn mới" Language="C#" MasterPageFile="~/boPhanBep/DashboardBep.Master" AutoEventWireup="true" CodeBehind="DonMoi.aspx.cs" Inherits="BunDauQR.boPhanBep.DonMoi" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server" />

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActions" runat="server">
    <button type="button" id="btnToggleSound" onclick="DonMoiPage.chuyenDoiAmBao()"
            class="min-h-[44px] px-3.5 sm:px-4 py-2 rounded-xl bg-[#ffffff] text-[#191c1e] hover:bg-[#f2f4f6] font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center gap-2 border border-[#e6e8ea] shadow-sm">
        <span id="soundIcon" class="material-symbols-outlined text-[21px] text-[#881337]">volume_up</span>
        <span>Âm báo</span>
    </button>
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Khung thông báo nổi bật khi có đơn mới chưa xem -->
    <section id="newOrderBanner" aria-live="polite"
             class="hidden rounded-2xl bg-[#881337]/[0.08] border-2 border-[#881337]/40 px-5 py-4 shadow-sm new-order-pulse">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3.5">
            <div class="flex items-center gap-3.5 min-w-0">
                <div class="w-12 h-12 rounded-xl bg-[#881337] text-[#ffffff] flex items-center justify-center shrink-0 shadow-[0_4px_14px_rgba(136,19,55,0.25)]">
                    <span class="material-symbols-outlined icon-filled text-[26px]">notifications_active</span>
                </div>
                <div class="min-w-0">
                    <div class="flex items-center gap-2 flex-wrap">
                        <span class="text-[11px] font-bold px-2.5 py-1 rounded-full bg-[#881337] text-[#ffffff]">Mới</span>
                        <span id="newOrderBannerText" class="text-[16px] sm:text-[17px] font-bold tracking-tight text-[#640023]"></span>
                    </div>
                    <p id="newOrderBannerSub" class="text-[13px] text-[#574144] mt-0.5 hidden"></p>
                </div>
            </div>
            <button type="button" onclick="DonMoiPage.moDonMoiNhat()"
                    class="min-h-[46px] px-5 py-2.5 bg-[#881337] hover:bg-[#640023] text-[#ffffff] rounded-xl font-bold text-[15px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-2 shrink-0">
                <span>Xem chi tiết</span>
                <span class="material-symbols-outlined text-[20px]">chevron_right</span>
            </button>
        </div>
    </section>

    <!-- Danh sách các đơn mới chưa xem -->
    <section class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm overflow-hidden">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse min-w-[780px]">
                <thead>
                    <tr class="bg-[#f2f4f6]/80 border-b border-[#e6e8ea]">
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144] w-[150px]">MÃ ĐƠN</th>
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144]">BÀN &amp; KHU VỰC</th>
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144] w-[140px]">SỐ MÓN</th>
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144] w-[220px]">THỜI GIAN ĐẶT</th>
                        <th class="py-3.5 px-5 text-[12px] font-bold uppercase tracking-wider text-[#574144] text-right w-[200px]">THAO TÁC</th>
                    </tr>
                </thead>

                <!-- Khung chờ tải dữ liệu (skeleton) -->
                <tbody id="skeletonBody" class="divide-y divide-[#e6e8ea]">
                    <tr class="animate-pulse">
                        <td class="py-5 px-5"><div class="h-6 w-24 bg-[#f2f4f6] rounded-lg"></div></td>
                        <td class="py-5 px-5">
                            <div class="h-6 w-24 bg-[#f2f4f6] rounded-lg"></div>
                            <div class="h-4 w-36 bg-[#f2f4f6] rounded mt-2"></div>
                        </td>
                        <td class="py-5 px-5"><div class="h-7 w-20 bg-[#f2f4f6] rounded-full"></div></td>
                        <td class="py-5 px-5">
                            <div class="h-5 w-32 bg-[#f2f4f6] rounded"></div>
                            <div class="h-6 w-20 bg-[#f2f4f6] rounded-full mt-2"></div>
                        </td>
                        <td class="py-5 px-5"><div class="h-11 w-36 bg-[#f2f4f6] rounded-xl ml-auto"></div></td>
                    </tr>
                    <tr class="animate-pulse">
                        <td class="py-5 px-5"><div class="h-6 w-24 bg-[#f2f4f6] rounded-lg"></div></td>
                        <td class="py-5 px-5">
                            <div class="h-6 w-24 bg-[#f2f4f6] rounded-lg"></div>
                            <div class="h-4 w-32 bg-[#f2f4f6] rounded mt-2"></div>
                        </td>
                        <td class="py-5 px-5"><div class="h-7 w-20 bg-[#f2f4f6] rounded-full"></div></td>
                        <td class="py-5 px-5">
                            <div class="h-5 w-32 bg-[#f2f4f6] rounded"></div>
                            <div class="h-6 w-20 bg-[#f2f4f6] rounded-full mt-2"></div>
                        </td>
                        <td class="py-5 px-5"><div class="h-11 w-36 bg-[#f2f4f6] rounded-xl ml-auto"></div></td>
                    </tr>
                </tbody>

                <!-- Dữ liệu đơn mới -->
                <tbody id="donMoiBody" class="divide-y divide-[#e6e8ea] hidden"></tbody>
            </table>
        </div>

        <!-- Trạng thái trống -->
        <div id="emptyState" class="hidden py-16 px-6 text-center flex flex-col items-center justify-center gap-3">
            <div class="w-16 h-16 rounded-2xl bg-[#f2f4f6] text-[#574144] flex items-center justify-center">
                <span class="material-symbols-outlined text-[36px]">skillet</span>
            </div>
            <p class="text-[17px] font-bold tracking-tight text-[#191c1e]">
                Hiện không có món cần xử lý
            </p>
        </div>
    </section>

    <!-- Hộp thoại Chi tiết đơn mới -->
    <div id="orderDetailModal" role="dialog" aria-modal="true" aria-labelledby="orderDetailTitle"
         class="fixed inset-0 z-50 hidden items-center justify-center p-4 bg-[#191c1e]/50 backdrop-blur-[2px]">
        <div class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-xl w-full max-w-xl overflow-hidden">
            <div class="px-6 py-4 bg-[#640023] text-[#ffffff] flex items-center justify-between gap-3">
                <div class="flex items-center gap-3 min-w-0">
                    <span class="material-symbols-outlined icon-filled text-[24px] text-[#ff93a6]">notifications_active</span>
                    <div class="min-w-0">
                        <h2 id="orderDetailTitle" class="text-[18px] font-bold tracking-tight truncate">Chi tiết đơn</h2>
                        <p id="orderDetailTable" class="text-[13px] text-[#ff93a6] font-medium truncate"></p>
                    </div>
                </div>
                <button type="button" onclick="DonMoiPage.dongChiTiet()"
                        class="min-w-[44px] min-h-[44px] rounded-xl text-[#ffffff]/80 hover:text-[#ffffff] hover:bg-[#ffffff]/10 flex items-center justify-center transition-colors"
                        aria-label="Đóng hộp thoại">
                    <span class="material-symbols-outlined text-[22px]">close</span>
                </button>
            </div>

            <div id="orderDetailItems" class="p-6 max-h-[60vh] overflow-y-auto divide-y divide-[#e6e8ea]"></div>

            <div class="px-6 py-4 bg-[#f2f4f6]/70 border-t border-[#e6e8ea] flex justify-end">
                <button type="button" onclick="DonMoiPage.xacNhanDaXem()"
                        class="min-h-[46px] px-6 py-2.5 bg-[#881337] hover:bg-[#640023] text-[#ffffff] rounded-xl font-bold text-[15px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98] inline-flex items-center gap-2">
                    <span class="material-symbols-outlined text-[20px]">check</span>
                    <span>Đã xem</span>
                </button>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="ContentScripts" ContentPlaceHolderID="Scripts" runat="server">
    <script>
        window.DonMoiPage = (function () {
            "use strict";

            const POLL_MS = 3000;
            let state = {
                rawOrders: [],
                unseenOrders: [],
                lastFetchAt: Date.now(),
                isLoading: true,
                isPolling: false,
                knownItemIds: new Set(),
                activeModalOrderId: null,
                lastDonChoItems: []
            };

            function capNhatNutAmBao() {
                const btn = document.getElementById("btnToggleSound");
                const icon = document.getElementById("soundIcon");
                if (!btn || !icon) return;
                const on = BepCommon.amBaoDangBat();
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
                const next = !BepCommon.amBaoDangBat();
                BepCommon.datAmBao(next);
                capNhatNutAmBao();
                if (next) {
                    BepCommon.khoiTaoAudio();
                    BepCommon.phatAmBao(true);
                }
            }

            function locDonChuaXem() {
                const seen = BepCommon.layDaXemIds();
                const list = [];
                state.rawOrders.forEach(function (order) {
                    const unseenItems = (order.danhSachMon || []).filter(function (it) {
                        return BepCommon.dungQuay(it) && !seen.has(Number(it.maChiTiet));
                    });
                    if (unseenItems.length > 0) {
                        list.push({
                            maDonHang: order.maDonHang,
                            maBan: order.maBan,
                            tenBan: order.tenBan,
                            khuVuc: order.khuVuc,
                            thoiGianDat: order.thoiGianDat,
                            soGiayDaCho: order.soGiayDaCho,
                            soMon: unseenItems.length,
                            danhSachMon: unseenItems
                        });
                    }
                });
                state.unseenOrders = list;
            }

            function veGiaoDien() {
                const skeleton = document.getElementById("skeletonBody");
                const tbody = document.getElementById("donMoiBody");
                const empty = document.getElementById("emptyState");
                const banner = document.getElementById("newOrderBanner");
                const bannerText = document.getElementById("newOrderBannerText");
                const bannerSub = document.getElementById("newOrderBannerSub");

                if (state.isLoading) {
                    skeleton.classList.remove("hidden");
                    tbody.classList.add("hidden");
                    empty.classList.add("hidden");
                    banner.classList.add("hidden");
                    return;
                }

                skeleton.classList.add("hidden");
                locDonChuaXem();

                if (state.unseenOrders.length === 0) {
                    banner.classList.add("hidden");
                    tbody.innerHTML = "";
                    tbody.classList.add("hidden");
                    empty.classList.remove("hidden");
                    return;
                }

                const newest = state.unseenOrders[0];
                bannerText.textContent = "Có đơn mới #" + newest.maDonHang + " · " + newest.tenBan + " · " + newest.soMon + " món";
                if (state.unseenOrders.length > 1) {
                    bannerSub.textContent = "Còn " + (state.unseenOrders.length - 1) + " đơn mới khác chưa xem.";
                    bannerSub.classList.remove("hidden");
                } else {
                    bannerSub.classList.add("hidden");
                }
                banner.classList.remove("hidden");

                empty.classList.add("hidden");
                tbody.classList.remove("hidden");

                tbody.innerHTML = state.unseenOrders.map(function (order) {
                    const waitSec = BepCommon.tinhSoGiayHienTai(order.soGiayDaCho, state.lastFetchAt);
                    const style = BepCommon.layLopThoiGianCho(waitSec);

                    return (
                        '<tr class="bg-[#881337]/[0.05] hover:bg-[#881337]/[0.08] transition-colors">' +
                            '<td class="py-4 px-5 align-middle">' +
                                '<div class="flex items-center gap-2">' +
                                    '<span class="text-[16px] font-bold text-[#191c1e]">Đơn #' + order.maDonHang + '</span>' +
                                    '<span class="text-[11px] font-bold px-2.5 py-0.5 rounded-full bg-[#881337] text-[#ffffff]">Mới</span>' +
                                '</div>' +
                            '</td>' +
                            '<td class="py-4 px-5 align-middle">' +
                                '<div class="inline-flex items-center px-3 py-1 rounded-xl bg-[#ffffff] border border-[#e6e8ea] text-[#191c1e] text-[15px] font-bold">' +
                                    BepCommon.escapeHtml(order.tenBan) +
                                '</div>' +
                                '<div class="text-[13px] text-[#574144] font-medium mt-1">' +
                                    BepCommon.escapeHtml(order.khuVuc) +
                                '</div>' +
                            '</td>' +
                            '<td class="py-4 px-5 align-middle">' +
                                '<span class="text-[14px] font-bold px-3 py-1 rounded-full bg-[#881337]/10 text-[#881337]">' +
                                    order.soMon + ' món' +
                                '</span>' +
                            '</td>' +
                            '<td class="py-4 px-5 align-middle">' +
                                '<div class="text-[14px] font-semibold text-[#191c1e]">' + BepCommon.escapeHtml(order.thoiGianDat) + '</div>' +
                                '<div class="mt-1.5">' +
                                    '<span data-wait-base="' + order.soGiayDaCho + '" class="inline-flex items-center gap-2 px-3 py-1 rounded-full text-[14px] font-bold tabular-nums ' + style.badgeClass + '">' +
                                        '<span data-wait-dot class="w-2.5 h-2.5 rounded-full shrink-0 ' + style.dotClass + '"></span>' +
                                        '<span data-wait-text>' + BepCommon.dinhDangPhutGiay(waitSec) + '</span>' +
                                    '</span>' +
                                '</div>' +
                            '</td>' +
                            '<td class="py-4 px-5 align-middle text-right">' +
                                '<button type="button" onclick="DonMoiPage.moChiTiet(' + order.maDonHang + ')" ' +
                                    'class="min-h-[46px] px-5 py-2.5 bg-[#881337] hover:bg-[#640023] text-[#ffffff] rounded-xl font-bold text-[14px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-1.5 whitespace-nowrap">' +
                                    '<span>Xem chi tiết</span>' +
                                    '<span class="material-symbols-outlined text-[19px]">chevron_right</span>' +
                                '</button>' +
                            '</td>' +
                        '</tr>'
                    );
                }).join("");
            }

            function moChiTiet(maDonHang) {
                const order = state.unseenOrders.find(function (o) { return o.maDonHang === maDonHang; });
                if (!order) return;

                state.activeModalOrderId = maDonHang;
                document.getElementById("orderDetailTitle").textContent = "Chi tiết đơn #" + order.maDonHang;
                document.getElementById("orderDetailTable").textContent = order.tenBan + " · " + order.khuVuc + " · " + order.thoiGianDat;

                const listEl = document.getElementById("orderDetailItems");
                listEl.innerHTML = (order.danhSachMon || []).map(function (it) {
                    const toppingHtml = (it.toppings && it.toppings.length > 0)
                        ? '<div class="text-[14px] text-[#574144] mt-1 font-medium">+ ' + BepCommon.escapeHtml(it.toppings.join(", ")) + '</div>'
                        : "";
                    const noteHtml = it.ghiChu
                        ? '<div class="mt-2 inline-flex items-start gap-1.5 px-3 py-1.5 rounded-xl bg-[#f2f4f6] text-[13px] font-medium text-[#191c1e]">' +
                          '<span class="material-symbols-outlined text-[18px] text-[#881337] shrink-0 mt-0.5">edit_note</span>' +
                          '<span>' + BepCommon.escapeHtml(it.ghiChu) + '</span>' +
                          '</div>'
                        : "";

                    return (
                        '<div class="py-4 first:pt-0 last:pb-0 flex items-start justify-between gap-4">' +
                            '<div class="min-w-0">' +
                                '<div class="text-[16px] font-bold text-[#191c1e] flex items-center gap-2 flex-wrap">' +
                                    '<span>' + BepCommon.escapeHtml(it.tenMon) + '</span>' +
                                    '<span class="text-[13px] font-bold px-2.5 py-0.5 rounded-full bg-[#881337]/10 text-[#881337]">x' + it.soLuong + '</span>' +
                                '</div>' +
                                toppingHtml +
                                noteHtml +
                            '</div>' +
                        '</div>'
                    );
                }).join("");

                const modal = document.getElementById("orderDetailModal");
                modal.classList.remove("hidden");
                modal.classList.add("flex");
            }

            function moDonMoiNhat() {
                if (state.unseenOrders.length > 0) {
                    moChiTiet(state.unseenOrders[0].maDonHang);
                }
            }

            function dongChiTiet() {
                const modal = document.getElementById("orderDetailModal");
                modal.classList.add("hidden");
                modal.classList.remove("flex");
                state.activeModalOrderId = null;
            }

            function xacNhanDaXem() {
                if (state.activeModalOrderId !== null) {
                    const order = state.unseenOrders.find(function (o) { return o.maDonHang === state.activeModalOrderId; });
                    if (order) {
                        const ids = (order.danhSachMon || []).map(function (it) { return it.maChiTiet; });
                        BepCommon.danhDauDaXem(ids);
                        BepCommon.hienThongBao("Đã xác nhận xem đơn #" + order.maDonHang, "thanh-cong");
                    }
                }
                dongChiTiet();
                veGiaoDien();
                BepCommon.capNhatSoLuongMenu({ donChoItems: state.lastDonChoItems });
            }

            async function taiDuLieu(laLanDau) {
                if (state.isPolling) return;
                state.isPolling = true;
                try {
                    const res = await BepCommon.goiWebMethod("DonMoi.aspx/LayDonMoi", {});
                    if (!res || !res.ok) {
                        BepCommon.capNhatTrangThaiKetNoi(false);
                        if (laLanDau) {
                            state.isLoading = false;
                            veGiaoDien();
                        }
                        return;
                    }

                    BepCommon.capNhatTrangThaiKetNoi(true);
                    state.lastFetchAt = Date.now();
                    state.rawOrders = Array.isArray(res.danhSachDon) ? res.danhSachDon : [];
                    state.lastDonChoItems = Array.isArray(res.donChoItems) ? res.donChoItems : [];

                    const seen = BepCommon.layDaXemIds();
                    let coMonMoiVuaDen = false;

                    state.rawOrders.forEach(function (order) {
                        (order.danhSachMon || []).forEach(function (it) {
                            const id = Number(it.maChiTiet);
                            if (!state.knownItemIds.has(id)) {
                                state.knownItemIds.add(id);
                                if (!laLanDau && !seen.has(id)) {
                                    coMonMoiVuaDen = true;
                                }
                            }
                        });
                    });

                    state.isLoading = false;
                    veGiaoDien();
                    BepCommon.capNhatSoLuongMenu(res);

                    if (coMonMoiVuaDen) {
                        BepCommon.phatAmBao(false);
                        if (state.unseenOrders.length > 0) {
                            const top = state.unseenOrders[0];
                            BepCommon.hienThongBao("Có đơn mới #" + top.maDonHang + " · " + top.tenBan, "thanh-cong");
                        }
                    }
                } catch (e) {
                    BepCommon.capNhatTrangThaiKetNoi(false);
                    if (laLanDau) {
                        state.isLoading = false;
                        veGiaoDien();
                    }
                } finally {
                    state.isPolling = false;
                }
            }

            document.addEventListener("DOMContentLoaded", function () {
                capNhatNutAmBao();
                document.getElementById("kitchenStation").addEventListener("change", function () {
                    dongChiTiet();
                    locDonChuaXem();
                    veGiaoDien();
                });

                const modal = document.getElementById("orderDetailModal");
                if (modal) {
                    modal.addEventListener("click", function (e) {
                        if (e.target === modal) dongChiTiet();
                    });
                }

                document.addEventListener("keydown", function (e) {
                    if (e.key === "Escape") dongChiTiet();
                });

                window.addEventListener("online", function () {
                    BepCommon.capNhatTrangThaiKetNoi(true);
                    taiDuLieu(false);
                });

                taiDuLieu(true);
                setInterval(function () { BepCommon.capNhatDongHoMoiGiay(state.lastFetchAt); }, 1000);
                setInterval(function () { taiDuLieu(false); }, POLL_MS);
            });

            return {
                chuyenDoiAmBao: chuyenDoiAmBao,
                moChiTiet: moChiTiet,
                moDonMoiNhat: moDonMoiNhat,
                dongChiTiet: dongChiTiet,
                xacNhanDaXem: xacNhanDaXem
            };
        })();
    </script>
</asp:Content>

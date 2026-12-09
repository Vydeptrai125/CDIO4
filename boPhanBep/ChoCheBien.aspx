<%@ Page Title="Chờ chế biến" Language="C#" MasterPageFile="~/boPhanBep/DashboardBep.Master" AutoEventWireup="true" CodeBehind="ChoCheBien.aspx.cs" Inherits="BunDauQR.boPhanBep.ChoCheBien" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server" />

<asp:Content ID="ContentHeaderActions" ContentPlaceHolderID="HeaderActions" runat="server" />

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Bảng danh sách món chờ chế biến -->
    <section class="bg-[#ffffff] rounded-2xl border border-[#e6e8ea] shadow-sm overflow-hidden">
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
                        <td class="py-5 px-5">
                            <div class="h-7 w-20 bg-[#f2f4f6] rounded-lg"></div>
                            <div class="h-3.5 w-28 bg-[#f2f4f6] rounded mt-2"></div>
                        </td>
                        <td class="py-5 px-5">
                            <div class="h-5 w-48 bg-[#f2f4f6] rounded"></div>
                            <div class="h-4 w-36 bg-[#f2f4f6] rounded mt-2"></div>
                            <div class="h-3.5 w-24 bg-[#f2f4f6] rounded mt-2"></div>
                        </td>
                        <td class="py-5 px-5"><div class="h-5 w-36 bg-[#f2f4f6] rounded"></div></td>
                        <td class="py-5 px-5"><div class="h-8 w-20 bg-[#f2f4f6] rounded-full"></div></td>
                        <td class="py-5 px-5">
                            <div class="flex justify-end gap-2">
                                <div class="h-11 w-40 bg-[#f2f4f6] rounded-xl"></div>
                                <div class="h-11 w-28 bg-[#f2f4f6] rounded-xl"></div>
                            </div>
                        </td>
                    </tr>
                    <tr class="animate-pulse">
                        <td class="py-5 px-5">
                            <div class="h-7 w-20 bg-[#f2f4f6] rounded-lg"></div>
                            <div class="h-3.5 w-24 bg-[#f2f4f6] rounded mt-2"></div>
                        </td>
                        <td class="py-5 px-5">
                            <div class="h-5 w-44 bg-[#f2f4f6] rounded"></div>
                            <div class="h-3.5 w-24 bg-[#f2f4f6] rounded mt-2"></div>
                        </td>
                        <td class="py-5 px-5"><div class="h-5 w-28 bg-[#f2f4f6] rounded"></div></td>
                        <td class="py-5 px-5"><div class="h-8 w-20 bg-[#f2f4f6] rounded-full"></div></td>
                        <td class="py-5 px-5">
                            <div class="flex justify-end gap-2">
                                <div class="h-11 w-40 bg-[#f2f4f6] rounded-xl"></div>
                                <div class="h-11 w-28 bg-[#f2f4f6] rounded-xl"></div>
                            </div>
                        </td>
                    </tr>
                </tbody>

                <!-- Dữ liệu món chờ chế biến -->
                <tbody id="choCheBienBody" class="divide-y divide-[#e6e8ea] hidden"></tbody>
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

        <!-- Chân bảng: Chú giải màu thời gian chờ -->
        <div class="px-5 py-3.5 bg-[#f2f4f6]/60 border-t border-[#e6e8ea] flex flex-wrap items-center gap-x-6 gap-y-2 text-[13px] font-medium text-[#574144]">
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
    </section>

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
            let state = {
                items: [],
                lastFetchAt: Date.now(),
                isLoading: true,
                isPolling: false,
                busyIds: new Set(),
                knownItemIds: new Set(),
                pendingOutOfStock: null
            };

            function veBang() {
                const skeleton = document.getElementById("skeletonBody");
                const tbody = document.getElementById("choCheBienBody");
                const empty = document.getElementById("emptyState");

                if (state.isLoading) {
                    skeleton.classList.remove("hidden");
                    tbody.classList.add("hidden");
                    empty.classList.add("hidden");
                    return;
                }

                skeleton.classList.add("hidden");

                // Món chờ lâu hơn xếp trước
                const sorted = state.items.filter(BepCommon.dungQuay).sort(function (a, b) {
                    if (b.soGiayDaCho !== a.soGiayDaCho) return b.soGiayDaCho - a.soGiayDaCho;
                    return a.maChiTiet - b.maChiTiet;
                });

                if (sorted.length === 0) {
                    tbody.innerHTML = "";
                    tbody.classList.add("hidden");
                    empty.classList.remove("hidden");
                    return;
                }

                empty.classList.add("hidden");
                tbody.classList.remove("hidden");

                const seen = BepCommon.layDaXemIds();

                tbody.innerHTML = sorted.map(function (it) {
                    const isBusy = state.busyIds.has(it.maChiTiet);
                    const isNew = !seen.has(Number(it.maChiTiet));
                    const waitSec = BepCommon.tinhSoGiayHienTai(it.soGiayDaCho, state.lastFetchAt);
                    const style = BepCommon.layLopThoiGianCho(waitSec);

                    const rowBg = isNew
                        ? "bg-[#881337]/[0.05] hover:bg-[#881337]/[0.08]"
                        : "bg-[#ffffff] hover:bg-[#f7f9fb]";

                    const newBadge = isNew
                        ? '<span class="text-[11px] font-bold px-2.5 py-0.5 rounded-full bg-[#881337] text-[#ffffff]">Mới</span>'
                        : "";

                    const toppingHtml = (it.toppings && it.toppings.length > 0)
                        ? '<div class="text-[14px] text-[#574144] mt-1 font-medium">+ ' + BepCommon.escapeHtml(it.toppings.join(", ")) + '</div>'
                        : "";

                    const noteHtml = it.ghiChu
                        ? '<div class="inline-flex items-start gap-2 text-[15px] text-[#191c1e] font-medium">' +
                          '<span class="material-symbols-outlined text-[20px] text-[#881337] shrink-0 mt-0.5">edit_note</span>' +
                          '<span class="leading-snug">' + BepCommon.escapeHtml(it.ghiChu) + '</span>' +
                          '</div>'
                        : '<span class="text-[15px] text-[#574144] font-medium">—</span>';

                    return (
                        '<tr class="' + rowBg + ' transition-colors">' +
                            '<td class="py-4 px-5 align-top">' +
                                '<div class="inline-flex items-center px-3 py-1 rounded-xl bg-[#f2f4f6] text-[#191c1e] text-[15px] font-bold">' +
                                    BepCommon.escapeHtml(it.tenBan) +
                                '</div>' +
                                '<div class="text-[13px] text-[#574144] font-medium mt-1.5 leading-snug">' +
                                    BepCommon.escapeHtml(it.khuVuc) +
                                '</div>' +
                            '</td>' +
                            '<td class="py-4 px-5 align-top">' +
                                '<div class="flex items-center gap-2 flex-wrap">' +
                                    '<span class="text-[17px] font-bold tracking-tight text-[#191c1e]">' + BepCommon.escapeHtml(it.tenMon) + '</span>' +
                                    '<span class="text-[14px] font-bold px-2.5 py-0.5 rounded-full bg-[#881337]/10 text-[#881337]">x' + it.soLuong + '</span>' +
                                    newBadge +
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
                                '<div class="flex flex-wrap items-center justify-end gap-2.5">' +
                                    '<button type="button" ' + (isBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.batDau(' + it.maChiTiet + ')" ' +
                                        'class="min-h-[46px] px-4 py-2.5 bg-[#881337] hover:bg-[#640023] disabled:opacity-60 text-[#ffffff] rounded-xl font-bold text-[14px] shadow-[0_4px_14px_rgba(136,19,55,0.25)] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-1.5 whitespace-nowrap">' +
                                        '<span class="material-symbols-outlined text-[20px]">play_arrow</span>' +
                                        '<span>Bắt đầu chế biến</span>' +
                                    '</button>' +
                                    '<button type="button" ' + (isBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.moBaoHet(' + it.maMon + ')" ' +
                                        'class="min-h-[46px] px-3.5 py-2.5 bg-[#f2f4f6] hover:bg-[#ffdad6] disabled:opacity-60 text-[#ba1a1a] hover:text-[#93000a] rounded-xl font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-1.5 whitespace-nowrap">' +
                                        '<span class="material-symbols-outlined text-[19px]">block</span>' +
                                        '<span>Báo hết món</span>' +
                                    '</button>' +
                                    '<button type="button" ' + (isBusy ? "disabled" : "") + ' onclick="ChoCheBienPage.huyMon(' + it.maChiTiet + ')" ' +
                                        'class="min-h-[46px] px-3.5 py-2.5 bg-rose-50 hover:bg-rose-600 disabled:opacity-60 text-rose-700 hover:text-white border border-rose-200 rounded-xl font-semibold text-[14px] transition-all active:scale-[0.98] inline-flex items-center justify-center gap-1.5 whitespace-nowrap">' +
                                        '<span class="material-symbols-outlined text-[19px]">cancel</span>' +
                                        '<span>Hủy món</span>' +
                                    '</button>' +
                                '</div>' +
                            '</td>' +
                        '</tr>'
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
                        if (laLanDau) {
                            state.isLoading = false;
                            veBang();
                        }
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
                            if (!laLanDau && !seen.has(id)) {
                                coMonMoi = true;
                            }
                        }
                    });

                    state.isLoading = false;
                    veBang();
                    BepCommon.capNhatSoLuongMenu(res);

                    if (coMonMoi) {
                        BepCommon.phatAmBao(false);
                    }
                } catch (e) {
                    BepCommon.capNhatTrangThaiKetNoi(false);
                    if (laLanDau) {
                        state.isLoading = false;
                        veBang();
                    }
                } finally {
                    state.isPolling = false;
                }
            }

            async function batDau(maChiTiet) {
                if (state.busyIds.has(maChiTiet)) return;
                state.busyIds.add(maChiTiet);
                veBang();

                try {
                    const res = await BepCommon.goiWebMethod("ChoCheBien.aspx/BatDauCheBien", { maChiTiet: maChiTiet });
                    BepCommon.capNhatTrangThaiKetNoi(true);

                    if (res && res.ok) {
                        BepCommon.danhDauDaXem([maChiTiet]);
                        state.items = state.items.filter(function (it) { return it.maChiTiet !== maChiTiet; });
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
                        onRetry: function () { batDau(maChiTiet); }
                    });
                } finally {
                    state.busyIds.delete(maChiTiet);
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

            document.addEventListener("DOMContentLoaded", function () {
                document.getElementById("kitchenStation").addEventListener("change", veBang);
                const modal = document.getElementById("outOfStockModal");
                if (modal) {
                    modal.addEventListener("click", function (e) {
                        if (e.target === modal) dongBaoHet();
                    });
                }

                document.addEventListener("keydown", function (e) {
                    if (e.key === "Escape") dongBaoHet();
                });

                window.addEventListener("online", function () {
                    BepCommon.capNhatTrangThaiKetNoi(true);
                    taiDuLieu(false);
                });

                taiDuLieu(true);
                setInterval(function () { BepCommon.capNhatDongHoMoiGiay(state.lastFetchAt); }, 1000);
                setInterval(function () { taiDuLieu(false); }, POLL_MS);
            });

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

            return {
                batDau: batDau,
                huyMon: huyMon,
                moBaoHet: moBaoHet,
                dongBaoHet: dongBaoHet,
                xacNhanBaoHet: xacNhanBaoHet
            };
        })();
    </script>
</asp:Content>

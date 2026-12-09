<%@ Page Language="C#" AutoEventWireup="false" CodeBehind="ChiTietHoaDonBaoCao.aspx.cs" Inherits="BunDauQR.Admin.ChiTietHoaDonBaoCao" %>
<!doctype html>
<html lang="vi" class='<%: Request.Url.DnsSafeHost.EndsWith(".somee.com", StringComparison.OrdinalIgnoreCase) ? "somee-host" : "" %>'>
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Biên lai · Bún Đậu Gia Lai</title>
    <style>
        .bc-receipt-page button:focus-visible { outline: 2px solid #850024; outline-offset: 3px; }
        .bc-receipt-page .bc-table { width: 100%; border-collapse: collapse; font-size: .8125rem; }
        .bc-receipt-page .bc-table :is(th, td) {
            padding: .65rem .5rem;
            border-bottom: 1px solid #e8dfdc;
            text-align: left;
        }
        .bc-receipt-page .bc-table th { background: #f9f6f5; color: #625650; }
        .bc-receipt-page .bc-table .bc-number {
            text-align: right;
            white-space: nowrap;
            font-variant-numeric: tabular-nums;
        }

        .bc-receipt-page { background: #fff; color: #302723; font: 14px/1.45 system-ui, sans-serif; }
        .bc-receipt { max-width: 44rem; margin: 0 auto; padding: .75rem 1rem 1rem; }
        .bc-receipt h1 { font-size: 1.25rem; margin: .25rem 0 .75rem; }
        .bc-receipt-brand { margin: 0; color: #850024; font-weight: 800; }
        .bc-receipt-meta div { display: flex; justify-content: space-between; gap: 1rem; padding: .25rem 0; }
        .bc-receipt-meta dt { color: #625650; }
        .bc-receipt-meta dd { margin: 0; min-width: 0; text-align: right; overflow-wrap: anywhere; }
        .bc-receipt-table { overflow-x: auto; }
        .bc-receipt small { display: block; color: #625650; }
        .bc-receipt .bc-receipt-total { border-top: 1px solid #e8dfdc; padding-top: .5rem; font-weight: 800; }
        .bc-receipt .bc-print { padding: .55rem .9rem; border-radius: .65rem; border: 0; color: white; background: #850024; cursor: pointer; font: inherit; }
        .bc-receipt-error { color: #991b1b; }

        @media print {
            .bc-receipt-page { color: #000; margin: 0; }
            .bc-receipt-page .bc-print { display: none; }
            .bc-receipt { padding: 0; max-width: none; }
            .bc-receipt-table { overflow: visible; }
            .bc-receipt table tr { break-inside: avoid; }
        }
    </style>
    <link rel="stylesheet" href="~/Styles/SomeeLayout.css" runat="server" />
</head>
<body class="bc-receipt-page">
    <main class="bc-receipt">
        <% if (Loi != null) { %>
            <p role="alert" class="bc-receipt-error"><%: Loi %></p>
        <% } else if (HoaDon != null) { %>
            <p class="bc-receipt-brand">BÚN ĐẬU GIA LAI</p>
            <h1 data-receipt-ready><%: DaThanhToan ? "Biên lai" : "Hóa đơn chờ thanh toán" %> HD-<%: HoaDon.Ma %></h1>
            <dl class="bc-receipt-meta">
                <div><dt>Bàn</dt><dd><%: HoaDon.Ban %></dd></div>
                <% if (HoaDon.Luc.HasValue) { %>
                    <div><dt>Thời gian thanh toán</dt><dd><%: NgayGio(HoaDon.Luc.Value) %></dd></div>
                <% } %>
                <div><dt>Phương thức</dt><dd><%: TenPhuongThuc(HoaDon.PhuongThuc) %></dd></div>
                <div><dt>Trạng thái</dt><dd><%: DaThanhToan ? "Đã thanh toán" : "Chờ thanh toán" %></dd></div>
                <% if (HoaDon.MaGiaoDich.Count > 0) { %>
                    <div><dt>Mã giao dịch thành công</dt><dd><%: string.Join(", ", HoaDon.MaGiaoDich) %></dd></div>
                <% } %>
            </dl>
            <% if (HoaDon.Mon.Count > 0) { %>
                <div class="bc-receipt-table">
                    <table class="bc-table">
                        <thead><tr><th scope="col">Món</th><th scope="col" class="bc-number">SL</th><th scope="col" class="bc-number">Đơn giá</th><th scope="col" class="bc-number">Thành tiền</th></tr></thead>
                        <tbody>
                        <% foreach (var mon in HoaDon.Mon) { %>
                            <tr>
                                <td><%: mon.Ten %>
                                    <% if (mon.TienThem != 0) { %>
                                        <small>Đơn giá gốc <%: Tien(mon.DonGia) %> + topping <%: Tien(mon.TienThem) %></small>
                                    <% } %>
                                </td>
                                <td class="bc-number"><%: So(mon.SoLuong) %></td>
                                <td class="bc-number"><%: Tien(mon.DonGia + mon.TienThem) %></td>
                                <td class="bc-number"><%: Tien(mon.ThanhTien) %></td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <p>Hóa đơn chưa có chi tiết món hợp lệ.</p>
            <% } %>
            <dl class="bc-receipt-meta">
                <% if (HoaDon.Mon.Count > 0) { %>
                    <div><dt>Tổng tiền hàng</dt><dd><%: Tien(TienHang) %></dd></div>
                    <% if (HoaDon.Tong != TienHang) { %>
                        <div><dt>Chênh lệch với tiền hàng</dt><dd><%: Tien(HoaDon.Tong - TienHang) %></dd></div>
                    <% } %>
                <% } %>
                <div class="bc-receipt-total"><dt><%: DaThanhToan ? "Tổng thanh toán" : "Tổng hóa đơn" %></dt><dd><%: Tien(HoaDon.Tong) %></dd></div>
            </dl>
            <button type="button" data-bc-print class="bc-print"><%: DaThanhToan ? "In biên lai" : "In hóa đơn" %></button>
        <% } %>
    </main>
    <script>
        const printButton = document.querySelector("[data-bc-print]");
        if (printButton) printButton.addEventListener("click", () => window.print());
    </script>
</body>
</html>

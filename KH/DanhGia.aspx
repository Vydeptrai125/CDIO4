<%@ Page Title="Đánh giá" Language="C#" MasterPageFile="~/KH/GDC.Master" AutoEventWireup="true" CodeBehind="DanhGia.aspx.cs" Inherits="BunDauQR.KH.DanhGia" %>

<asp:Content ID="ReviewHead" ContentPlaceHolderID="head" runat="server">
    <style>
        .review-stars { display: flex; flex-wrap: wrap; gap: .5rem .75rem; }
        .review-stars > span { display: inline-flex; align-items: center; gap: .25rem; }
        .review-stars input { accent-color: #780016; }
        .review-stars label { cursor: pointer; }
    </style>
</asp:Content>

<asp:Content ID="ReviewContent" ContentPlaceHolderID="MainContent" runat="server">
    <section class="mx-auto max-w-2xl space-y-4 py-6" aria-labelledby="reviewTitle">
        <div class="flex flex-wrap items-center justify-between gap-3">
            <h1 id="reviewTitle" class="font-headline-md text-headline-md text-primary"><%= BunDauQR.KH.NgonNguKH.T("Đánh giá", "Reviews") %></h1>
            <a href='<%= ResolveUrl("~/KH/Menu.aspx") %>' class="rounded-lg px-3 py-2 text-primary hover:bg-surface-container"><%= BunDauQR.KH.NgonNguKH.T("Đóng", "Close") %></a>
        </div>

        <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="rounded-xl bg-surface-container p-4" role="status">
            <asp:Literal ID="litMessage" runat="server" Mode="Encode" />
        </asp:Panel>

        <asp:Panel ID="pnlReviews" runat="server" CssClass="space-y-4">
            <div class="rounded-2xl bg-surface-container-lowest p-5 shadow-sm sm:p-6">
                <div class="flex flex-wrap items-center justify-between gap-4">
                    <div>
                        <p class="text-xl font-bold text-primary"><asp:Literal ID="litAverage" runat="server" Mode="Encode" /></p>
                        <p class="text-on-surface-variant"><asp:Literal ID="litTotal" runat="server" Mode="Encode" /></p>
                    </div>
                    <asp:Button ID="btnWrite" runat="server" Text="Viết đánh giá" OnClick="btnWrite_Click" CssClass="cursor-pointer rounded-xl bg-primary-container px-4 py-2.5 font-semibold text-on-primary hover:bg-primary" />
                </div>
                <asp:Panel ID="pnlWriteStatus" runat="server" Visible="false" CssClass="mt-3 text-on-surface-variant">
                    <asp:Literal ID="litWriteStatus" runat="server" Mode="Encode" />
                </asp:Panel>
            </div>

            <asp:Panel ID="pnlForm" runat="server" Visible="false" CssClass="space-y-4 rounded-2xl bg-surface-container-lowest p-5 shadow-sm sm:p-6">
                <div>
                    <label for="<%= txtCustomerName.ClientID %>" class="mb-2 block font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Tên của bạn *", "Your name *") %></label>
                    <asp:TextBox ID="txtCustomerName" runat="server" MaxLength="100" placeholder="VD: Nguyễn Văn A..." CssClass="w-full rounded-xl border border-outline-variant bg-surface p-3 focus:border-primary focus:outline-none" />
                </div>
                <fieldset>
                    <legend class="mb-2 font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Chấm sao (tùy chọn)", "Rating (optional)") %></legend>
                    <asp:RadioButtonList ID="rblStars" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="review-stars">
                        <asp:ListItem Value="" Selected="True">Bỏ qua</asp:ListItem>
                        <asp:ListItem Value="1">★ 1 sao</asp:ListItem>
                        <asp:ListItem Value="2">★ 2 sao</asp:ListItem>
                        <asp:ListItem Value="3">★ 3 sao</asp:ListItem>
                        <asp:ListItem Value="4">★ 4 sao</asp:ListItem>
                        <asp:ListItem Value="5">★ 5 sao</asp:ListItem>
                    </asp:RadioButtonList>
                </fieldset>
                <div>
                    <label for="<%= txtReview.ClientID %>" class="mb-2 block font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Bình luận (tùy chọn, tối đa 500 ký tự)", "Comment (optional, max 500 characters)") %></label>
                    <asp:TextBox ID="txtReview" runat="server" TextMode="MultiLine" Rows="4" maxlength="500" ValidateRequestMode="Disabled" CssClass="w-full rounded-xl border border-outline-variant bg-surface p-3 focus:border-primary focus:outline-none" />
                </div>
                <div class="flex flex-wrap gap-2">
                    <asp:Button ID="btnSend" runat="server" Text="Gửi đánh giá" OnClick="btnSend_Click" CssClass="cursor-pointer rounded-xl bg-primary-container px-4 py-2.5 font-semibold text-on-primary hover:bg-primary" />
                    <asp:Button ID="btnCancel" runat="server" Text="Hủy" OnClick="btnCancel_Click" CssClass="cursor-pointer rounded-xl bg-surface-container px-4 py-2.5 text-primary hover:bg-surface-container-high" />
                </div>
            </asp:Panel>

            <div class="flex items-center justify-between gap-3">
                <label for="<%= ddlFilter.ClientID %>" class="font-semibold"><%= BunDauQR.KH.NgonNguKH.T("Lọc theo số sao", "Filter by rating") %></label>
                <asp:DropDownList ID="ddlFilter" runat="server" AutoPostBack="true" CssClass="rounded-lg border border-outline-variant bg-surface-container-lowest px-3 py-2">
                    <asp:ListItem Value="">Tất cả</asp:ListItem>
                    <asp:ListItem Value="5">5 sao</asp:ListItem>
                    <asp:ListItem Value="4">4 sao</asp:ListItem>
                    <asp:ListItem Value="3">3 sao</asp:ListItem>
                    <asp:ListItem Value="2">2 sao</asp:ListItem>
                    <asp:ListItem Value="1">1 sao</asp:ListItem>
                </asp:DropDownList>
            </div>

            <asp:Repeater ID="rptReviews" runat="server">
                <ItemTemplate>
                    <article class="space-y-2 rounded-xl bg-surface-container-lowest p-4 shadow-sm sm:p-5">
                        <div class="flex flex-wrap items-center justify-between gap-2">
                            <div class="flex flex-wrap items-center gap-2">
                                <span class="font-bold text-on-surface"><%#: Eval("TenKhachHang") == DBNull.Value || string.IsNullOrWhiteSpace(Convert.ToString(Eval("TenKhachHang"))) ? BunDauQR.KH.NgonNguKH.T("Khách hàng", "Customer") : Convert.ToString(Eval("TenKhachHang")) %></span>
                                <span class="rounded-full bg-surface-container px-2.5 py-1 text-xs font-semibold text-primary"><%#: BunDauQR.KH.NgonNguKH.DichBan(Convert.ToString(Eval("TenBan"))) %></span>
                                <span class="font-semibold text-secondary"><%#: Eval("SoSao") == DBNull.Value ? BunDauQR.KH.NgonNguKH.T("Bình luận", "Comment") : new string('★', Convert.ToInt32(Eval("SoSao"))) + " · " + Eval("SoSao") + "/5" %></span>
                            </div>
                            <span class="text-on-surface-variant"><%#: Eval("ThoiGian", "{0:dd/MM/yyyy HH:mm}") %></span>
                        </div>
                        <asp:Panel runat="server" Visible='<%# !string.IsNullOrWhiteSpace(Convert.ToString(Eval("NoiDung"))) %>' CssClass="whitespace-pre-wrap break-words"><%#: Eval("NoiDung") %></asp:Panel>
                        <asp:Panel runat="server" Visible='<%# !string.IsNullOrWhiteSpace(Convert.ToString(Eval("PhanHoi"))) %>' CssClass="rounded-lg bg-surface-container-low p-3">
                            <p class="font-semibold text-primary"><%= BunDauQR.KH.NgonNguKH.T("Phản hồi của quán", "Restaurant reply") %></p>
                            <p class="whitespace-pre-wrap break-words"><%#: Eval("PhanHoi") %></p>
                        </asp:Panel>
                    </article>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="rounded-xl bg-surface-container-lowest p-6 text-center text-on-surface-variant shadow-sm">
                <asp:Literal ID="litEmpty" runat="server" Mode="Encode" />
            </asp:Panel>
        </asp:Panel>
    </section>
</asp:Content>

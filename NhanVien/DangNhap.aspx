<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DangNhap.aspx.cs" Inherits="BunDauQR.NhanVien.DangNhap" %>
<!doctype html>
<html lang="vi">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <meta name="robots" content="noindex" />
    <title>Đăng nhập nhân viên | Bún Đậu Gia Lai</title>
    <style>
        * { box-sizing: border-box; }
        body { margin: 0; min-height: 100vh; display: grid; place-items: center; padding: 1rem; background: #f8f4f2; color: #302025; font: 1rem/1.5 system-ui, sans-serif; }
        main { width: min(100%, 26rem); padding: clamp(1.25rem, 5vw, 2rem); background: #fff; border: 1px solid #ead9dd; border-radius: 1.15rem; box-shadow: 0 .6rem 1.75rem #4f000b14; }
        h1 { margin: .2rem 0 1.5rem; color: #4f000b; font-size: 1.65rem; line-height: 1.2; }
        p { margin: 0; } label { display: block; margin-bottom: .3rem; font-weight: 650; }
        input { width: 100%; min-height: 44px; margin-bottom: 1rem; border: 1px solid #cbb9bd; border-radius: .55rem; padding: .55rem .7rem; font: inherit; }
        input[type=submit] { margin: .5rem 0 0; border-color: #780016; background: #780016; color: #fff; font-weight: 700; cursor: pointer; }
        :focus-visible { outline: 3px solid #9e2240; outline-offset: 2px; }
        [role=alert] { margin-bottom: 1rem; padding: .7rem; background: #fff0f2; border-radius: .55rem; color: #86001c; }
    </style>
</head>
<body>
<main>
    <p>Bún Đậu Gia Lai</p>
    <h1>Đăng nhập nhân viên</h1>
    <form runat="server" defaultbutton="btnXacNhanDangNhap">
        <asp:Panel ID="pnlLoiDangNhap" runat="server" Visible="false" role="alert">
            <asp:Literal ID="litLoiDangNhap" runat="server" Mode="Encode" />
        </asp:Panel>
        <asp:Label runat="server" AssociatedControlID="txtTenDangNhap" Text="Tên đăng nhập" />
        <asp:TextBox ID="txtTenDangNhap" runat="server" autocomplete="username" MaxLength="50" />
        <asp:Label runat="server" AssociatedControlID="txtMatKhau" Text="Mật khẩu" />
        <asp:TextBox ID="txtMatKhau" runat="server" TextMode="Password" autocomplete="current-password" />
        <asp:Button ID="btnXacNhanDangNhap" runat="server" Text="Đăng nhập" OnClick="btnXacNhanDangNhap_Click" />
    </form>
</main>
</body>
</html>

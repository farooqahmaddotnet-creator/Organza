<%@ Page Language="C#" AutoEventWireup="false" CodeBehind="Login.aspx.cs" Inherits="Organza.Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Sign in | Organzza</title>
    <link href="css/site.css" rel="stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server" class="js-focus-first">
        <div class="login-page">
            <div class="login-card">
                <h1>ORGAN<span style="color:#d4a017">ZZA</span></h1>
                <p class="tagline">Enterprise Manpower Management System</p>

                <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />
                <div class="form-group mb-16">
                    <label for="txtUserName">User name</label>
                    <asp:TextBox ID="txtUserName" runat="server" autocomplete="username" placeholder="e.g. admin" />
                </div>
                <div class="form-group mb-16">
                    <label for="txtPassword">Password</label>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" autocomplete="current-password" placeholder="••••••••" />
                </div>
                <asp:Button ID="btnLogin" runat="server" Text="Sign in" CssClass="btn btn-accent" OnClick="btnLogin_Click" />

                <div class="login-hint">
                    <strong>Demo accounts</strong><br />
                    <code>admin / Admin@123</code> &nbsp;&middot;&nbsp;
                    <code>hr / HR@123</code> &nbsp;&middot;&nbsp;
                    <code>manager1 / Manager@123</code> &nbsp;&middot;&nbsp;
                    <code>employee1 / Employee@123</code>
                </div>
            </div>
        </div>
    </form>
</body>
</html>

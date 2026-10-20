<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="NoticeCreate.aspx.cs" Inherits="Organza.Notices.NoticeCreate" Title="Create Notice" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Create Notice</h1>
            <div class="subtitle">Notices &amp; Announcements — publish a new circular to employees.</div>
        </div>
        <a class="btn btn-ghost" href="NoticeList.aspx">Back to board</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <div class="form-row">
            <div class="form-group">
                <label>Title</label>
                <asp:TextBox ID="txtTitle" runat="server" MaxLength="200" />
            </div>
            <div class="form-group">
                <label>Category</label>
                <asp:DropDownList ID="ddlCategory" runat="server">
                    <asp:ListItem Text="General" Value="General" />
                    <asp:ListItem Text="HR" Value="HR" />
                    <asp:ListItem Text="Finance" Value="Finance" />
                    <asp:ListItem Text="IT" Value="IT" />
                    <asp:ListItem Text="Safety" Value="Safety" />
                    <asp:ListItem Text="Event" Value="Event" />
                </asp:DropDownList>
            </div>
            <div class="form-group">
                <label>Priority</label>
                <asp:DropDownList ID="ddlPriority" runat="server">
                    <asp:ListItem Text="Normal" Value="Normal" />
                    <asp:ListItem Text="Low" Value="Low" />
                    <asp:ListItem Text="High" Value="High" />
                    <asp:ListItem Text="Critical" Value="Critical" />
                </asp:DropDownList>
            </div>
            <div class="form-group">
                <label>Target role</label>
                <asp:DropDownList ID="ddlTargetRole" runat="server">
                    <asp:ListItem Text="Everyone" Value="" />
                    <asp:ListItem Text="Employee" Value="Employee" />
                    <asp:ListItem Text="Manager" Value="Manager" />
                    <asp:ListItem Text="HR" Value="HR" />
                </asp:DropDownList>
            </div>
        </div>

        <div class="form-row">
            <div class="form-group">
                <label>Publish from</label>
                <asp:TextBox ID="txtPublishFrom" runat="server" TextMode="Date" />
            </div>
            <div class="form-group">
                <label>Publish to (optional)</label>
                <asp:TextBox ID="txtPublishTo" runat="server" TextMode="Date" />
            </div>
        </div>

        <div class="form-group mb-16">
            <label>Content</label>
            <asp:TextBox ID="txtContent" runat="server" TextMode="MultiLine" Rows="8" />
        </div>

        <asp:Button ID="btnPublish" runat="server" Text="Publish notice" CssClass="btn btn-accent" OnClick="btnPublish_Click" />
    </div>
</asp:Content>

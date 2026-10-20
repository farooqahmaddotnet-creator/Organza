<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="NoticeList.aspx.cs" Inherits="Organza.Notices.NoticeList" Title="Notice Board" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Notice Board</h1>
            <div class="subtitle">Notices &amp; Announcements — company-wide updates, HR circulars and events.</div>
        </div>
        <a class="btn btn-accent" id="lnkCreate" href="NoticeCreate.aspx" runat="server">Create notice</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <div class="form-row">
            <div class="form-group">
                <label>Category</label>
                <asp:DropDownList ID="ddlCategory" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_Changed">
                    <asp:ListItem Text="All categories" Value="" />
                    <asp:ListItem Text="General" Value="General" />
                    <asp:ListItem Text="HR" Value="HR" />
                    <asp:ListItem Text="Finance" Value="Finance" />
                    <asp:ListItem Text="IT" Value="IT" />
                    <asp:ListItem Text="Safety" Value="Safety" />
                    <asp:ListItem Text="Event" Value="Event" />
                </asp:DropDownList>
            </div>
            <div class="form-group">
                <label>Keyword</label>
                <asp:TextBox ID="txtKeyword" runat="server" />
            </div>
            <div class="form-group">
                <label>&nbsp;</label>
                <asp:Button ID="btnSearch" runat="server" Text="Filter" CssClass="btn" OnClick="btnSearch_Click" />
            </div>
            <div class="form-group">
                <label>&nbsp;</label>
                <asp:Button ID="btnMarkAllRead" runat="server" Text="Mark all read" CssClass="btn btn-ghost" OnClick="btnMarkAllRead_Click" />
            </div>
        </div>
    </div>

    <div class="card">
        <h2>Announcements</h2>
        <asp:Repeater ID="rptNotices" runat="server" OnItemCommand="rptNotices_ItemCommand" OnItemDataBound="rptNotices_ItemDataBound">
            <ItemTemplate>
                <div class='notice-item priority-<%# Eval("Priority") %> <%# Convert.ToBoolean(Eval("IsUnread")) ? "unread" : "" %>' id="noticePanel" runat="server">
                    <div class="flex-between">
                        <h3 class="mb-0"><%# Eval("Title") %></h3>
                        <span class="badge badge-<%# Eval("PriorityBadge") %>"><%# Eval("Priority") %></span>
                    </div>
                    <div class="meta">
                        <strong><%# Eval("Category") %></strong> ·
                        <%# Eval("CreatorName") %> ·
                        <%# Eval("CreatedOn", "{0:dd MMM yyyy HH:mm}") %>
                        <%# Eval("TargetRoleText") %>
                    </div>
                    <div style="white-space:pre-line"><%# Eval("Content") %></div>
                    <div class="mt-16" style="display:flex;gap:8px;flex-wrap:wrap">
                        <asp:Button ID="btnRead" runat="server" Text="Mark read" CssClass="btn btn-sm btn-ghost"
                                    CommandName="MarkRead" CommandArgument='<%# Eval("NoticeId") %>' />
                        <asp:Button ID="btnDelete" runat="server" Text="Delete" CssClass="btn btn-sm btn-danger"
                                    CommandName="Delete" CommandArgument='<%# Eval("NoticeId") %>' Visible="false"
                                    OnClientClick="return confirm('Delete this notice permanently?');" />
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>

        <asp:Panel ID="pnlEmpty" runat="server" Visible="false">
            <p class="text-muted">No notices found matching your filters.</p>
        </asp:Panel>
    </div>
</asp:Content>

<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="Default.aspx.cs" Inherits="Organza.DefaultPage" Title="Dashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Dashboard</h1>
            <div class="subtitle">Welcome back, <%# Organza.App_Code.Common.CurrentFullName %>. Here is your manpower overview for today.</div>
        </div>
        <span class="text-muted" id="lblToday" runat="server"></span>
    </div>

    <div class="grid-4 mb-16">
        <div class="stat-card">
            <div class="stat-label">Active Employees</div>
            <div class="stat-value"><asp:Literal ID="litEmployees" runat="server" /></div>
        </div>
        <div class="stat-card success">
            <div class="stat-label">Present Today</div>
            <div class="stat-value"><asp:Literal ID="litPresent" runat="server" /></div>
        </div>
        <div class="stat-card accent">
            <div class="stat-label">Pending Leave Requests</div>
            <div class="stat-value"><asp:Literal ID="litPendingLeave" runat="server" /></div>
        </div>
        <div class="stat-card danger">
            <div class="stat-label">Active Notices</div>
            <div class="stat-value"><asp:Literal ID="litNotices" runat="server" /></div>
        </div>
    </div>

    <div class="grid-2">
        <div class="card">
            <h3>Payroll snapshot (ADO.NET)</h3>
            <p class="text-muted">Figures below are read directly through <strong>ADO.NET</strong> (SqlCommand / SqlDataReader).</p>
            <div class="form-row">
                <div class="form-group">
                    <label>Pay month</label>
                    <asp:DropDownList ID="ddlPayMonth" runat="server" CssClass="form-control" />
                </div>
                <div class="form-group">
                    <label>Pay year</label>
                    <asp:DropDownList ID="ddlPayYear" runat="server" />
                </div>
                <div class="form-group" style="justify-content:flex-end">
                    <asp:Button ID="btnRefreshPayroll" runat="server" Text="Refresh" CssClass="btn btn-sm" OnClick="btnRefreshPayroll_Click" />
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Total gross (BDT)</label>
                    <asp:Literal ID="litGross" runat="server" />
                </div>
                <div class="form-group">
                    <label>Total net (BDT)</label>
                    <asp:Literal ID="litNet" runat="server" />
                </div>
                <div class="form-group">
                    <label>Employees paid</label>
                    <asp:Literal ID="litPaidCount" runat="server" />
                </div>
            </div>
        </div>

        <div class="card">
            <h3>Modules</h3>
            <p class="text-muted">Jump straight into any module of the Organzza suite.</p>
            <div class="form-row">
                <a class="btn" href="Attendance/AttendanceMark.aspx">Attendance</a>
                <a class="btn btn-accent" href="Leave/LeaveApply.aspx">Leave</a>
                <a class="btn btn-success" href="Notices/NoticeList.aspx">Notices</a>
                <a class="btn btn-ghost" href="Chat/Chat.aspx">Chat</a>
                <a class="btn btn-danger" href="Payroll/Payslip.aspx">Payroll</a>
            </div>
            <h3 class="mt-16">Latest notices</h3>
            <asp:Repeater ID="rptTopNotices" runat="server">
                <ItemTemplate>
                    <div class="notice-item priority-<%# Eval("Priority") %>">
                        <h3><%# Eval("Title") %></h3>
                        <div class="meta"><%# Eval("Category") %> · <%# Eval("CreatedOn", "{0:dd MMM yyyy}") %> · <%# Eval("CreatorName") %></div>
                        <div><%# Organza.App_Code.Common.SafeString(Eval("Content")).Length > 120 ? Organza.App_Code.Common.SafeString(Eval("Content")).Substring(0, 120) + "…" : Organza.App_Code.Common.SafeString(Eval("Content")) %></div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>

<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="LeaveApply.aspx.cs" Inherits="Organza.Leave.LeaveApply" Title="Apply for Leave" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Apply for Leave</h1>
            <div class="subtitle">Leave Management module — submit a new leave request for approval.</div>
        </div>
        <a class="btn btn-ghost" href="LeaveBalance.aspx">Check balance</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <h2>New leave request</h2>
        <p class="text-muted">Applying as: <strong><%# Organza.App_Code.Common.CurrentFullName %></strong> (<%# Organza.App_Code.Common.CurrentRole %>)</p>

        <div class="form-row">
            <div class="form-group">
                <label>Leave type</label>
                <asp:DropDownList ID="ddlLeaveType" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlLeaveType_SelectedIndexChanged" />
            </div>
            <div class="form-group">
                <label>Available balance</label>
                <asp:Literal ID="litBalance" runat="server" />
            </div>
        </div>

        <div class="form-row">
            <div class="form-group">
                <label>From date</label>
                <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" AutoPostBack="true" OnTextChanged="txtDates_Changed" />
            </div>
            <div class="form-group">
                <label>To date</label>
                <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" AutoPostBack="true" OnTextChanged="txtDates_Changed" />
            </div>
            <div class="form-group">
                <label>Total days</label>
                <asp:Literal ID="litDays" runat="server" />
            </div>
        </div>

        <div class="form-group mb-16">
            <label>Reason</label>
            <asp:TextBox ID="txtReason" runat="server" TextMode="MultiLine" placeholder="Briefly explain the purpose of leave…" />
        </div>

        <asp:Button ID="btnSubmit" runat="server" Text="Submit request" CssClass="btn btn-accent" OnClick="btnSubmit_Click" />
    </div>

    <div class="card">
        <h2>My leave requests</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvMyRequests" runat="server" CssClass="grid" AutoGenerateColumns="false" EmptyDataText="You have not applied for leave yet.">
                <Columns>
                    <asp:BoundField DataField="RequestId" HeaderText="Ref" />
                    <asp:BoundField DataField="TypeName" HeaderText="Leave type" />
                    <asp:BoundField DataField="FromDate" HeaderText="From" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="ToDate" HeaderText="To" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="TotalDays" HeaderText="Days" />
                    <asp:BoundField DataField="Reason" HeaderText="Reason" />
                    <asp:BoundField DataField="Status" HeaderText="Status" />
                    <asp:BoundField DataField="AppliedOn" HeaderText="Applied on" DataFormatString="{0:dd MMM yyyy HH:mm}" />
                    <asp:BoundField DataField="ApproverName" HeaderText="Approved by" />
                    <asp:BoundField DataField="Remarks" HeaderText="Remarks" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

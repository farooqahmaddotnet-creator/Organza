<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="LeaveApproval.aspx.cs" Inherits="Organza.Leave.LeaveApproval" Title="Leave Approval" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Leave Approval</h1>
            <div class="subtitle">Leave Management — review pending requests for yourself or your team.</div>
        </div>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <div class="form-row">
            <div class="form-group">
                <label>Status</label>
                <asp:DropDownList ID="ddlStatus" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlStatus_SelectedIndexChanged">
                    <asp:ListItem Text="Pending" Value="Pending" Selected="True" />
                    <asp:ListItem Text="Approved" Value="Approved" />
                    <asp:ListItem Text="Rejected" Value="Rejected" />
                    <asp:ListItem Text="All" Value="All" />
                </asp:DropDownList>
            </div>
            <div class="form-group">
                <label>Department</label>
                <asp:DropDownList ID="ddlDepartment" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlDepartment_SelectedIndexChanged" />
            </div>
        </div>
    </div>

    <div class="card">
        <h2>Requests</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvRequests" runat="server" CssClass="grid" AutoGenerateColumns="false"
                          OnRowCommand="gvRequests_RowCommand" EmptyDataText="No leave requests match the filter.">
                <Columns>
                    <asp:BoundField DataField="RequestId" HeaderText="Ref" />
                    <asp:BoundField DataField="EmployeeName" HeaderText="Employee" />
                    <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                    <asp:BoundField DataField="TypeName" HeaderText="Type" />
                    <asp:BoundField DataField="FromDate" HeaderText="From" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="ToDate" HeaderText="To" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="TotalDays" HeaderText="Days" />
                    <asp:BoundField DataField="Reason" HeaderText="Reason" />
                    <asp:BoundField DataField="Status" HeaderText="Status" />
                    <asp:TemplateField HeaderText="Remarks">
                        <ItemTemplate>
                            <asp:TextBox ID="txtRemarks" runat="server" Text='<%# Eval("Remarks") %>' MaxLength="300" />
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Decision">
                        <ItemTemplate>
                            <asp:Button ID="btnApprove" runat="server" Text="Approve" CssClass="btn btn-sm btn-success"
                                        CommandName="Approve" CommandArgument='<%# Eval("RequestId") %>' />
                            <asp:Button ID="btnReject" runat="server" Text="Reject" CssClass="btn btn-sm btn-danger"
                                        CommandName="Reject" CommandArgument='<%# Eval("RequestId") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

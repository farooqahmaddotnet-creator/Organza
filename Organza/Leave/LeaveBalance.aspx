<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="LeaveBalance.aspx.cs" Inherits="Organza.Leave.LeaveBalance" Title="Leave Balance" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Leave Balance</h1>
            <div class="subtitle">Leave Management — view earned, used and remaining leave days for the current year.</div>
        </div>
        <a class="btn btn-accent" href="LeaveApply.aspx">Apply for leave</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card" id="pnlAdmin" runat="server" visible="false">
        <h2>Employee lookup (HR / Admin)</h2>
        <div class="form-row">
            <div class="form-group">
                <label>Employee</label>
                <asp:DropDownList ID="ddlEmployee" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlEmployee_SelectedIndexChanged" />
            </div>
            <div class="form-group">
                <label>Calendar year</label>
                <asp:DropDownList ID="ddlYear" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlYear_SelectedIndexChanged" />
            </div>
        </div>
    </div>

    <div class="card">
        <h2 id="balanceHeading" runat="server">My balance</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvBalance" runat="server" CssClass="grid" AutoGenerateColumns="false" EmptyDataText="No balance records found.">
                <Columns>
                    <asp:BoundField DataField="TypeName" HeaderText="Leave type" />
                    <asp:BoundField DataField="TotalDays" HeaderText="Entitled" DataFormatString="{0:0.#}" />
                    <asp:BoundField DataField="UsedDays" HeaderText="Used" DataFormatString="{0:0.#}" />
                    <asp:BoundField DataField="RemainingDays" HeaderText="Remaining" DataFormatString="{0:0.#}" />
                    <asp:BoundField DataField="IsPaidText" HeaderText="Paid leave?" />
                    <asp:TemplateField HeaderText="Utilisation">
                        <ItemTemplate>
                            <div style="background:#eef1f5;border-radius:999px;height:10px;width:140px;overflow:hidden;">
                                <div style="background:<%# (Convert.ToDecimal(Eval("UsedDays")) + Convert.ToDecimal(Eval("TotalDays"))) == 0 ? "#ccc" : "#1f3a5f" %>;height:10px;width:<%# (Convert.ToDecimal(Eval("TotalDays")) == 0 ? 0 : Math.Min(100, Math.Round((Convert.ToDecimal(Eval("UsedDays")) / (Convert.ToDecimal(Eval("TotalDays")) == 0 ? 1 : Convert.ToDecimal(Eval("TotalDays")))) * 100, 0))) %>%;"></div>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <div class="card">
        <h2>Leave history</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvHistory" runat="server" CssClass="grid" AutoGenerateColumns="false" EmptyDataText="No leave history yet.">
                <Columns>
                    <asp:BoundField DataField="TypeName" HeaderText="Type" />
                    <asp:BoundField DataField="FromDate" HeaderText="From" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="ToDate" HeaderText="To" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="TotalDays" HeaderText="Days" />
                    <asp:BoundField DataField="Status" HeaderText="Status" />
                    <asp:BoundField DataField="Reason" HeaderText="Reason" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

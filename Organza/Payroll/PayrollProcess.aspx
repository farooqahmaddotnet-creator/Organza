<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="PayrollProcess.aspx.cs" Inherits="Organza.Payroll.PayrollProcess" Title="Process Payroll" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Process Payroll</h1>
            <div class="subtitle">Payroll Management — compute monthly salaries from salary structures and finalize payment runs.</div>
        </div>
        <a class="btn btn-ghost" href="PayrollSetup.aspx">Salary structure</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <div class="form-row">
            <div class="form-group">
                <label>Pay month</label>
                <asp:DropDownList ID="ddlMonth" runat="server" />
            </div>
            <div class="form-group">
                <label>Pay year</label>
                <asp:DropDownList ID="ddlYear" runat="server" />
            </div>
            <div class="form-group" style="justify-content:flex-end">
                <asp:Button ID="btnCompute" runat="server" Text="Compute payroll" CssClass="btn" OnClick="btnCompute_Click" />
            </div>
            <div class="form-group" style="justify-content:flex-end">
                <asp:Button ID="btnFinalize" runat="server" Text="Finalize month" CssClass="btn btn-accent" OnClick="btnFinalize_Click"
                            OnClientClick="return confirm('Finalize payroll for the selected month? Draft rows will be locked.');" />
            </div>
            <div class="form-group" style="justify-content:flex-end">
                <asp:Button ID="btnMarkPaid" runat="server" Text="Mark as paid" CssClass="btn btn-success" OnClick="btnMarkPaid_Click"
                            OnClientClick="return confirm('Mark finalized payroll as paid?');" />
            </div>
        </div>
    </div>

    <div class="grid-4 mb-16">
        <div class="stat-card">
            <div class="stat-label">Employees in run</div>
            <div class="stat-value"><asp:Literal ID="litCount" runat="server" /></div>
        </div>
        <div class="stat-card accent">
            <div class="stat-label">Gross total</div>
            <div class="stat-value"><asp:Literal ID="litGross" runat="server" /></div>
        </div>
        <div class="stat-card danger">
            <div class="stat-label">Deductions</div>
            <div class="stat-value"><asp:Literal ID="litDeductions" runat="server" /></div>
        </div>
        <div class="stat-card success">
            <div class="stat-label">Net total</div>
            <div class="stat-value"><asp:Literal ID="litNet" runat="server" /></div>
        </div>
    </div>

    <div class="card">
        <h2>Payroll run</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvPayroll" runat="server" CssClass="grid" AutoGenerateColumns="false" EmptyDataText="No payroll data for the selected month yet. Click Compute payroll to generate.">
                <Columns>
                    <asp:BoundField DataField="PayrollId" HeaderText="Ref" />
                    <asp:BoundField DataField="FullName" HeaderText="Employee" />
                    <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                    <asp:BoundField DataField="BasicPay" HeaderText="Basic" DataFormatString="{0:N2}" />
                    <asp:BoundField DataField="Allowances" HeaderText="Allowances" DataFormatString="{0:N2}" />
                    <asp:BoundField DataField="GrossPay" HeaderText="Gross" DataFormatString="{0:N2}" />
                    <asp:BoundField DataField="Deductions" HeaderText="Deductions" DataFormatString="{0:N2}" />
                    <asp:BoundField DataField="NetPay" HeaderText="Net" DataFormatString="{0:N2}" />
                    <asp:BoundField DataField="Status" HeaderText="Status" />
                    <asp:BoundField DataField="ProcessedOn" HeaderText="Processed" DataFormatString="{0:dd MMM yyyy HH:mm}" />
                    <asp:TemplateField HeaderText="Payslip">
                        <ItemTemplate>
                            <a class="btn btn-sm btn-ghost" href="Payslip.aspx?payrollId=<%# Eval("PayrollId") %>">View</a>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

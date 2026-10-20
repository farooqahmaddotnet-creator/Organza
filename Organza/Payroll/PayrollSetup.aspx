<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="PayrollSetup.aspx.cs" Inherits="Organza.Payroll.PayrollSetup" Title="Salary Structure" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Salary Structure</h1>
            <div class="subtitle">Payroll Management — configure basic pay, allowances and deductions per employee.</div>
        </div>
        <a class="btn btn-ghost" href="PayrollProcess.aspx">Process payroll</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <h2 id="formHeading" runat="server">Add / update salary structure</h2>
        <div class="form-row">
            <div class="form-group">
                <label>Employee</label>
                <asp:DropDownList ID="ddlEmployee" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlEmployee_SelectedIndexChanged" />
            </div>
            <div class="form-group">
                <label>Basic pay (BDT)</label>
                <asp:TextBox ID="txtBasicPay" runat="server" data-numeric="true" />
            </div>
            <div class="form-group">
                <label>House allowance</label>
                <asp:TextBox ID="txtHouseAllowance" runat="server" data-numeric="true" />
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label>Transport allowance</label>
                <asp:TextBox ID="txtTransportAllowance" runat="server" data-numeric="true" />
            </div>
            <div class="form-group">
                <label>Medical allowance</label>
                <asp:TextBox ID="txtMedicalAllowance" runat="server" data-numeric="true" />
            </div>
            <div class="form-group">
                <label>Other allowance</label>
                <asp:TextBox ID="txtOtherAllowance" runat="server" data-numeric="true" />
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label>Provident fund</label>
                <asp:TextBox ID="txtProvidentFund" runat="server" data-numeric="true" />
            </div>
            <div class="form-group">
                <label>Tax %</label>
                <asp:TextBox ID="txtTaxPercent" runat="server" data-numeric="true" />
            </div>
            <div class="form-group">
                <label>Effective from</label>
                <asp:TextBox ID="txtEffectiveFrom" runat="server" TextMode="Date" />
            </div>
        </div>
        <asp:Button ID="btnSave" runat="server" Text="Save structure" CssClass="btn btn-accent" OnClick="btnSave_Click" />
    </div>

    <div class="card">
        <h2>Current structures</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvStructures" runat="server" CssClass="grid" AutoGenerateColumns="false"
                          DataKeyNames="EmployeeSalaryId"
                          OnRowCommand="gvStructures_RowCommand" EmptyDataText="No salary structures defined yet.">
                <Columns>
                    <asp:BoundField DataField="EmployeeSalaryId" HeaderText="ID" />
                    <asp:BoundField DataField="FullName" HeaderText="Employee" />
                    <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                    <asp:BoundField DataField="BasicPay" HeaderText="Basic" DataFormatString="{0:N2}" />
                    <asp:BoundField DataField="AllowancesText" HeaderText="Allowances" />
                    <asp:BoundField DataField="ProvidentFund" HeaderText="PF" DataFormatString="{0:N2}" />
                    <asp:BoundField DataField="TaxPercent" HeaderText="Tax %" />
                    <asp:BoundField DataField="EffectiveFrom" HeaderText="From" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:TemplateField HeaderText="Actions">
                        <ItemTemplate>
                            <asp:Button ID="btnEdit" runat="server" Text="Edit" CssClass="btn btn-sm"
                                        CommandName="EditRow" CommandArgument='<%# Eval("EmployeeSalaryId") %>' />
                            <asp:Button ID="btnDeactivate" runat="server" Text="Deactivate" CssClass="btn btn-sm btn-danger"
                                        CommandName="Deactivate" CommandArgument='<%# Eval("EmployeeSalaryId") %>'
                                        Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

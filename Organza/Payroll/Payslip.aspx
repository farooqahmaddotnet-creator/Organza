<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="Payslip.aspx.cs" Inherits="Organza.Payroll.PayslipPage" Title="Payslip" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header no-print">
        <div>
            <h1>Payslip</h1>
            <div class="subtitle">Payroll Management — view and print salary slips.</div>
        </div>
        <div>
            <asp:Button ID="btnPrint" runat="server" Text="Print payslip" CssClass="btn" OnClientClick="window.print();return false;" />
        </div>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card no-print" id="pnlPicker" runat="server">
        <div class="form-row">
            <div class="form-group">
                <label>Employee</label>
                <asp:DropDownList ID="ddlEmployee" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlEmployee_SelectedIndexChanged" />
            </div>
            <div class="form-group">
                <label>Pay month</label>
                <asp:DropDownList ID="ddlMonth" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_Changed" />
            </div>
            <div class="form-group">
                <label>Pay year</label>
                <asp:DropDownList ID="ddlYear" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_Changed" />
            </div>
        </div>
    </div>

    <asp:Panel ID="pnlSlip" runat="server">
        <div class="payslip-sheet">
            <div class="sheet-header">
                <div>
                    <h2>ORGANZZA</h2>
                    <div class="text-muted">Enterprise Manpower Management System</div>
                    <div class="text-muted">Finance &amp; Accounts Department</div>
                </div>
                <div class="text-right">
                    <h2>Payslip</h2>
                    <div>Period: <strong><%# PeriodText %></strong></div>
                    <div>Issued: <%# DateTime.Now.ToString("dd MMM yyyy") %></div>
                </div>
            </div>

            <table>
                <tr>
                    <td>Employee</td>
                    <td><strong><%# EmployeeName %></strong></td>
                    <td>Employee ID</td>
                    <td><%# EmployeeId %></td>
                </tr>
                <tr>
                    <td>Designation</td>
                    <td><%# Designation %></td>
                    <td>Department</td>
                    <td><%# DepartmentName %></td>
                </tr>
                <tr>
                    <td>Payroll status</td>
                    <td><span class="badge badge-<%# StatusBadge %>"><%# Status %></span></td>
                    <td>Processed on</td>
                    <td><%# ProcessedOn %></td>
                </tr>
            </table>

            <h3 class="mt-16">Earnings</h3>
            <table>
                <tr><th>Component</th><th class="num">Amount (BDT)</th></tr>
                <tr><td>Basic pay</td><td class="num"><%# BasicPay %></td></tr>
                <tr><td>House allowance</td><td class="num"><%# HouseAllowance %></td></tr>
                <tr><td>Transport allowance</td><td class="num"><%# TransportAllowance %></td></tr>
                <tr><td>Medical allowance</td><td class="num"><%# MedicalAllowance %></td></tr>
                <tr><td>Other allowance</td><td class="num"><%# OtherAllowance %></td></tr>
                <tr><td><strong>Gross pay</strong></td><td class="num"><strong><%# GrossPay %></strong></td></tr>
            </table>

            <h3 class="mt-16">Deductions</h3>
            <table>
                <tr><th>Component</th><th class="num">Amount (BDT)</th></tr>
                <tr><td>Provident fund</td><td class="num"><%# ProvidentFund %></td></tr>
                <tr><td>Income tax</td><td class="num"><%# TaxAmount %></td></tr>
                <tr><td><strong>Total deductions</strong></td><td class="num"><strong><%# Deductions %></strong></td></tr>
            </table>

            <table class="mt-16">
                <tr class="net-row">
                    <td><strong>Net pay</strong></td>
                    <td class="num"><strong>BDT <%# NetPay %></strong></td>
                </tr>
            </table>

            <p class="text-muted mt-16" style="font-size:0.85rem">
                This is a system-generated payslip from Organzza and does not require a signature.
                For queries contact Finance &amp; Accounts.
            </p>
        </div>
    </asp:Panel>
</asp:Content>

<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="AttendanceReport.aspx.cs" Inherits="Organza.Attendance.AttendanceReport" Title="Attendance Report" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Attendance Report</h1>
            <div class="subtitle">Review attendance history and summary counters for any employee.</div>
        </div>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <div class="form-row">
            <div class="form-group">
                <label>Employee</label>
                <asp:DropDownList ID="ddlEmployee" runat="server" />
            </div>
            <div class="form-group">
                <label>From date</label>
                <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" />
            </div>
            <div class="form-group">
                <label>To date</label>
                <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" />
            </div>
            <div class="form-group" style="justify-content:flex-end">
                <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn" OnClick="btnSearch_Click" />
            </div>
        </div>
    </div>

    <div class="grid-4 mb-16">
        <div class="stat-card success">
            <div class="stat-label">Present</div>
            <div class="stat-value"><asp:Literal ID="litPresent" runat="server" /></div>
        </div>
        <div class="stat-card danger">
            <div class="stat-label">Absent</div>
            <div class="stat-value"><asp:Literal ID="litAbsent" runat="server" /></div>
        </div>
        <div class="stat-card accent">
            <div class="stat-label">Late</div>
            <div class="stat-value"><asp:Literal ID="litLate" runat="server" /></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Total records</div>
            <div class="stat-value"><asp:Literal ID="litTotal" runat="server" /></div>
        </div>
    </div>

    <div class="card">
        <h2>Attendance details</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvAttendance" runat="server" CssClass="grid" AutoGenerateColumns="false" EmptyDataText="No attendance records match the selected filters.">
                <Columns>
                    <asp:BoundField DataField="AttendanceDate" HeaderText="Date" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="FullName" HeaderText="Employee" />
                    <asp:BoundField DataField="Designation" HeaderText="Designation" />
                    <asp:BoundField DataField="ShiftName" HeaderText="Shift" />
                    <asp:BoundField DataField="Status" HeaderText="Status" />
                    <asp:BoundField DataField="CheckInTime" HeaderText="Check in" DataFormatString="{0:HH:mm}" />
                    <asp:BoundField DataField="CheckOutTime" HeaderText="Check out" DataFormatString="{0:HH:mm}" />
                    <asp:BoundField DataField="WorkingHoursText" HeaderText="Worked" />
                    <asp:BoundField DataField="Remarks" HeaderText="Remarks" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

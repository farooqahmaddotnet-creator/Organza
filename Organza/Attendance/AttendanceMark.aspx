<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="AttendanceMark.aspx.cs" Inherits="Organza.Attendance.AttendanceMark" Title="Mark Attendance" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Mark Attendance</h1>
            <div class="subtitle">Attendance &amp; Scheduling module — check in / check out for yourself, or mark your team.</div>
        </div>
        <div class="text-right">
            <span class="text-muted">Server time: </span>
            <strong id="lblClock" runat="server"></strong>
        </div>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <h2>My attendance — <%# DateTime.Today.ToString("dddd, dd MMMM yyyy") %></h2>
        <p>
            Current status:
            <strong id="lblMyStatus" runat="server"></strong>
        </p>
        <div class="form-row">
            <asp:Button ID="btnCheckIn" runat="server" Text="Check In" CssClass="btn btn-success" OnClick="btnCheckIn_Click" />
            <asp:Button ID="btnCheckOut" runat="server" Text="Check Out" CssClass="btn" OnClick="btnCheckOut_Click" />
            <span class="text-muted" id="lblTimes" runat="server"></span>
        </div>
    </div>

    <div class="card" id="pnlTeam" runat="server" visible="false">
        <div class="flex-between">
            <h2 class="mb-0">Team attendance for today</h2>
            <div class="form-row mb-0">
                <asp:DropDownList ID="ddlDepartment" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlDepartment_SelectedIndexChanged" />
                <asp:Button ID="btnLoadTeam" runat="server" Text="Load team" CssClass="btn btn-sm" OnClick="btnLoadTeam_Click" />
            </div>
        </div>

        <div class="table-wrap mt-16">
            <asp:GridView ID="gvTeam" runat="server" CssClass="grid" AutoGenerateColumns="false" DataKeyNames="EmployeeId"
                          OnRowCommand="gvTeam_RowCommand" EmptyDataText="No employees found for the selected filter.">
                <Columns>
                    <asp:BoundField DataField="EmployeeId" HeaderText="ID" />
                    <asp:BoundField DataField="FullName" HeaderText="Employee" />
                    <asp:BoundField DataField="Designation" HeaderText="Designation" />
                    <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                    <asp:BoundField DataField="ShiftName" HeaderText="Shift" />
                    <asp:BoundField DataField="StatusText" HeaderText="Today's status" />
                    <asp:BoundField DataField="CheckInTime" HeaderText="Check in" DataFormatString="{0:HH:mm}" />
                    <asp:BoundField DataField="CheckOutTime" HeaderText="Check out" DataFormatString="{0:HH:mm}" />
                    <asp:TemplateField HeaderText="Actions">
                        <ItemTemplate>
                            <asp:Button ID="btnPresent" runat="server" Text="Present" CssClass="btn btn-sm btn-success"
                                        CommandName="MarkPresent" CommandArgument='<%# Eval("EmployeeId") %>' />
                            <asp:Button ID="btnAbsent" runat="server" Text="Absent" CssClass="btn btn-sm btn-danger"
                                        CommandName="MarkAbsent" CommandArgument='<%# Eval("EmployeeId") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

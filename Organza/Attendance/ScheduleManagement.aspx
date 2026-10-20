<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="ScheduleManagement.aspx.cs" Inherits="Organza.Attendance.ScheduleManagement" Title="Shift Schedule" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Shift Schedule</h1>
            <div class="subtitle">Attendance &amp; Scheduling — define shifts and assign them to employees.</div>
        </div>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="grid-2">
        <div class="card" id="pnlShiftAdmin" runat="server">
            <h2>Shifts</h2>
            <div class="form-row">
                <div class="form-group">
                    <label>Shift name</label>
                    <asp:TextBox ID="txtShiftName" runat="server" />
                </div>
                <div class="form-group">
                    <label>Start time</label>
                    <asp:TextBox ID="txtStartTime" runat="server" TextMode="Time" />
                </div>
                <div class="form-group">
                    <label>End time</label>
                    <asp:TextBox ID="txtEndTime" runat="server" TextMode="Time" />
                </div>
                <div class="form-group">
                    <label>Grace (min)</label>
                    <asp:TextBox ID="txtGrace" runat="server" Text="15" data-numeric="true" />
                </div>
            </div>
            <asp:Button ID="btnSaveShift" runat="server" Text="Add / update shift" CssClass="btn" OnClick="btnSaveShift_Click" />

            <div class="table-wrap mt-16">
                <asp:GridView ID="gvShifts" runat="server" CssClass="grid" AutoGenerateColumns="false" DataKeyNames="ShiftId"
                              OnRowEditing="gvShifts_RowEditing" OnRowCancelingEdit="gvShifts_RowCancelingEdit"
                              OnRowUpdating="gvShifts_RowUpdating" OnRowDeleting="gvShifts_RowDeleting">
                    <Columns>
                        <asp:BoundField DataField="ShiftId" HeaderText="ID" ReadOnly="true" />
                        <asp:TemplateField HeaderText="Name">
                            <EditItemTemplate>
                                <asp:TextBox ID="txtName" runat="server" Text='<%# Bind("ShiftName") %>' />
                            </EditItemTemplate>
                            <ItemTemplate><%# Eval("ShiftName") %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Start">
                            <EditItemTemplate>
                                <asp:TextBox ID="txtStart" runat="server" Text='<%# Bind("StartTime") %>' TextMode="Time" />
                            </EditItemTemplate>
                            <ItemTemplate><%# Eval("StartTime") %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="End">
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEnd" runat="server" Text='<%# Bind("EndTime") %>' TextMode="Time" />
                            </EditItemTemplate>
                            <ItemTemplate><%# Eval("EndTime") %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="GraceMinutes" HeaderText="Grace" />
                        <asp:CommandField ShowEditButton="true" ShowDeleteButton="true" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>

        <div class="card">
            <h2>Assign shift to employee</h2>
            <div class="form-row">
                <div class="form-group">
                    <label>Employee</label>
                    <asp:DropDownList ID="ddlEmployee" runat="server" />
                </div>
                <div class="form-group">
                    <label>Shift</label>
                    <asp:DropDownList ID="ddlShift" runat="server" />
                </div>
                <div class="form-group">
                    <label>Effective from</label>
                    <asp:TextBox ID="txtEffectiveFrom" runat="server" TextMode="Date" />
                </div>
                <div class="form-group">
                    <label>Effective to</label>
                    <asp:TextBox ID="txtEffectiveTo" runat="server" TextMode="Date" />
                </div>
            </div>
            <div class="form-group mb-16">
                <label>Working days (1=Mon … 7=Sun, comma separated)</label>
                <asp:TextBox ID="txtWorkingDays" runat="server" Text="1,2,3,4,5" />
            </div>
            <asp:Button ID="btnAssignShift" runat="server" Text="Assign shift" CssClass="btn btn-accent" OnClick="btnAssignShift_Click" />
        </div>
    </div>

    <div class="card">
        <h2>Current schedule</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvSchedule" runat="server" CssClass="grid" AutoGenerateColumns="false" EmptyDataText="No assignments yet.">
                <Columns>
                    <asp:BoundField DataField="EmployeeId" HeaderText="ID" />
                    <asp:BoundField DataField="FullName" HeaderText="Employee" />
                    <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                    <asp:BoundField DataField="ShiftName" HeaderText="Shift" />
                    <asp:BoundField DataField="StartTime" HeaderText="Start" />
                    <asp:BoundField DataField="EndTime" HeaderText="End" />
                    <asp:BoundField DataField="EffectiveFrom" HeaderText="From" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="EffectiveTo" HeaderText="To" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="WorkingDaysText" HeaderText="Working days" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

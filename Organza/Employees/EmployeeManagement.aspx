<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="EmployeeManagement.aspx.cs" Inherits="Organza.Employees.EmployeeManagement" Title="Staff Directory" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Staff Directory</h1>
            <div class="subtitle">Administration — add HR, managers and employees, and manage system access.</div>
        </div>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <h2>Add new employee</h2>
        <div class="form-row">
            <div class="form-group">
                <label>Username</label>
                <asp:TextBox ID="txtUserName" runat="server" MaxLength="100" placeholder="e.g. employee5" />
            </div>
            <div class="form-group">
                <label>Full name</label>
                <asp:TextBox ID="txtFullName" runat="server" MaxLength="300" placeholder="e.g. Tanvir Hasan" />
            </div>
            <div class="form-group">
                <label>Role</label>
                <asp:DropDownList ID="ddlRole" runat="server">
                    <asp:ListItem Text="Employee" Value="Employee" />
                    <asp:ListItem Text="Manager" Value="Manager" />
                    <asp:ListItem Text="HR" Value="HR" />
                </asp:DropDownList>
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label>Email</label>
                <asp:TextBox ID="txtEmail" runat="server" MaxLength="300" placeholder="e.g. tanvir@organzza.com" />
            </div>
            <div class="form-group">
                <label>Phone</label>
                <asp:TextBox ID="txtPhone" runat="server" MaxLength="40" placeholder="e.g. 01700000009" />
            </div>
            <div class="form-group">
                <label>Department</label>
                <asp:DropDownList ID="ddlDepartment" runat="server" />
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label>Designation</label>
                <asp:TextBox ID="txtDesignation" runat="server" MaxLength="200" placeholder="e.g. Software Engineer" />
            </div>
            <div class="form-group">
                <label>Reporting manager</label>
                <asp:DropDownList ID="ddlManager" runat="server" />
            </div>
            <div class="form-group">
                <label>Joining date</label>
                <asp:TextBox ID="txtJoiningDate" runat="server" TextMode="Date" />
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label>Basic salary (BDT)</label>
                <asp:TextBox ID="txtBasicSalary" runat="server" data-numeric="true" placeholder="e.g. 50000" />
            </div>
            <div class="form-group">
                <label>Initial password</label>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" MaxLength="200" placeholder="min 6 characters" />
            </div>
        </div>
        <asp:Button ID="btnAdd" runat="server" Text="Add employee" CssClass="btn btn-accent" OnClick="btnAdd_Click" />
    </div>

    <div class="card">
        <h2>All employees</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvUsers" runat="server" CssClass="grid" AutoGenerateColumns="false"
                          DataKeyNames="EmployeeId"
                          OnRowCommand="gvUsers_RowCommand" EmptyDataText="No employees found.">
                <Columns>
                    <asp:BoundField DataField="UserName" HeaderText="Username" />
                    <asp:BoundField DataField="FullName" HeaderText="Name" />
                    <asp:BoundField DataField="Role" HeaderText="Role" />
                    <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                    <asp:BoundField DataField="Designation" HeaderText="Designation" />
                    <asp:BoundField DataField="ManagerName" HeaderText="Reports to" />
                    <asp:BoundField DataField="Phone" HeaderText="Phone" />
                    <asp:BoundField DataField="BasicSalary" HeaderText="Basic (BDT)" DataFormatString="{0:N0}" />
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <span class='<%# Convert.ToBoolean(Eval("IsActive")) ? "badge badge-active" : "badge badge-inactive" %>'>
                                <%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive" %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Actions">
                        <ItemTemplate>
                            <asp:Button ID="btnDeactivate" runat="server" Text="Deactivate" CssClass="btn btn-sm btn-danger"
                                        CommandName="Deactivate" CommandArgument='<%# Eval("EmployeeId") %>'
                                        Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>' />
                            <asp:Button ID="btnReactivate" runat="server" Text="Reactivate" CssClass="btn btn-sm"
                                        CommandName="Reactivate" CommandArgument='<%# Eval("EmployeeId") %>'
                                        Visible='<%# !Convert.ToBoolean(Eval("IsActive")) %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>
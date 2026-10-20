<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="DepartmentManagement.aspx.cs" Inherits="Organza.Departments.DepartmentManagement" Title="Departments" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Departments</h1>
            <div class="subtitle">Administration — manage the departments employees belong to.</div>
        </div>
        <a class="btn btn-ghost" href="../Employees/EmployeeManagement.aspx">Staff Directory</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="card">
        <h2>Add new department</h2>
        <div class="form-row">
            <div class="form-group">
                <label>Department name</label>
                <asp:TextBox ID="txtDepartmentName" runat="server" MaxLength="100" placeholder="e.g. Quality Assurance" />
            </div>
            <div class="form-group">
                <label>Department code</label>
                <asp:TextBox ID="txtDepartmentCode" runat="server" MaxLength="20" placeholder="e.g. QA" />
            </div>
            <div class="form-group">
                <label>Head of department</label>
                <asp:TextBox ID="txtHeadOfDepartment" runat="server" MaxLength="100" placeholder="e.g. Tanvir Hasan" />
            </div>
        </div>
        <asp:Button ID="btnAdd" runat="server" Text="Add department" CssClass="btn btn-accent" OnClick="btnAdd_Click" />
    </div>

    <div class="card">
        <h2>All departments</h2>
        <div class="table-wrap">
            <asp:GridView ID="gvDepartments" runat="server" CssClass="grid" AutoGenerateColumns="false"
                          DataKeyNames="DepartmentId"
                          OnRowCommand="gvDepartments_RowCommand" EmptyDataText="No departments found.">
                <Columns>
                    <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                    <asp:BoundField DataField="DepartmentCode" HeaderText="Code" />
                    <asp:BoundField DataField="HeadOfDepartment" HeaderText="Head of department" />
                    <asp:BoundField DataField="EmployeeCount" HeaderText="Employees" />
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
                                        CommandName="Deactivate" CommandArgument='<%# Eval("DepartmentId") %>'
                                        Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>' />
                            <asp:Button ID="btnReactivate" runat="server" Text="Reactivate" CssClass="btn btn-sm"
                                        CommandName="Reactivate" CommandArgument='<%# Eval("DepartmentId") %>'
                                        Visible='<%# !Convert.ToBoolean(Eval("IsActive")) %>' />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>
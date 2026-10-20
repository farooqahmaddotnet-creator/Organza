using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Employees
{
    public partial class EmployeeManagement : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureRole(this, "Admin");
            Page.Title = "Staff Directory";

            if (!IsPostBack)
            {
                BindDepartments();
                BindManagers();
                txtJoiningDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            }

            BindUsers();
        }

        private void BindDepartments()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var depts = db.Departments.OrderBy(d => d.DepartmentName)
                    .Select(d => new { d.DepartmentId, d.DepartmentName }).ToList();
                ddlDepartment.DataSource = depts;
                ddlDepartment.DataTextField = "DepartmentName";
                ddlDepartment.DataValueField = "DepartmentId";
                ddlDepartment.DataBind();
                ddlDepartment.Items.Insert(0, new System.Web.UI.WebControls.ListItem("-- Select department --", "0"));
            }
        }

        private void BindManagers()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var managers = db.Users
                    .Where(u => u.IsActive && (u.Role == "Manager" || u.Role == "Admin"))
                    .OrderBy(u => u.FullName)
                    .Select(u => new { u.EmployeeId, u.FullName }).ToList();
                ddlManager.DataSource = managers;
                ddlManager.DataTextField = "FullName";
                ddlManager.DataValueField = "EmployeeId";
                ddlManager.DataBind();
                ddlManager.Items.Insert(0, new System.Web.UI.WebControls.ListItem("-- None --", "0"));
            }
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string username = (txtUserName.Text ?? "").Trim();
            string fullName = (txtFullName.Text ?? "").Trim();
            string email = (txtEmail.Text ?? "").Trim();
            string phone = (txtPhone.Text ?? "").Trim();
            string designation = (txtDesignation.Text ?? "").Trim();
            string password = txtPassword.Text ?? "";

            if (username.Length < 3)
            {
                Common.ShowMessage(lblMessage, "Enter a username (at least 3 characters).", true);
                return;
            }
            if (!System.Text.RegularExpressions.Regex.IsMatch(username, "^[A-Za-z0-9._-]+$"))
            {
                Common.ShowMessage(lblMessage, "Username can only contain letters, digits, dot, underscore or dash.", true);
                return;
            }
            if (fullName.Length < 3)
            {
                Common.ShowMessage(lblMessage, "Enter the full name (at least 3 characters).", true);
                return;
            }
            if (email.Length > 0 && !email.Contains("@"))
            {
                Common.ShowMessage(lblMessage, "Enter a valid email address.", true);
                return;
            }
            if (password.Length < 6)
            {
                Common.ShowMessage(lblMessage, "Enter an initial password (at least 6 characters).", true);
                return;
            }

            int deptId;
            int.TryParse(ddlDepartment.SelectedValue, out deptId);
            int managerId;
            int.TryParse(ddlManager.SelectedValue, out managerId);

            DateTime joiningDate;
            if (!DateTime.TryParse(txtJoiningDate.Text, out joiningDate)) joiningDate = DateTime.Today;

            decimal basicSalary;
            if (!decimal.TryParse(txtBasicSalary.Text, out basicSalary) || basicSalary < 0) basicSalary = 0;

            try
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    bool exists = db.Users.Any(u =>
                        u.UserName.ToLower() == username.ToLower());
                    if (exists)
                    {
                        Common.ShowMessage(lblMessage, "A user with that username already exists.", true);
                        return;
                    }

                    string salt = Common.GenerateSalt();
                    var user = new Organza.App_Code.User
                    {
                        UserName = username,
                        Salt = salt,
                        PasswordHash = Common.ComputeHash(salt, password),
                        FullName = fullName,
                        Email = email.Length == 0 ? null : email,
                        Phone = phone.Length == 0 ? null : phone,
                        Role = ddlRole.SelectedValue,
                        DepartmentId = deptId == 0 ? null : (int?)deptId,
                        Designation = designation.Length == 0 ? null : designation,
                        JoiningDate = joiningDate,
                        ManagerId = managerId == 0 ? null : (int?)managerId,
                        BasicSalary = basicSalary,
                        IsActive = true,
                        CreatedOn = DateTime.Now
                    };
                    db.Users.InsertOnSubmit(user);
                    db.SubmitChanges();
                    db.Refresh(System.Data.Linq.RefreshMode.KeepCurrentValues, user);

                    // Seed a default salary structure so payroll can run immediately.
                    db.EmployeeSalaries.InsertOnSubmit(new Organza.App_Code.EmployeeSalary
                    {
                        EmployeeId = user.EmployeeId,
                        BasicPay = basicSalary,
                        HouseAllowance = 0,
                        TransportAllowance = 0,
                        MedicalAllowance = 0,
                        OtherAllowance = 0,
                        ProvidentFund = 0,
                        TaxPercent = 0,
                        EffectiveFrom = joiningDate,
                        IsActive = true
                    });
                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Employee added successfully.", false);
                txtUserName.Text = "";
                txtFullName.Text = "";
                txtEmail.Text = "";
                txtPhone.Text = "";
                txtDesignation.Text = "";
                txtBasicSalary.Text = "";
                txtPassword.Text = "";
                ddlDepartment.SelectedValue = "0";
                ddlManager.SelectedValue = "0";
                txtJoiningDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindUsers();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Add failed: " + ex.Message, true);
            }
        }

        protected void gvUsers_RowCommand(object source, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            int empId;
            if (!int.TryParse(e.CommandArgument.ToString(), out empId)) return;

            try
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var user = db.Users.FirstOrDefault(u => u.EmployeeId == empId);
                    if (user == null) return;

                    if (e.CommandName == "Deactivate")
                    {
                        if (user.Role == "Admin")
                        {
                            Common.ShowMessage(lblMessage, "Admin accounts cannot be deactivated.", true);
                            return;
                        }
                        if (string.Equals(user.UserName, Common.CurrentUserName, StringComparison.OrdinalIgnoreCase))
                        {
                            Common.ShowMessage(lblMessage, "You cannot deactivate your own account.", true);
                            return;
                        }
                        user.IsActive = false;
                        db.SubmitChanges();
                        Common.ShowMessage(lblMessage, "Employee deactivated.", false);
                    }
                    else if (e.CommandName == "Reactivate")
                    {
                        user.IsActive = true;
                        db.SubmitChanges();
                        Common.ShowMessage(lblMessage, "Employee reactivated.", false);
                    }
                }

                BindUsers();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Action failed: " + ex.Message, true);
            }
        }

        private void BindUsers()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var list = (from u in db.Users
                            join d in db.Departments on u.DepartmentId equals d.DepartmentId into dj
                            from d in dj.DefaultIfEmpty()
                            join m in db.Users on u.ManagerId equals m.EmployeeId into mj
                            from m in mj.DefaultIfEmpty()
                            orderby u.IsActive descending, u.FullName
                            select new
                            {
                                u.EmployeeId,
                                u.UserName,
                                u.FullName,
                                u.Role,
                                DepartmentName = d == null ? "—" : d.DepartmentName,
                                Designation = u.Designation ?? "—",
                                ManagerName = m == null ? "—" : m.FullName,
                                u.Phone,
                                u.BasicSalary,
                                u.IsActive
                            }).ToList();

                gvUsers.DataSource = list;
                gvUsers.DataBind();
            }
        }
    }
}
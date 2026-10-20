using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Departments
{
    public partial class DepartmentManagement : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureRole(this, "Admin");
            Page.Title = "Departments";

            BindDepartments();
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string name = (txtDepartmentName.Text ?? "").Trim();
            string code = (txtDepartmentCode.Text ?? "").Trim();
            string head = (txtHeadOfDepartment.Text ?? "").Trim();

            if (name.Length < 2)
            {
                Common.ShowMessage(lblMessage, "Enter a department name (at least 2 characters).", true);
                return;
            }
            if (code.Length < 1)
            {
                Common.ShowMessage(lblMessage, "Enter a department code (e.g. QA, HR, IT).", true);
                return;
            }

            try
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    bool nameTaken = db.Departments.Any(d =>
                        d.DepartmentName.ToLower() == name.ToLower());
                    if (nameTaken)
                    {
                        Common.ShowMessage(lblMessage, "A department with that name already exists.", true);
                        return;
                    }
                    bool codeTaken = db.Departments.Any(d =>
                        d.DepartmentCode.ToLower() == code.ToLower());
                    if (codeTaken)
                    {
                        Common.ShowMessage(lblMessage, "A department with that code already exists.", true);
                        return;
                    }

                    db.Departments.InsertOnSubmit(new Organza.App_Code.Department
                    {
                        DepartmentName = name,
                        DepartmentCode = code,
                        HeadOfDepartment = head.Length == 0 ? null : head,
                        IsActive = true
                    });
                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Department added successfully.", false);
                txtDepartmentName.Text = "";
                txtDepartmentCode.Text = "";
                txtHeadOfDepartment.Text = "";
                BindDepartments();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Add failed: " + ex.Message, true);
            }
        }

        protected void gvDepartments_RowCommand(object source, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            int deptId;
            if (!int.TryParse(e.CommandArgument.ToString(), out deptId)) return;

            try
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var dept = db.Departments.FirstOrDefault(d => d.DepartmentId == deptId);
                    if (dept == null) return;

                    if (e.CommandName == "Deactivate")
                    {
                        dept.IsActive = false;
                        db.SubmitChanges();
                        Common.ShowMessage(lblMessage, "Department deactivated.", false);
                    }
                    else if (e.CommandName == "Reactivate")
                    {
                        dept.IsActive = true;
                        db.SubmitChanges();
                        Common.ShowMessage(lblMessage, "Department reactivated.", false);
                    }
                }

                BindDepartments();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Action failed: " + ex.Message, true);
            }
        }

        private void BindDepartments()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var userDeptIds = db.Users.Select(u => u.DepartmentId).ToList();
                var counts = userDeptIds
                    .Where(id => id.HasValue)
                    .GroupBy(id => id.Value)
                    .ToDictionary(g => g.Key, g => g.Count());

                var list = db.Departments.ToList()
                    .OrderByDescending(d => d.IsActive)
                    .ThenBy(d => d.DepartmentName)
                    .Select(d => new
                    {
                        d.DepartmentId,
                        d.DepartmentName,
                        DepartmentCode = d.DepartmentCode ?? "",
                        HeadOfDepartment = string.IsNullOrEmpty(d.HeadOfDepartment) ? "—" : d.HeadOfDepartment,
                        EmployeeCount = counts.ContainsKey(d.DepartmentId) ? counts[d.DepartmentId] : 0,
                        d.IsActive
                    }).ToList();

                gvDepartments.DataSource = list;
                gvDepartments.DataBind();
            }
        }
    }
}
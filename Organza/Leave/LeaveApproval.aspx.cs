using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Leave
{
    public partial class LeaveApproval : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureRole(this, "Admin", "HR", "Manager");
            Page.Title = "Leave Approval";

            if (!IsPostBack)
            {
                BindDepartments();
                BindRequests();
            }
        }

        protected void ddlStatus_SelectedIndexChanged(object sender, EventArgs e)
        {
            BindRequests();
        }

        protected void ddlDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {
            BindRequests();
        }

        protected void gvRequests_RowCommand(object source, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Approve" && e.CommandName != "Reject") return;

            long requestId;
            if (!long.TryParse(e.CommandArgument.ToString(), out requestId)) return;

            // Remarks come from the row text box
            string remarks = "";
            var btn = (System.Web.UI.WebControls.Button)e.CommandSource;
            var cell = btn.Parent as System.Web.UI.WebControls.DataControlFieldCell;
            if (cell != null)
            {
                var row = cell.Parent as System.Web.UI.WebControls.GridViewRow;
                if (row != null)
                {
                    var txt = (System.Web.UI.WebControls.TextBox)row.FindControl("txtRemarks");
                    if (txt != null) remarks = (txt.Text ?? "").Trim();
                }
            }

            bool approve = e.CommandName == "Approve";
            string newStatus = approve ? "Approved" : "Rejected";

            try
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var request = db.LeaveRequests.FirstOrDefault(r => r.RequestId == requestId);
                    if (request == null)
                    {
                        Common.ShowMessage(lblMessage, "Request not found.", true);
                        return;
                    }
                    if (request.Status != "Pending")
                    {
                        Common.ShowMessage(lblMessage, "Only pending requests can be decided.", true);
                        return;
                    }

                    request.Status = newStatus;
                    request.ApprovedBy = Common.CurrentEmployeeId;
                    request.ApprovedOn = DateTime.Now;
                    request.Remarks = remarks;

                    if (approve)
                    {
                        int year = request.FromDate.Year;
                        var balance = db.LeaveBalances.FirstOrDefault(b =>
                            b.EmployeeId == request.EmployeeId &&
                            b.LeaveTypeId == request.LeaveTypeId &&
                            b.CalendarYear == year);

                        if (balance != null)
                        {
                            balance.UsedDays += request.TotalDays;
                        }
                        else
                        {
                            var type = db.LeaveTypes.FirstOrDefault(t => t.LeaveTypeId == request.LeaveTypeId);
                            db.LeaveBalances.InsertOnSubmit(new Organza.App_Code.LeaveBalance
                            {
                                EmployeeId = request.EmployeeId,
                                LeaveTypeId = request.LeaveTypeId,
                                CalendarYear = year,
                                TotalDays = type == null ? 0 : type.DaysPerYear,
                                UsedDays = request.TotalDays
                            });
                        }

                        // Reflect on attendance when leave dates are in the past or current
                        DateTime today = DateTime.Today;
                        var attendance = db.Attendances
                            .Where(a => a.EmployeeId == request.EmployeeId &&
                                        a.AttendanceDate >= request.FromDate &&
                                        a.AttendanceDate <= request.ToDate)
                            .ToList();
                        foreach (var a in attendance)
                        {
                            a.Status = "OnLeave";
                        }
                    }

                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage,
                    "Request #" + requestId + " " + newStatus.ToLower() + ".", false);
                BindRequests();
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
                var depts = db.Departments.Where(d => d.IsActive).OrderBy(d => d.DepartmentName)
                    .Select(d => new { d.DepartmentId, d.DepartmentName }).ToList();
                ddlDepartment.DataSource = depts;
                ddlDepartment.DataTextField = "DepartmentName";
                ddlDepartment.DataValueField = "DepartmentId";
                ddlDepartment.DataBind();
                ddlDepartment.Items.Insert(0, new System.Web.UI.WebControls.ListItem("All departments", "0"));
            }
        }

        private void BindRequests()
        {
            string status = ddlStatus.SelectedValue;
            int deptId = 0;
            int.TryParse(ddlDepartment.SelectedValue, out deptId);

            int filterEmployeeId = 0;
            bool onlyMine = false;

            if (Common.IsEmployee)
            {
                onlyMine = true;
                filterEmployeeId = Common.CurrentEmployeeId;
            }

            int managerId = 0;
            var teamIds = new System.Collections.Generic.List<int>();
            if (Common.IsManager)
            {
                managerId = Common.CurrentEmployeeId;
                using (OrganzaDataContext db2 = Common.CreateDataContext())
                {
                    teamIds = db2.Users
                        .Where(u => u.ManagerId == managerId)
                        .Select(u => u.EmployeeId)
                        .ToList();
                    teamIds.Add(managerId);
                }
            }

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var q = from r in db.LeaveRequests
                        join u in db.Users on r.EmployeeId equals u.EmployeeId
                        join d in db.Departments on u.DepartmentId equals d.DepartmentId into dj
                        from d in dj.DefaultIfEmpty()
                        join t in db.LeaveTypes on r.LeaveTypeId equals t.LeaveTypeId
                        where (status == "All" || r.Status == status)
                              && (deptId == 0 || u.DepartmentId == deptId)
                              && (!onlyMine || r.EmployeeId == filterEmployeeId)
                              && (teamIds.Count == 0 || teamIds.Contains(r.EmployeeId))
                        orderby r.Status == "Pending" ? 0 : 1, r.AppliedOn descending
                        select new
                        {
                            r.RequestId,
                            r.EmployeeId,
                            EmployeeName = u.FullName,
                            DepartmentName = d == null ? "—" : d.DepartmentName,
                            t.TypeName,
                            r.FromDate,
                            r.ToDate,
                            r.TotalDays,
                            r.Reason,
                            r.Status,
                            r.Remarks
                        };

                gvRequests.DataSource = q.ToList();
                gvRequests.DataBind();
            }
        }
    }
}

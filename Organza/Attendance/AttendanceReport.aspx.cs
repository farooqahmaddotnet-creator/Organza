using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Attendance
{
    public partial class AttendanceReport : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Attendance Report";

            if (!IsPostBack)
            {
                BindEmployees();
                DateTime from = DateTime.Today.AddDays(-14);
                txtFromDate.Text = from.ToString("yyyy-MM-dd");
                txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindReport();
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            BindReport();
        }

        private void BindEmployees()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var users = db.Users
                    .Where(u => u.IsActive)
                    .OrderBy(u => u.FullName)
                    .Select(u => new { u.EmployeeId, u.FullName })
                    .ToList();

                ddlEmployee.DataSource = users;
                ddlEmployee.DataTextField = "FullName";
                ddlEmployee.DataValueField = "EmployeeId";
                ddlEmployee.DataBind();

                if (Common.IsEmployee || Common.IsManager)
                {
                    ddlEmployee.SelectedValue = Common.CurrentEmployeeId.ToString();
                    ddlEmployee.Enabled = Common.IsManager;
                }
                else
                {
                    ddlEmployee.Items.Insert(0, new System.Web.UI.WebControls.ListItem("All employees", "0"));
                }
            }
        }

        private void BindReport()
        {
            DateTime fromDate, toDate;
            if (!DateTime.TryParse(txtFromDate.Text, out fromDate)) fromDate = DateTime.Today.AddDays(-14);
            if (!DateTime.TryParse(txtToDate.Text, out toDate)) toDate = DateTime.Today;
            if (toDate < fromDate) { DateTime t = fromDate; fromDate = toDate; toDate = t; }

            int empId = 0;
            int.TryParse(ddlEmployee.SelectedValue, out empId);
            if ((Common.IsEmployee || Common.IsManager) && empId == 0) empId = Common.CurrentEmployeeId;

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var records = (from a in db.Attendances
                               join u in db.Users on a.EmployeeId equals u.EmployeeId
                               join es in db.EmployeeShifts on u.EmployeeId equals es.EmployeeId into esj
                               from es in esj.Where(x => x.EffectiveFrom <= a.AttendanceDate &&
                                                        (x.EffectiveTo == null || x.EffectiveTo >= a.AttendanceDate))
                                            .OrderByDescending(x => x.EffectiveFrom)
                                            .Take(1).DefaultIfEmpty()
                               join s in db.Shifts on es.ShiftId equals s.ShiftId into sj
                               from s in sj.DefaultIfEmpty()
                               where a.AttendanceDate >= fromDate && a.AttendanceDate <= toDate
                                     && (empId == 0 || a.EmployeeId == empId)
                               orderby a.AttendanceDate descending, u.FullName
                               select new
                               {
                                   a.AttendanceDate,
                                   u.FullName,
                                   u.Designation,
                                   ShiftName = s == null ? "—" : s.ShiftName,
                                   a.Status,
                                   a.CheckInTime,
                                   a.CheckOutTime,
                                   a.WorkingMinutes,
                                   a.Remarks
                               }).ToList();

                litTotal.Text = records.Count.ToString();
                litPresent.Text = records.Count(r => r.Status == "Present").ToString();
                litAbsent.Text = records.Count(r => r.Status == "Absent").ToString();
                litLate.Text = records.Count(r => r.Status == "Late").ToString();

                gvAttendance.DataSource = records.Select(r => new
                {
                    r.AttendanceDate,
                    r.FullName,
                    r.Designation,
                    r.ShiftName,
                    r.Status,
                    r.CheckInTime,
                    r.CheckOutTime,
                    WorkingHoursText = r.WorkingMinutes.HasValue
                        ? string.Format("{0:0.00} h", r.WorkingMinutes.Value / 60.0)
                        : "—",
                    r.Remarks
                }).ToList();
                gvAttendance.DataBind();
            }
        }
    }
}

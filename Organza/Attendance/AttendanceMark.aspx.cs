using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Attendance
{
    public partial class AttendanceMark : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Mark Attendance";
            lblClock.InnerHtml = DateTime.Now.ToString("HH:mm:ss");

            bool manage = Common.CanManageAttendance;
            pnlTeam.Visible = manage;

            if (!IsPostBack)
            {
                BindMyStatus();
                if (manage)
                {
                    BindDepartments();
                    BindTeam();
                }
            }
            DataBind();
        }

        private void BindMyStatus()
        {
            int empId = Common.CurrentEmployeeId;
            DateTime today = DateTime.Today;

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var att = db.Attendances
                    .FirstOrDefault(a => a.EmployeeId == empId && a.AttendanceDate == today);

                if (att == null)
                {
                    lblMyStatus.InnerHtml = "<span class=\"badge badge-pending\">Not checked in</span>";
                    btnCheckOut.Visible = false;
                    btnCheckIn.Visible = true;
                    lblTimes.InnerHtml = "";
                }
                else
                {
                    lblMyStatus.InnerHtml = Badge(att.Status);
                    lblTimes.InnerHtml = string.Format(
                        "Check-in: {0:HH:mm} · Check-out: {1}",
                        att.CheckInTime ?? DateTime.MinValue,
                        att.CheckOutTime.HasValue ? att.CheckOutTime.Value.ToString("HH:mm") : "—");

                    btnCheckIn.Visible = att.CheckInTime == null;
                    btnCheckOut.Visible = att.CheckInTime != null && att.CheckOutTime == null;
                }
            }
        }

        protected void btnCheckIn_Click(object sender, EventArgs e)
        {
            try
            {
                int empId = Common.CurrentEmployeeId;
                DateTime today = DateTime.Today;
                DateTime now = DateTime.Now;
                string status = "Present";

                // Late detection: shift starts at 09:00 with 15 min grace (day shift default).
                DateTime shiftStart = today.AddHours(9);
                if (now > shiftStart.AddMinutes(15)) status = "Late";

                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var att = db.Attendances
                        .FirstOrDefault(a => a.EmployeeId == empId && a.AttendanceDate == today);

                    if (att == null)
                    {
                        att = new Organza.App_Code.Attendance
                        {
                            EmployeeId = empId,
                            AttendanceDate = today,
                            CheckInTime = now,
                            Status = status,
                            MarkedBy = empId
                        };
                        db.Attendances.InsertOnSubmit(att);
                    }
                    else
                    {
                        att.CheckInTime = now;
                        att.Status = status;
                        att.MarkedBy = empId;
                    }
                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Checked in at " + now.ToString("HH:mm:ss") + ".", false);
                BindMyStatus();
                if (pnlTeam.Visible) BindTeam();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Check-in failed: " + ex.Message, true);
            }
        }

        protected void btnCheckOut_Click(object sender, EventArgs e)
        {
            try
            {
                int empId = Common.CurrentEmployeeId;
                DateTime today = DateTime.Today;
                DateTime now = DateTime.Now;

                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var att = db.Attendances
                        .FirstOrDefault(a => a.EmployeeId == empId && a.AttendanceDate == today);

                    if (att == null || att.CheckInTime == null)
                    {
                        Common.ShowMessage(lblMessage, "Please check in first.", true);
                        return;
                    }

                    att.CheckOutTime = now;
                    if (att.CheckInTime.HasValue)
                    {
                        att.WorkingMinutes = (int)(now - att.CheckInTime.Value).TotalMinutes;
                    }
                    att.MarkedBy = empId;
                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Checked out at " + now.ToString("HH:mm:ss") + ".", false);
                BindMyStatus();
                if (pnlTeam.Visible) BindTeam();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Check-out failed: " + ex.Message, true);
            }
        }

        protected void ddlDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {
            BindTeam();
        }

        protected void btnLoadTeam_Click(object sender, EventArgs e)
        {
            BindTeam();
        }

        protected void gvTeam_RowCommand(object source, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName != "MarkPresent" && e.CommandName != "MarkAbsent") return;

            int empId;
            if (!int.TryParse(e.CommandArgument.ToString(), out empId)) return;

            try
            {
                DateTime today = DateTime.Today;
                DateTime now = DateTime.Now;
                string status = e.CommandName == "MarkPresent" ? "Present" : "Absent";

                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var att = db.Attendances
                        .FirstOrDefault(a => a.EmployeeId == empId && a.AttendanceDate == today);

                    if (att == null)
                    {
                        att = new Organza.App_Code.Attendance
                        {
                            EmployeeId = empId,
                            AttendanceDate = today,
                            Status = status,
                            CheckInTime = status == "Present" ? now : (DateTime?)null,
                            MarkedBy = Common.CurrentEmployeeId
                        };
                        db.Attendances.InsertOnSubmit(att);
                    }
                    else
                    {
                        att.Status = status;
                        if (status == "Present" && att.CheckInTime == null) att.CheckInTime = now;
                        att.MarkedBy = Common.CurrentEmployeeId;
                    }
                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Attendance updated for employee #" + empId + ".", false);
                BindTeam();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Update failed: " + ex.Message, true);
            }
        }

        private void BindDepartments()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var depts = db.Departments
                    .Where(d => d.IsActive)
                    .OrderBy(d => d.DepartmentName)
                    .Select(d => new { d.DepartmentId, d.DepartmentName })
                    .ToList();

                ddlDepartment.DataSource = depts;
                ddlDepartment.DataTextField = "DepartmentName";
                ddlDepartment.DataValueField = "DepartmentId";
                ddlDepartment.DataBind();
                ddlDepartment.Items.Insert(0, new System.Web.UI.WebControls.ListItem("All departments", "0"));
            }
        }

        private void BindTeam()
        {
            DateTime today = DateTime.Today;
            int deptId = 0;
            int.TryParse(ddlDepartment.SelectedValue, out deptId);

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var q = from u in db.Users
                        join d in db.Departments on u.DepartmentId equals d.DepartmentId into dj
                        from d in dj.DefaultIfEmpty()
                        join es in db.EmployeeShifts on u.EmployeeId equals es.EmployeeId into esj
                        from es in esj.Where(x => x.EffectiveFrom <= today && (x.EffectiveTo == null || x.EffectiveTo >= today))
                                    .OrderByDescending(x => x.EffectiveFrom).Take(1).DefaultIfEmpty()
                        join s in db.Shifts on es.ShiftId equals s.ShiftId into sj
                        from s in sj.DefaultIfEmpty()
                        join a in db.Attendances on new { u.EmployeeId, AttendanceDate = today }
                            equals new { a.EmployeeId, a.AttendanceDate } into aj
                        from a in aj.DefaultIfEmpty()
                        where u.IsActive
                              && (deptId == 0 || u.DepartmentId == deptId)
                              && u.EmployeeId != Common.CurrentEmployeeId
                        orderby u.FullName
                        select new
                        {
                            u.EmployeeId,
                            u.FullName,
                            u.Designation,
                            DepartmentName = d == null ? "—" : d.DepartmentName,
                            ShiftName = s == null ? "—" : s.ShiftName,
                            StatusText = a == null ? "Not marked" : a.Status,
                            a.CheckInTime,
                            a.CheckOutTime
                        };

                gvTeam.DataSource = q.ToList();
                gvTeam.DataBind();
            }
        }

        private static string Badge(string status)
        {
            switch (status)
            {
                case "Present": return "<span class=\"badge badge-present\">Present</span>";
                case "Late": return "<span class=\"badge badge-late\">Late</span>";
                case "Absent": return "<span class=\"badge badge-absent\">Absent</span>";
                case "HalfDay": return "<span class=\"badge badge-halftday\">Half day</span>";
                case "OnLeave": return "<span class=\"badge badge-onleave\">On leave</span>";
                default: return "<span class=\"badge badge-pending\">" + status + "</span>";
            }
        }
    }
}

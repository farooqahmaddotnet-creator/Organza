using System;
using System.Collections.Generic;
using System.Linq;
using Organza.App_Code;

namespace Organza.Attendance
{
    public partial class ScheduleManagement : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Shift Schedule";

            bool admin = Common.IsHRorAdmin;
            pnlShiftAdmin.Visible = admin;

            if (!IsPostBack)
            {
                BindShifts();
                BindEmployees();
                BindShiftDropdown();
                txtEffectiveFrom.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindSchedule();
            }
        }

        private static string FormatTime(DateTime value)
        {
            return value.ToString("HH:mm");
        }

        private void BindShifts()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var shifts = db.Shifts
                    .Where(s => s.IsActive)
                    .OrderBy(s => s.ShiftId)
                    .Select(s => new
                    {
                        s.ShiftId,
                        s.ShiftName,
                        StartTime = s.StartTime.TimeOfDay,
                        EndTime = s.EndTime.TimeOfDay,
                        s.GraceMinutes
                    })
                    .ToList()
                    .Select(s => new
                    {
                        s.ShiftId,
                        s.ShiftName,
                        StartTime = FormatTime(DateTime.Today.Add(s.StartTime)),
                        EndTime = FormatTime(DateTime.Today.Add(s.EndTime)),
                        s.GraceMinutes
                    })
                    .ToList();

                gvShifts.DataSource = shifts;
                gvShifts.DataBind();
            }
        }

        private void BindShiftDropdown()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var shifts = db.Shifts.Where(s => s.IsActive)
                    .OrderBy(s => s.ShiftId)
                    .Select(s => new { s.ShiftId, s.ShiftName })
                    .ToList();
                ddlShift.DataSource = shifts;
                ddlShift.DataTextField = "ShiftName";
                ddlShift.DataValueField = "ShiftId";
                ddlShift.DataBind();
            }
        }

        private void BindEmployees()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var users = db.Users.Where(u => u.IsActive).OrderBy(u => u.FullName)
                    .Select(u => new { u.EmployeeId, u.FullName }).ToList();
                ddlEmployee.DataSource = users;
                ddlEmployee.DataTextField = "FullName";
                ddlEmployee.DataValueField = "EmployeeId";
                ddlEmployee.DataBind();
            }
        }

        private void BindSchedule()
        {
            DateTime today = DateTime.Today;
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var list = (from es in db.EmployeeShifts
                            join u in db.Users on es.EmployeeId equals u.EmployeeId
                            join d in db.Departments on u.DepartmentId equals d.DepartmentId into dj
                            from d in dj.DefaultIfEmpty()
                            join s in db.Shifts on es.ShiftId equals s.ShiftId
                            where es.EffectiveFrom <= today && (es.EffectiveTo == null || es.EffectiveTo >= today)
                            orderby u.FullName
                            select new
                            {
                                es.EmployeeId,
                                u.FullName,
                                DepartmentName = d == null ? "—" : d.DepartmentName,
                                s.ShiftName,
                                s.StartTime,
                                s.EndTime,
                                es.EffectiveFrom,
                                es.EffectiveTo,
                                es.WorkingDays
                            })
                            .ToList()
                            .Select(x => new
                            {
                                x.EmployeeId,
                                x.FullName,
                                x.DepartmentName,
                                x.ShiftName,
                                StartTime = FormatTime(x.StartTime),
                                EndTime = FormatTime(x.EndTime),
                                x.EffectiveFrom,
                                x.EffectiveTo,
                                WorkingDaysText = ExpandDays(x.WorkingDays)
                            })
                            .ToList();

                gvSchedule.DataSource = list;
                gvSchedule.DataBind();
            }
        }

        internal static string ExpandDays(string workingDays)
        {
            if (string.IsNullOrWhiteSpace(workingDays)) return "—";
            string[] parts = workingDays.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
            string[] names = { "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" };
            var result = new List<string>();
            foreach (string p in parts)
            {
                int idx;
                if (int.TryParse(p.Trim(), out idx) && idx >= 1 && idx <= 7)
                {
                    result.Add(names[idx - 1]);
                }
            }
            return result.Count > 0 ? string.Join(", ", result.ToArray()) : workingDays;
        }

        protected void btnSaveShift_Click(object sender, EventArgs e)
        {
            if (!Common.IsHRorAdmin) return;

            try
            {
                string name = (txtShiftName.Text ?? "").Trim();
                if (name.Length == 0)
                {
                    Common.ShowMessage(lblMessage, "Shift name is required.", true);
                    return;
                }

                TimeSpan start, end;
                if (!TimeSpan.TryParse(txtStartTime.Text, out start) || !TimeSpan.TryParse(txtEndTime.Text, out end))
                {
                    Common.ShowMessage(lblMessage, "Enter valid start and end times (HH:mm).", true);
                    return;
                }

                int grace;
                if (!int.TryParse(txtGrace.Text, out grace) || grace < 0) grace = 15;

                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var existing = db.Shifts.FirstOrDefault(s =>
                        s.ShiftName.ToLower() == name.ToLower() && s.IsActive);

                    if (existing == null)
                    {
                        db.Shifts.InsertOnSubmit(new Organza.App_Code.Shift
                        {
                            ShiftName = name,
                            StartTime = DateTime.Today.Add(start),
                            EndTime = DateTime.Today.Add(end),
                            GraceMinutes = grace,
                            IsActive = true
                        });
                        Common.ShowMessage(lblMessage, "Shift \"" + name + "\" created.", false);
                    }
                    else
                    {
                        existing.StartTime = DateTime.Today.Add(start);
                        existing.EndTime = DateTime.Today.Add(end);
                        existing.GraceMinutes = grace;
                        Common.ShowMessage(lblMessage, "Shift \"" + name + "\" updated.", false);
                    }
                    db.SubmitChanges();
                }

                txtShiftName.Text = "";
                txtGrace.Text = "15";
                BindShifts();
                BindShiftDropdown();
                BindSchedule();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Save failed: " + ex.Message, true);
            }
        }

        protected void gvShifts_RowEditing(object source, System.Web.UI.WebControls.GridViewEditEventArgs e)
        {
            gvShifts.EditIndex = e.NewEditIndex;
            BindShifts();
        }

        protected void gvShifts_RowCancelingEdit(object source, System.Web.UI.WebControls.GridViewCancelEditEventArgs e)
        {
            gvShifts.EditIndex = -1;
            BindShifts();
        }

        protected void gvShifts_RowUpdating(object source, System.Web.UI.WebControls.GridViewUpdateEventArgs e)
        {
            if (!Common.IsHRorAdmin) return;

            int shiftId = Convert.ToInt32(gvShifts.DataKeys[e.RowIndex].Value);
            var txtName = (System.Web.UI.WebControls.TextBox)gvShifts.Rows[e.RowIndex].FindControl("txtName");
            var txtStart = (System.Web.UI.WebControls.TextBox)gvShifts.Rows[e.RowIndex].FindControl("txtStart");
            var txtEnd = (System.Web.UI.WebControls.TextBox)gvShifts.Rows[e.RowIndex].FindControl("txtEnd");

            TimeSpan start, end;
            if (!TimeSpan.TryParse(txtStart.Text, out start) || !TimeSpan.TryParse(txtEnd.Text, out end))
            {
                Common.ShowMessage(lblMessage, "Invalid shift times.", true);
                return;
            }

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var shift = db.Shifts.FirstOrDefault(s => s.ShiftId == shiftId);
                if (shift == null) return;
                shift.ShiftName = txtName.Text.Trim();
                shift.StartTime = DateTime.Today.Add(start);
                shift.EndTime = DateTime.Today.Add(end);
                db.SubmitChanges();
            }

            Common.ShowMessage(lblMessage, "Shift updated.", false);
            gvShifts.EditIndex = -1;
            BindShifts();
            BindShiftDropdown();
            BindSchedule();
        }

        protected void gvShifts_RowDeleting(object source, System.Web.UI.WebControls.GridViewDeleteEventArgs e)
        {
            if (!Common.IsHRorAdmin) return;

            int shiftId = Convert.ToInt32(gvShifts.DataKeys[e.RowIndex].Value);
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var shift = db.Shifts.FirstOrDefault(s => s.ShiftId == shiftId);
                if (shift == null) return;

                DateTime today = DateTime.Today;
                bool inUse = db.EmployeeShifts.Any(es =>
                    es.ShiftId == shiftId &&
                    es.EffectiveFrom <= today &&
                    (es.EffectiveTo == null || es.EffectiveTo >= today));

                if (inUse)
                {
                    Common.ShowMessage(lblMessage, "Shift is currently assigned to employees and cannot be deleted.", true);
                    return;
                }

                shift.IsActive = false;
                db.SubmitChanges();
            }

            Common.ShowMessage(lblMessage, "Shift deactivated.", false);
            BindShifts();
            BindShiftDropdown();
            BindSchedule();
        }

        protected void btnAssignShift_Click(object sender, EventArgs e)
        {
            try
            {
                int empId, shiftId;
                if (!int.TryParse(ddlEmployee.SelectedValue, out empId) || !int.TryParse(ddlShift.SelectedValue, out shiftId))
                {
                    Common.ShowMessage(lblMessage, "Select an employee and a shift.", true);
                    return;
                }

                DateTime from;
                if (!DateTime.TryParse(txtEffectiveFrom.Text, out from)) from = DateTime.Today;

                DateTime? to = null;
                if (!string.IsNullOrWhiteSpace(txtEffectiveTo.Text))
                {
                    DateTime parsed;
                    if (DateTime.TryParse(txtEffectiveTo.Text, out parsed)) to = parsed;
                }

                string days = (txtWorkingDays.Text ?? "1,2,3,4,5").Trim();

                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var open = db.EmployeeShifts.Where(es =>
                        es.EmployeeId == empId &&
                        es.EffectiveFrom <= from &&
                        (es.EffectiveTo == null || es.EffectiveTo >= from)).ToList();

                    foreach (var es in open)
                    {
                        if (es.EffectiveFrom < from)
                        {
                            es.EffectiveTo = from.AddDays(-1);
                        }
                        else
                        {
                            db.EmployeeShifts.DeleteOnSubmit(es);
                        }
                    }

                    db.EmployeeShifts.InsertOnSubmit(new Organza.App_Code.EmployeeShift
                    {
                        EmployeeId = empId,
                        ShiftId = shiftId,
                        EffectiveFrom = from,
                        EffectiveTo = to,
                        WorkingDays = days
                    });
                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Shift assigned successfully.", false);
                BindSchedule();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Assignment failed: " + ex.Message, true);
            }
        }
    }
}

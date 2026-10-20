using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Leave
{
    public partial class LeaveApply : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Apply for Leave";

            if (!IsPostBack)
            {
                BindLeaveTypes();
                txtFromDate.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd");
                txtToDate.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd");
                UpdateBalanceAndDays();
                BindMyRequests();
            }
            DataBind();
        }

        private void BindLeaveTypes()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var types = db.LeaveTypes.Where(t => t.IsActive).OrderBy(t => t.LeaveTypeId)
                    .Select(t => new { t.LeaveTypeId, t.TypeName, t.DaysPerYear, t.IsPaid })
                    .ToList();

                ddlLeaveType.DataSource = types;
                ddlLeaveType.DataTextField = "TypeName";
                ddlLeaveType.DataValueField = "LeaveTypeId";
                ddlLeaveType.DataBind();

                if (ddlLeaveType.Items.Count > 0)
                {
                    ddlLeaveType.Items.Insert(0, new System.Web.UI.WebControls.ListItem("-- Select leave type --", "0"));
                }
            }
        }

        protected void ddlLeaveType_SelectedIndexChanged(object sender, EventArgs e)
        {
            UpdateBalanceAndDays();
        }

        protected void txtDates_Changed(object sender, EventArgs e)
        {
            UpdateBalanceAndDays();
        }

        private void UpdateBalanceAndDays()
        {
            int empId = Common.CurrentEmployeeId;
            int year = DateTime.Today.Year;

            DateTime from, to;
            if (!DateTime.TryParse(txtFromDate.Text, out from)) from = DateTime.Today;
            if (!DateTime.TryParse(txtToDate.Text, out to)) to = from;

            decimal days = from <= to ? Common.CalculateLeaveDays(from, to) : 0;
            litDays.Text = days.ToString("0.#") + " day(s)";

            int leaveTypeId = 0;
            int.TryParse(ddlLeaveType.SelectedValue, out leaveTypeId);
            if (leaveTypeId == 0)
            {
                litBalance.Text = "—";
                return;
            }

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var balance = db.LeaveBalances
                    .FirstOrDefault(b => b.EmployeeId == empId && b.LeaveTypeId == leaveTypeId && b.CalendarYear == year);

                if (balance == null)
                {
                    var type = db.LeaveTypes.FirstOrDefault(t => t.LeaveTypeId == leaveTypeId);
                    decimal total = type == null ? 0 : type.DaysPerYear;
                    balance = new Organza.App_Code.LeaveBalance
                    {
                        EmployeeId = empId,
                        LeaveTypeId = leaveTypeId,
                        CalendarYear = year,
                        TotalDays = total,
                        UsedDays = 0
                    };
                    db.LeaveBalances.InsertOnSubmit(balance);
                    db.SubmitChanges();
                }

                decimal remaining = balance.TotalDays - balance.UsedDays;
                litBalance.Text = string.Format("{0:0.#} remaining (total {1:0.#}, used {2:0.#})",
                    remaining, balance.TotalDays, balance.UsedDays);
            }
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            try
            {
                int leaveTypeId = 0;
                int.TryParse(ddlLeaveType.SelectedValue, out leaveTypeId);

                DateTime from, to;
                if (!DateTime.TryParse(txtFromDate.Text, out from) || !DateTime.TryParse(txtToDate.Text, out to))
                {
                    Common.ShowMessage(lblMessage, "Select valid from and to dates.", true);
                    return;
                }

                string reason = (txtReason.Text ?? "").Trim();
                if (leaveTypeId == 0)
                {
                    Common.ShowMessage(lblMessage, "Please choose a leave type.", true);
                    return;
                }
                if (to < from)
                {
                    Common.ShowMessage(lblMessage, "To date must be on or after the from date.", true);
                    return;
                }
                if (reason.Length < 5)
                {
                    Common.ShowMessage(lblMessage, "Please provide a short reason (at least 5 characters).", true);
                    return;
                }

                decimal days = Common.CalculateLeaveDays(from, to);
                int empId = Common.CurrentEmployeeId;
                int year = DateTime.Today.Year;

                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var balance = db.LeaveBalances
                        .FirstOrDefault(b => b.EmployeeId == empId && b.LeaveTypeId == leaveTypeId && b.CalendarYear == year);

                    decimal remaining = balance == null ? 0 : (balance.TotalDays - balance.UsedDays);

                    // Allow unpaid leave without balance check
                    var type = db.LeaveTypes.First(t => t.LeaveTypeId == leaveTypeId);
                    if (type.IsPaid && remaining < days)
                    {
                        Common.ShowMessage(lblMessage,
                            string.Format("Insufficient balance. You have {0:0.#} day(s) remaining for this leave type.", remaining),
                            true);
                        return;
                    }

                    bool overlap = db.LeaveRequests.Any(r =>
                        r.EmployeeId == empId &&
                        r.Status == "Pending" &&
                        r.FromDate <= to && r.ToDate >= from);

                    if (overlap)
                    {
                        Common.ShowMessage(lblMessage, "You already have a pending leave request overlapping these dates.", true);
                        return;
                    }

                    db.LeaveRequests.InsertOnSubmit(new Organza.App_Code.LeaveRequest
                    {
                        EmployeeId = empId,
                        LeaveTypeId = leaveTypeId,
                        FromDate = from,
                        ToDate = to,
                        TotalDays = days,
                        Reason = reason,
                        Status = "Pending",
                        AppliedOn = DateTime.Now
                    });
                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Leave request submitted for approval.", false);
                txtReason.Text = "";
                BindMyRequests();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Submission failed: " + ex.Message, true);
            }
        }

        private void BindMyRequests()
        {
            int empId = Common.CurrentEmployeeId;
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var list = (from r in db.LeaveRequests
                            join t in db.LeaveTypes on r.LeaveTypeId equals t.LeaveTypeId
                            join u in db.Users on r.ApprovedBy equals u.EmployeeId into uj
                            from u in uj.DefaultIfEmpty()
                            where r.EmployeeId == empId
                            orderby r.AppliedOn descending
                            select new
                            {
                                r.RequestId,
                                t.TypeName,
                                r.FromDate,
                                r.ToDate,
                                r.TotalDays,
                                r.Reason,
                                r.Status,
                                r.AppliedOn,
                                ApproverName = u == null ? "—" : u.FullName,
                                r.Remarks
                            }).ToList();

                gvMyRequests.DataSource = list;
                gvMyRequests.DataBind();
            }
        }
    }
}

using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Leave
{
    public partial class LeaveBalance : System.Web.UI.Page
    {
        private int _targetEmployeeId;
        private int _year;

        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Leave Balance";

            bool privileged = Common.CanApproveLeave;
            pnlAdmin.Visible = privileged;

            if (!IsPostBack)
            {
                if (privileged) BindEmployees();
                BindYears();
                _year = DateTime.Today.Year;
                _targetEmployeeId = privileged ? 0 : Common.CurrentEmployeeId;
            }
            else
            {
                if (!int.TryParse(ddlYear.SelectedValue, out _year)) _year = DateTime.Today.Year;
                int.TryParse(ddlEmployee.SelectedValue, out _targetEmployeeId);
                if (!privileged) _targetEmployeeId = Common.CurrentEmployeeId;
            }

            if (_targetEmployeeId == 0) _targetEmployeeId = Common.CurrentEmployeeId;

            if (privileged)
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var u = db.Users.FirstOrDefault(x => x.EmployeeId == _targetEmployeeId);
                    balanceHeading.InnerHtml = u == null
                        ? "Employee balance"
                        : "Leave balance — " + System.Net.WebUtility.HtmlEncode(u.FullName);
                }
            }
            else
            {
                balanceHeading.InnerHtml = "My balance — " + _year;
            }

            BindBalance();
            BindHistory();
        }

        protected void ddlEmployee_SelectedIndexChanged(object sender, EventArgs e)
        {
            int id;
            _targetEmployeeId = int.TryParse(ddlEmployee.SelectedValue, out id) ? id : Common.CurrentEmployeeId;
            BindBalance();
            BindHistory();
        }

        protected void ddlYear_SelectedIndexChanged(object sender, EventArgs e)
        {
            int.TryParse(ddlYear.SelectedValue, out _year);
            if (_year == 0) _year = DateTime.Today.Year;
            BindBalance();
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

        private void BindYears()
        {
            int y = DateTime.Today.Year;
            ddlYear.Items.Clear();
            for (int i = y - 2; i <= y; i++)
            {
                ddlYear.Items.Add(i.ToString());
            }
            ddlYear.SelectedValue = y.ToString();
        }

        private void BindBalance()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var balances = (from b in db.LeaveBalances
                                join t in db.LeaveTypes on b.LeaveTypeId equals t.LeaveTypeId
                                where b.EmployeeId == _targetEmployeeId && b.CalendarYear == _year
                                orderby t.LeaveTypeId
                                select new
                                {
                                    t.TypeName,
                                    b.TotalDays,
                                    b.UsedDays,
                                    RemainingDays = b.TotalDays - b.UsedDays,
                                    t.IsPaid
                                }).ToList();

                gvBalance.DataSource = balances.Select(b => new
                {
                    b.TypeName,
                    b.TotalDays,
                    b.UsedDays,
                    b.RemainingDays,
                    IsPaidText = b.IsPaid ? "Yes" : "No"
                }).ToList();
                gvBalance.DataBind();
            }
        }

        private void BindHistory()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var history = (from r in db.LeaveRequests
                               join t in db.LeaveTypes on r.LeaveTypeId equals t.LeaveTypeId
                               where r.EmployeeId == _targetEmployeeId
                               orderby r.AppliedOn descending
                               select new
                               {
                                   t.TypeName,
                                   r.FromDate,
                                   r.ToDate,
                                   r.TotalDays,
                                   r.Status,
                                   r.Reason
                               }).ToList();

                gvHistory.DataSource = history;
                gvHistory.DataBind();
            }
        }
    }
}

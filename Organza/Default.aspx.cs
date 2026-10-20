using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using Organza.App_Code;

namespace Organza
{
    public partial class DefaultPage : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Dashboard";
            lblToday.InnerHtml = DateTime.Now.ToString("dddd, dd MMMM yyyy");

            if (!IsPostBack)
            {
                BindPayMonthYear();
                BindStats();
                BindNotices();
            }
            DataBind();
        }

        protected void btnRefreshPayroll_Click(object sender, EventArgs e)
        {
            BindPayrollAdo();
        }

        private void BindPayMonthYear()
        {
            if (ddlPayMonth.Items.Count == 0)
            {
                for (int m = 1; m <= 12; m++)
                {
                    ddlPayMonth.Items.Add(new System.Web.UI.WebControls.ListItem(
                        new DateTime(2000, m, 1).ToString("MMMM"), m.ToString()));
                }
                ddlPayMonth.SelectedValue = DateTime.Now.AddMonths(-1).Month.ToString();
            }

            if (ddlPayYear.Items.Count == 0)
            {
                int y = DateTime.Now.Year;
                for (int i = y - 2; i <= y + 1; i++)
                {
                    ddlPayYear.Items.Add(i.ToString());
                }
                ddlPayYear.SelectedValue = y.ToString();
            }
        }

        /// <summary>
        /// Dashboard counters via LINQ to SQL.
        /// </summary>
        private void BindStats()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                litEmployees.Text = db.Users.Count(u => u.IsActive).ToString();

                DateTime today = DateTime.Today;
                litPresent.Text = db.Attendances
                    .Count(a => a.AttendanceDate == today &&
                                (a.Status == "Present" || a.Status == "Late" || a.Status == "HalfDay"))
                    .ToString();

                litPendingLeave.Text = db.LeaveRequests.Count(r => r.Status == "Pending").ToString();

                DateTime now = DateTime.Now;
                litNotices.Text = db.Notices.Count(n =>
                    n.IsActive &&
                    (n.PublishFrom == null || n.PublishFrom <= now) &&
                    (n.PublishTo == null || n.PublishTo >= now)).ToString();
            }
        }

        /// <summary>
        /// Payroll snapshot via ADO.NET SqlDataReader (as required by the assignment stack).
        /// </summary>
        private void BindPayrollAdo()
        {
            int month = int.Parse(ddlPayMonth.SelectedValue);
            int year = int.Parse(ddlPayYear.SelectedValue);

            const string sql = @"
                SELECT COUNT(*) AS PaidCount,
                       ISNULL(SUM(GrossPay), 0) AS TotalGross,
                       ISNULL(SUM(NetPay), 0) AS TotalNet
                FROM dbo.PayrollRuns
                WHERE PayMonth = @m AND PayYear = @y AND Status IN ('Paid','Finalized')";

            using (SqlConnection con = new SqlConnection(Common.ConnectionString))
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@m", month);
                cmd.Parameters.AddWithValue("@y", year);
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    if (rdr.Read())
                    {
                        litPaidCount.Text = rdr.GetInt32(0).ToString();
                        litGross.Text = rdr.GetDecimal(1).ToString("N2");
                        litNet.Text = rdr.GetDecimal(2).ToString("N2");
                    }
                    else
                    {
                        litPaidCount.Text = "0";
                        litGross.Text = "0.00";
                        litNet.Text = "0.00";
                    }
                }
            }
        }

        private void BindNotices()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                DateTime now = DateTime.Now;
                var list = (from n in db.Notices
                            join u in db.Users on n.CreatedBy equals u.EmployeeId
                            where n.IsActive
                                  && (n.PublishFrom == null || n.PublishFrom <= now)
                                  && (n.PublishTo == null || n.PublishTo >= now)
                            orderby n.CreatedOn descending
                            select new
                            {
                                n.NoticeId,
                                n.Title,
                                n.Content,
                                n.Category,
                                n.Priority,
                                n.CreatedOn,
                                CreatorName = u.FullName
                            }).Take(4).ToList();

                rptTopNotices.DataSource = list;
                rptTopNotices.DataBind();
            }
        }
    }
}

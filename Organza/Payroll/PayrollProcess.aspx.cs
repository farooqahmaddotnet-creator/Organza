using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Payroll
{
    public partial class PayrollProcess : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureRole(this, "Admin", "HR");
            Page.Title = "Process Payroll";

            if (!IsPostBack)
            {
                BindMonthYear();
                BindPayroll();
            }
        }

        private void BindMonthYear()
        {
            if (ddlMonth.Items.Count == 0)
            {
                for (int m = 1; m <= 12; m++)
                {
                    ddlMonth.Items.Add(new System.Web.UI.WebControls.ListItem(
                        new DateTime(2000, m, 1).ToString("MMMM"), m.ToString()));
                }
                ddlMonth.SelectedValue = DateTime.Now.Month.ToString();
            }

            if (ddlYear.Items.Count == 0)
            {
                int y = DateTime.Now.Year;
                for (int i = y - 2; i <= y + 1; i++)
                {
                    ddlYear.Items.Add(i.ToString());
                }
                ddlYear.SelectedValue = y.ToString();
            }
        }

        private int SelectedMonth { get { return int.Parse(ddlMonth.SelectedValue); } }
        private int SelectedYear { get { return int.Parse(ddlYear.SelectedValue); } }

        protected void btnCompute_Click(object sender, EventArgs e)
        {
            try
            {
                int month = SelectedMonth;
                int year = SelectedYear;
                int processedBy = Common.CurrentEmployeeId;

                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var employees = db.Users.Where(u => u.IsActive).Select(u => u.EmployeeId).ToList();

                    foreach (int empId in employees)
                    {
                        var salary = db.EmployeeSalaries
                            .Where(s => s.EmployeeId == empId && s.IsActive && s.EffectiveFrom <= new DateTime(year, month, 1))
                            .OrderByDescending(s => s.EffectiveFrom)
                            .FirstOrDefault();

                        if (salary == null) continue;

                        decimal allowances = salary.HouseAllowance + salary.TransportAllowance +
                                             salary.MedicalAllowance + salary.OtherAllowance;
                        decimal gross = salary.BasicPay + allowances;
                        decimal tax = Math.Round(gross * salary.TaxPercent / 100m, 2);
                        decimal deductions = salary.ProvidentFund + tax;
                        decimal net = gross - deductions;

                        var existing = db.PayrollRuns.FirstOrDefault(p =>
                            p.EmployeeId == empId && p.PayMonth == month && p.PayYear == year);

                        if (existing == null)
                        {
                            db.PayrollRuns.InsertOnSubmit(new Organza.App_Code.PayrollRun
                            {
                                EmployeeId = empId,
                                PayMonth = month,
                                PayYear = year,
                                BasicPay = salary.BasicPay,
                                Allowances = allowances,
                                GrossPay = gross,
                                Deductions = deductions,
                                NetPay = net,
                                Status = "Draft",
                                ProcessedBy = processedBy,
                                ProcessedOn = DateTime.Now
                            });
                        }
                        else if (existing.Status == "Draft")
                        {
                            existing.BasicPay = salary.BasicPay;
                            existing.Allowances = allowances;
                            existing.GrossPay = gross;
                            existing.Deductions = deductions;
                            existing.NetPay = net;
                            existing.ProcessedBy = processedBy;
                            existing.ProcessedOn = DateTime.Now;
                        }
                    }

                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Payroll computed for " + ddlMonth.SelectedItem.Text + " " + year + ".", false);
                BindPayroll();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Compute failed: " + ex.Message, true);
            }
        }

        protected void btnFinalize_Click(object sender, EventArgs e)
        {
            int month = SelectedMonth, year = SelectedYear;
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var drafts = db.PayrollRuns
                    .Where(p => p.PayMonth == month && p.PayYear == year && p.Status == "Draft")
                    .ToList();

                if (drafts.Count == 0)
                {
                    Common.ShowMessage(lblMessage, "No draft payroll rows to finalize.", true);
                    return;
                }

                foreach (var p in drafts) p.Status = "Finalized";
                db.SubmitChanges();
            }

            Common.ShowMessage(lblMessage, draftsCountText(month, year), false);
            BindPayroll();
        }

        private static string draftsCountText(int month, int year)
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                int c = db.PayrollRuns.Count(p => p.PayMonth == month && p.PayYear == year && p.Status == "Finalized");
                return c + " payroll row(s) finalized.";
            }
        }

        protected void btnMarkPaid_Click(object sender, EventArgs e)
        {
            int month = SelectedMonth, year = SelectedYear;
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var finalized = db.PayrollRuns
                    .Where(p => p.PayMonth == month && p.PayYear == year && p.Status == "Finalized")
                    .ToList();

                if (finalized.Count == 0)
                {
                    Common.ShowMessage(lblMessage, "No finalized payroll rows to mark as paid.", true);
                    return;
                }

                foreach (var p in finalized)
                {
                    p.Status = "Paid";
                    p.PaidOn = DateTime.Now;

                    if (!db.Payslips.Any(x => x.PayrollId == p.PayrollId))
                    {
                        db.Payslips.InsertOnSubmit(new Organza.App_Code.Payslip
                        {
                            PayrollId = p.PayrollId,
                            IssuedOn = DateTime.Now,
                            Notes = "Auto-issued on payment"
                        });
                    }
                }
                db.SubmitChanges();
                Common.ShowMessage(lblMessage, finalized.Count + " payroll row(s) marked as paid. Payslips issued.", false);
            }

            BindPayroll();
        }

        private void BindPayroll()
        {
            int month = SelectedMonth, year = SelectedYear;
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var list = (from p in db.PayrollRuns
                            join u in db.Users on p.EmployeeId equals u.EmployeeId
                            join d in db.Departments on u.DepartmentId equals d.DepartmentId into dj
                            from d in dj.DefaultIfEmpty()
                            where p.PayMonth == month && p.PayYear == year
                            orderby u.FullName
                            select new
                            {
                                p.PayrollId,
                                u.FullName,
                                DepartmentName = d == null ? "—" : d.DepartmentName,
                                p.BasicPay,
                                p.Allowances,
                                p.GrossPay,
                                p.Deductions,
                                p.NetPay,
                                p.Status,
                                p.ProcessedOn
                            }).ToList();

                gvPayroll.DataSource = list;
                gvPayroll.DataBind();

                litCount.Text = list.Count.ToString();
                litGross.Text = list.Sum(x => x.GrossPay).ToString("N0");
                litDeductions.Text = list.Sum(x => x.Deductions).ToString("N0");
                litNet.Text = list.Sum(x => x.NetPay).ToString("N0");
            }
        }
    }
}

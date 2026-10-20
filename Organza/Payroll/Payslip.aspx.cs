using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Payroll
{
    public partial class PayslipPage : System.Web.UI.Page
    {
        // Simple data properties consumed by the payslip markup
        protected string PeriodText = "—";
        protected string EmployeeName = "—";
        protected int EmployeeId;
        protected string Designation = "—";
        protected string DepartmentName = "—";
        protected string Status = "—";
        protected string StatusBadge = "normal";
        protected string ProcessedOn = "—";
        protected string BasicPay = "0.00";
        protected string HouseAllowance = "0.00";
        protected string TransportAllowance = "0.00";
        protected string MedicalAllowance = "0.00";
        protected string OtherAllowance = "0.00";
        protected string GrossPay = "0.00";
        protected string ProvidentFund = "0.00";
        protected string TaxAmount = "0.00";
        protected string Deductions = "0.00";
        protected string NetPay = "0.00";

        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Payslip";

            bool privileged = Common.CanManagePayroll;
            pnlPicker.Visible = privileged;

            if (!IsPostBack)
            {
                if (privileged) BindEmployees();
                BindMonthYear();
            }

            long payrollId = 0;
            long.TryParse(Request.QueryString["payrollId"], out payrollId);

            if (payrollId > 0)
            {
                LoadPayroll(payrollId);
            }
            else
            {
                LoadCurrentSelection();
            }

            DataBind();
        }

        protected void ddlEmployee_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadCurrentSelection();
            DataBind();
        }

        protected void ddlFilter_Changed(object sender, EventArgs e)
        {
            LoadCurrentSelection();
            DataBind();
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
                for (int i = y - 2; i <= y; i++) ddlYear.Items.Add(i.ToString());
                ddlYear.SelectedValue = y.ToString();
            }
        }

        private void LoadCurrentSelection()
        {
            int empId = Common.CurrentEmployeeId;
            if (Common.CanManagePayroll)
            {
                int selected;
                if (int.TryParse(ddlEmployee.SelectedValue, out selected) && selected > 0) empId = selected;
            }

            int month, year;
            if (!int.TryParse(ddlMonth.SelectedValue, out month)) month = DateTime.Now.Month;
            if (!int.TryParse(ddlYear.SelectedValue, out year)) year = DateTime.Now.Year;

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var payroll = db.PayrollRuns.FirstOrDefault(p =>
                    p.EmployeeId == empId && p.PayMonth == month && p.PayYear == year);

                if (payroll == null)
                {
                    Common.ShowMessage(lblMessage, "No payroll record found for the selected period.", true);
                    ResetLabels();
                }
                else
                {
                    LoadFromPayroll(db, payroll.PayrollId);
                }
            }
        }

        private void LoadPayroll(long payrollId)
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var payroll = db.PayrollRuns.FirstOrDefault(p => p.PayrollId == payrollId);
                if (payroll == null)
                {
                    Common.ShowMessage(lblMessage, "Payslip not found.", true);
                    ResetLabels();
                    return;
                }

                // Non-privileged users can only view their own payslips
                if (!Common.CanManagePayroll && payroll.EmployeeId != Common.CurrentEmployeeId)
                {
                    Common.ShowMessage(lblMessage, "You are not authorised to view this payslip.", true);
                    ResetLabels();
                    return;
                }

                LoadFromPayroll(db, payrollId);
            }
        }

        private void LoadFromPayroll(OrganzaDataContext db, long payrollId)
        {
            var payroll = db.PayrollRuns.First(p => p.PayrollId == payrollId);
            var user = db.Users.FirstOrDefault(u => u.EmployeeId == payroll.EmployeeId);
            var dept = user == null ? null : db.Departments.FirstOrDefault(d => d.DepartmentId == user.DepartmentId);

            var salary = db.EmployeeSalaries
                .Where(s => s.EmployeeId == payroll.EmployeeId && s.IsActive && s.EffectiveFrom <= new DateTime(payroll.PayYear, payroll.PayMonth, 1))
                .OrderByDescending(s => s.EffectiveFrom)
                .FirstOrDefault();

            decimal house = salary == null ? 0 : salary.HouseAllowance;
            decimal transport = salary == null ? 0 : salary.TransportAllowance;
            decimal medical = salary == null ? 0 : salary.MedicalAllowance;
            decimal other = salary == null ? 0 : salary.OtherAllowance;
            decimal pf = salary == null ? 0 : salary.ProvidentFund;
            decimal taxRate = salary == null ? 0 : salary.TaxPercent;
            decimal tax = Math.Round(payroll.GrossPay * taxRate / 100m, 2);

            PeriodText = new DateTime(payroll.PayYear, payroll.PayMonth, 1).ToString("MMMM yyyy");
            EmployeeName = user == null ? "—" : user.FullName;
            EmployeeId = payroll.EmployeeId;
            Designation = user == null ? "—" : user.Designation;
            DepartmentName = dept == null ? "—" : dept.DepartmentName;
            Status = payroll.Status;
            StatusBadge = payroll.Status == "Paid" ? "paid"
                : payroll.Status == "Finalized" ? "finalized" : "draft";
            ProcessedOn = payroll.ProcessedOn.HasValue
                ? payroll.ProcessedOn.Value.ToString("dd MMM yyyy HH:mm")
                : "—";

            BasicPay = payroll.BasicPay.ToString("N2");
            HouseAllowance = house.ToString("N2");
            TransportAllowance = transport.ToString("N2");
            MedicalAllowance = medical.ToString("N2");
            OtherAllowance = other.ToString("N2");
            GrossPay = payroll.GrossPay.ToString("N2");
            ProvidentFund = pf.ToString("N2");
            TaxAmount = tax.ToString("N2");
            Deductions = payroll.Deductions.ToString("N2");
            NetPay = payroll.NetPay.ToString("N2");

            // Ensure a payslip record exists for finalized/paid runs
            if (payroll.Status != "Draft" && !db.Payslips.Any(x => x.PayrollId == payrollId))
            {
                db.Payslips.InsertOnSubmit(new Organza.App_Code.Payslip
                {
                    PayrollId = payrollId,
                    IssuedOn = DateTime.Now,
                    Notes = "Issued from payslip viewer"
                });
                db.SubmitChanges();
            }
        }

        private void ResetLabels()
        {
            PeriodText = "—";
            EmployeeName = "—";
            Status = "—";
            StatusBadge = "normal";
        }
    }
}

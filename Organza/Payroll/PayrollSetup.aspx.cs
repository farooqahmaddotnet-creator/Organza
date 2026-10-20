using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Payroll
{
    public partial class PayrollSetup : System.Web.UI.Page
    {
        private int _editId;

        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureRole(this, "Admin", "HR");
            Page.Title = "Salary Structure";

            if (!IsPostBack)
            {
                BindEmployees();
                txtEffectiveFrom.Text = DateTime.Today.ToString("yyyy-MM-dd");
            }
            else
            {
                int.TryParse(Request.Form["__EVENTTARGET"] ?? "", out _editId);
            }

            BindStructures();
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
                ddlEmployee.Items.Insert(0, new System.Web.UI.WebControls.ListItem("-- Select employee --", "0"));
            }
        }

        protected void ddlEmployee_SelectedIndexChanged(object sender, EventArgs e)
        {
            int empId;
            int.TryParse(ddlEmployee.SelectedValue, out empId);
            if (empId == 0) return;

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var s = db.EmployeeSalaries
                    .Where(x => x.EmployeeId == empId && x.IsActive)
                    .OrderByDescending(x => x.EffectiveFrom)
                    .FirstOrDefault();

                if (s != null)
                {
                    txtBasicPay.Text = s.BasicPay.ToString("0.##");
                    txtHouseAllowance.Text = s.HouseAllowance.ToString("0.##");
                    txtTransportAllowance.Text = s.TransportAllowance.ToString("0.##");
                    txtMedicalAllowance.Text = s.MedicalAllowance.ToString("0.##");
                    txtOtherAllowance.Text = s.OtherAllowance.ToString("0.##");
                    txtProvidentFund.Text = s.ProvidentFund.ToString("0.##");
                    txtTaxPercent.Text = s.TaxPercent.ToString("0.##");
                    txtEffectiveFrom.Text = DateTime.Today.ToString("yyyy-MM-dd");
                    formHeading.InnerHtml = "Update structure — " +
                        System.Net.WebUtility.HtmlEncode(
                            db.Users.FirstOrDefault(u => u.EmployeeId == empId).FullName);
                }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            int empId;
            if (!int.TryParse(ddlEmployee.SelectedValue, out empId) || empId == 0)
            {
                Common.ShowMessage(lblMessage, "Select an employee.", true);
                return;
            }

            decimal basic, house, transport, medical, other, pf, tax;
            if (!decimal.TryParse(txtBasicPay.Text, out basic) || basic < 0)
            {
                Common.ShowMessage(lblMessage, "Enter a valid basic pay.", true);
                return;
            }
            decimal.TryParse(txtHouseAllowance.Text, out house);
            decimal.TryParse(txtTransportAllowance.Text, out transport);
            decimal.TryParse(txtMedicalAllowance.Text, out medical);
            decimal.TryParse(txtOtherAllowance.Text, out other);
            decimal.TryParse(txtProvidentFund.Text, out pf);
            if (!decimal.TryParse(txtTaxPercent.Text, out tax) || tax < 0 || tax > 100) tax = 0;

            DateTime effectiveFrom;
            if (!DateTime.TryParse(txtEffectiveFrom.Text, out effectiveFrom)) effectiveFrom = DateTime.Today;

            try
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var existing = db.EmployeeSalaries
                        .Where(x => x.EmployeeId == empId && x.IsActive)
                        .OrderByDescending(x => x.EffectiveFrom)
                        .FirstOrDefault();

                    if (existing == null)
                    {
                        db.EmployeeSalaries.InsertOnSubmit(new Organza.App_Code.EmployeeSalary
                        {
                            EmployeeId = empId,
                            BasicPay = basic,
                            HouseAllowance = house,
                            TransportAllowance = transport,
                            MedicalAllowance = medical,
                            OtherAllowance = other,
                            ProvidentFund = pf,
                            TaxPercent = tax,
                            EffectiveFrom = effectiveFrom,
                            IsActive = true
                        });
                        Common.ShowMessage(lblMessage, "Salary structure created.", false);
                    }
                    else
                    {
                        // Keep history: deactivate old row if effective date changes, otherwise update in place
                        if (effectiveFrom.Date > existing.EffectiveFrom.Date)
                        {
                            existing.IsActive = false;
                            db.EmployeeSalaries.InsertOnSubmit(new Organza.App_Code.EmployeeSalary
                            {
                                EmployeeId = empId,
                                BasicPay = basic,
                                HouseAllowance = house,
                                TransportAllowance = transport,
                                MedicalAllowance = medical,
                                OtherAllowance = other,
                                ProvidentFund = pf,
                                TaxPercent = tax,
                                EffectiveFrom = effectiveFrom,
                                IsActive = true
                            });
                            Common.ShowMessage(lblMessage, "New salary structure version added.", false);
                        }
                        else
                        {
                            existing.BasicPay = basic;
                            existing.HouseAllowance = house;
                            existing.TransportAllowance = transport;
                            existing.MedicalAllowance = medical;
                            existing.OtherAllowance = other;
                            existing.ProvidentFund = pf;
                            existing.TaxPercent = tax;
                            Common.ShowMessage(lblMessage, "Salary structure updated.", false);
                        }
                    }

                    // Keep Users.BasicSalary in sync
                    var user = db.Users.FirstOrDefault(u => u.EmployeeId == empId);
                    if (user != null) user.BasicSalary = basic;

                    db.SubmitChanges();
                }

                BindStructures();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Save failed: " + ex.Message, true);
            }
        }

        protected void gvStructures_RowCommand(object source, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            int id;
            if (!int.TryParse(e.CommandArgument.ToString(), out id)) return;

            try
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    var s = db.EmployeeSalaries.FirstOrDefault(x => x.EmployeeSalaryId == id);
                    if (s == null) return;

                    if (e.CommandName == "EditRow")
                    {
                        ddlEmployee.SelectedValue = s.EmployeeId.ToString();
                        txtBasicPay.Text = s.BasicPay.ToString("0.##");
                        txtHouseAllowance.Text = s.HouseAllowance.ToString("0.##");
                        txtTransportAllowance.Text = s.TransportAllowance.ToString("0.##");
                        txtMedicalAllowance.Text = s.MedicalAllowance.ToString("0.##");
                        txtOtherAllowance.Text = s.OtherAllowance.ToString("0.##");
                        txtProvidentFund.Text = s.ProvidentFund.ToString("0.##");
                        txtTaxPercent.Text = s.TaxPercent.ToString("0.##");
                        txtEffectiveFrom.Text = s.EffectiveFrom.ToString("yyyy-MM-dd");
                        Common.ShowMessage(lblMessage, "Loaded structure for editing.", false);
                    }
                    else if (e.CommandName == "Deactivate")
                    {
                        s.IsActive = false;
                        db.SubmitChanges();
                        Common.ShowMessage(lblMessage, "Structure deactivated.", false);
                        BindStructures();
                    }
                }
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Action failed: " + ex.Message, true);
            }
        }

        private void BindStructures()
        {
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var list = (from s in db.EmployeeSalaries
                            join u in db.Users on s.EmployeeId equals u.EmployeeId
                            join d in db.Departments on u.DepartmentId equals d.DepartmentId into dj
                            from d in dj.DefaultIfEmpty()
                            where s.IsActive
                            orderby u.FullName
                            select new
                            {
                                s.EmployeeSalaryId,
                                u.FullName,
                                DepartmentName = d == null ? "—" : d.DepartmentName,
                                s.BasicPay,
                                s.HouseAllowance,
                                s.TransportAllowance,
                                s.MedicalAllowance,
                                s.OtherAllowance,
                                s.ProvidentFund,
                                s.TaxPercent,
                                s.EffectiveFrom,
                                s.IsActive
                            })
                            .ToList()
                            .Select(s => new
                            {
                                s.EmployeeSalaryId,
                                s.FullName,
                                s.DepartmentName,
                                s.BasicPay,
                                AllowancesText = (s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance).ToString("N2"),
                                s.ProvidentFund,
                                s.TaxPercent,
                                s.EffectiveFrom,
                                s.IsActive
                            })
                            .ToList();

                gvStructures.DataSource = list;
                gvStructures.DataBind();
            }
        }
    }
}

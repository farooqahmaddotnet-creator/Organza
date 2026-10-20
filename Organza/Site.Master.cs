using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Organza.App_Code;

namespace Organza
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected void Page_Init(object sender, EventArgs e)
        {
            ltStyles.Text = "<link rel=\"stylesheet\" type=\"text/css\" href=\"" +
                            ResolveUrl("~/css/site.css") + "\" />";
            ltScripts.Text = "<script src=\"" + ResolveUrl("~/scripts/jquery-3.7.1.min.js") + "\"></script>" +
                             "<script src=\"" + ResolveUrl("~/scripts/organza.js") + "\"></script>";
        }

        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);
            ltTitle.Text = HttpUtility.HtmlEncode(Page.Title) + " | Organzza";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsAuthenticatedPage()) return;

            string role = Common.CurrentRole;
            if (lnkEmployees != null)
            {
                lnkEmployees.Visible = (role == "Admin");
            }
            if (lnkDepartments != null)
            {
                lnkDepartments.Visible = (role == "Admin");
            }
            if (lnkLeaveApproval != null)
            {
                lnkLeaveApproval.Visible = (role == "Admin" || role == "HR" || role == "Manager");
            }
            if (lnkNoticeCreate != null)
            {
                lnkNoticeCreate.Visible = (role == "Admin" || role == "HR");
            }
            if (lnkPayrollSetup != null)
            {
                lnkPayrollSetup.Visible = (role == "Admin" || role == "HR");
            }
            if (lnkPayrollProcess != null)
            {
                lnkPayrollProcess.Visible = (role == "Admin" || role == "HR");
            }

            DataBind();
        }

        private static bool IsAuthenticatedPage()
        {
            return Common.IsAuthenticated;
        }
    }
}

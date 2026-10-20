using System;
using System.Linq;
using Organza.App_Code;

namespace Organza
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Common.IsAuthenticated)
            {
                Response.Redirect("~/Default.aspx", true);
            }

            if (Request.QueryString["logout"] == "1")
            {
                Common.SignOut();
                Common.ShowMessage(lblMessage, "You have been signed out.", false);
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string userName = (txtUserName.Text ?? "").Trim();
            string password = txtPassword.Text ?? "";

            if (userName.Length == 0 || password.Length == 0)
            {
                Common.ShowMessage(lblMessage, "Please enter user name and password.", true);
                return;
            }

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                User user = db.Users
                    .FirstOrDefault(u => u.UserName == userName && u.IsActive);

                if (user == null || user.PasswordHash != Common.ComputeHash(user.Salt, password))
                {
                    Common.ShowMessage(lblMessage, "Invalid user name or password.", true);
                    return;
                }

                Common.SignIn(user);
                Response.Redirect("~/Default.aspx", true);
            }
        }
    }
}

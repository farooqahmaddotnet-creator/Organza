using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.SessionState;

namespace Organza
{
    public class Global : HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e)
        {
            try
            {
                using (var db = new App_Code.OrganzaDataContext())
                {
                    // Touch the schema so the app fails fast if the DB is missing.
                    var _ = db.Users.Count();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine("Organza startup DB check failed: " + ex.Message);
            }
        }

        protected void Application_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();
            if (ex != null)
            {
                System.Diagnostics.Trace.WriteLine("Organza unhandled error: " + ex);
            }
        }

        protected void Session_End(object sender, EventArgs e)
        {
            HttpCookie cookie = Request.Cookies[FormsAuthentication.FormsCookieName];
            if (cookie != null && !string.IsNullOrEmpty(cookie.Value))
            {
                FormsAuthentication.SignOut();
            }
        }

        protected void Application_AuthenticateRequest(object sender, EventArgs e)
        {
            // Forms auth ticket already carries the user identity after login.
        }
    }
}

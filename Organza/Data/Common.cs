using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.Security;

namespace Organza.App_Code
{
    /// <summary>
    /// Application-wide helpers: security, session, ADO.NET access.
    /// </summary>
    public static class Common
    {
        public const string SaltPrefix = "ORGANZA";
        public const string SessionKeyEmployeeId = "EmpId";
        public const string SessionKeyUserName = "EmpUserName";
        public const string SessionKeyFullName = "EmpFullName";
        public const string SessionKeyRole = "EmpRole";
        public const string SessionKeyDepartmentId = "EmpDeptId";

        public static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["OrganzaDB"].ConnectionString; }
        }

        public static OrganzaDataContext CreateDataContext()
        {
            return new OrganzaDataContext();
        }

        #region Security

        public static string ComputeHash(string salt, string password)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(salt + password));
                return Convert.ToBase64String(bytes);
            }
        }

        public static string GenerateSalt()
        {
            byte[] buf = new byte[16];
            using (RNGCryptoServiceProvider rng = new RNGCryptoServiceProvider())
            {
                rng.GetBytes(buf);
            }
            return Convert.ToBase64String(buf);
        }

        public static void SignIn(User user)
        {
            HttpContext.Current.Session[SessionKeyEmployeeId] = user.EmployeeId;
            HttpContext.Current.Session[SessionKeyUserName] = user.UserName;
            HttpContext.Current.Session[SessionKeyFullName] = user.FullName;
            HttpContext.Current.Session[SessionKeyRole] = user.Role;
            HttpContext.Current.Session[SessionKeyDepartmentId] = user.DepartmentId;

            FormsAuthentication.RedirectFromLoginPage(user.UserName, false);

            // Also persist a lightweight auth cookie for API handlers.
            FormsAuthenticationTicket ticket = new FormsAuthenticationTicket(
                1,
                user.UserName,
                DateTime.Now,
                DateTime.Now.AddMinutes(480),
                true,
                user.Role);
            string enc = FormsAuthentication.Encrypt(ticket);
            HttpCookie cookie = new HttpCookie(FormsAuthentication.FormsCookieName, enc);
            cookie.HttpOnly = true;
            HttpContext.Current.Response.Cookies.Add(cookie);
        }

        public static void SignOut()
        {
            HttpContext.Current.Session.Abandon();
            FormsAuthentication.SignOut();
            HttpCookie cookie = new HttpCookie(FormsAuthentication.FormsCookieName, "");
            cookie.Expires = DateTime.Now.AddDays(-1);
            HttpContext.Current.Response.Cookies.Add(cookie);
        }

        public static int CurrentEmployeeId
        {
            get
            {
                object v = HttpContext.Current.Session[SessionKeyEmployeeId];
                return v == null ? 0 : Convert.ToInt32(v);
            }
        }

        public static string CurrentUserName
        {
            get
            {
                object v = HttpContext.Current.Session[SessionKeyUserName];
                return v == null ? "" : v.ToString();
            }
        }

        public static string CurrentFullName
        {
            get
            {
                object v = HttpContext.Current.Session[SessionKeyFullName];
                return v == null ? "" : v.ToString();
            }
        }

        public static string CurrentRole
        {
            get
            {
                object v = HttpContext.Current.Session[SessionKeyRole];
                return v == null ? "" : v.ToString();
            }
        }

        public static bool IsAuthenticated
        {
            get { return CurrentEmployeeId > 0; }
        }

        public static bool IsAdmin
        {
            get { return CurrentRole == "Admin"; }
        }

        public static bool IsHR
        {
            get { return CurrentRole == "HR"; }
        }

        public static bool IsManager
        {
            get { return CurrentRole == "Manager"; }
        }

        public static bool IsEmployee
        {
            get { return CurrentRole == "Employee"; }
        }

        public static bool IsHRorAdmin
        {
            get { return IsHR || IsAdmin; }
        }

        public static bool CanManageAttendance
        {
            get { return IsHR || IsAdmin || IsManager; }
        }

        public static bool CanApproveLeave
        {
            get { return IsHR || IsAdmin || IsManager; }
        }

        public static bool CanManagePayroll
        {
            get { return IsHR || IsAdmin; }
        }

        /// <summary>
        /// Redirects to login if the session is not authenticated (Web Forms code-behind protection
        /// in addition to the &lt;authorization&gt; section in Web.config).
        /// </summary>
        public static void EnsureAuthenticated(System.Web.UI.Page page)
        {
            if (!IsAuthenticated)
            {
                page.Response.Redirect(FormsAuthentication.LoginUrl, true);
            }
        }

        public static void EnsureRole(System.Web.UI.Page page, params string[] roles)
        {
            EnsureAuthenticated(page);
            if (roles == null || roles.Length == 0) return;
            foreach (string r in roles)
            {
                if (string.Equals(CurrentRole, r, StringComparison.OrdinalIgnoreCase)) return;
            }
            page.Response.Redirect("~/Default.aspx", true);
        }

        public static void ShowMessage(System.Web.UI.WebControls.Label label, string message, bool isError)
        {
            label.Text = HttpUtility.HtmlEncode(message);
            label.CssClass = isError ? "msg msg-error" : "msg msg-success";
        }

        #endregion

        #region ADO.NET helpers

        /// <summary>
        /// Executes a scalar query and returns the first column of the first row.
        /// </summary>
        public static object ExecuteScalar(string sql, params SqlParameter[] args)
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                if (args != null) cmd.Parameters.AddRange(args);
                con.Open();
                return cmd.ExecuteScalar();
            }
        }

        /// <summary>
        /// Executes a non-query command and returns affected rows.
        /// </summary>
        public static int ExecuteNonQuery(string sql, params SqlParameter[] args)
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                if (args != null) cmd.Parameters.AddRange(args);
                con.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        /// <summary>
        /// Fills and returns a DataSet via ADO.NET.
        /// </summary>
        public static DataSet GetDataSet(string sql, params SqlParameter[] args)
        {
            DataSet ds = new DataSet();
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                if (args != null) cmd.Parameters.AddRange(args);
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(ds);
                }
            }
            return ds;
        }

        /// <summary>
        /// Returns an IDataReader (caller must dispose).
        /// </summary>
        public static SqlDataReader ExecuteReader(string sql, params SqlParameter[] args)
        {
            SqlConnection con = new SqlConnection(ConnectionString);
            SqlCommand cmd = new SqlCommand(sql, con);
            if (args != null) cmd.Parameters.AddRange(args);
            con.Open();
            return cmd.ExecuteReader(CommandBehavior.CloseConnection);
        }

        public static int GetInt(object value, int defaultValue)
        {
            if (value == null || value == DBNull.Value) return defaultValue;
            int n;
            return int.TryParse(value.ToString(), out n) ? n : defaultValue;
        }

        public static decimal GetDecimal(object value, decimal defaultValue)
        {
            if (value == null || value == DBNull.Value) return defaultValue;
            decimal n;
            return decimal.TryParse(value.ToString(), out n) ? n : defaultValue;
        }

        public static string SafeString(object value)
        {
            return value == null || value == DBNull.Value ? "" : value.ToString();
        }

        public static decimal CalculateLeaveDays(DateTime from, DateTime to)
        {
            if (to < from) return 0;
            int days = (to.Date - from.Date).Days + 1;
            return days;
        }

        public static int DaysInMonth(int month, int year)
        {
            return DateTime.DaysInMonth(year, month);
        }

        #endregion
    }
}

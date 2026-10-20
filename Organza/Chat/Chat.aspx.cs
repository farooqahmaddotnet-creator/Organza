using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Chat
{
    public partial class ChatPage : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Organzza Chat";

            if (!IsPostBack)
            {
                BindPeople();
                BindRooms();
            }

            // Values consumed by scripts/organza.js
            Page.ClientScript.RegisterClientScriptBlock(
                GetType(),
                "OrganzaChatBootstrap",
                "window.OrganzaUserEmpId = " + Common.CurrentEmployeeId + ";" +
                "window.OrganzaChatApi = 'ChatApi.ashx';",
                true);
        }

        private void BindPeople()
        {
            int me = Common.CurrentEmployeeId;
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var people = db.Users
                    .Where(u => u.IsActive && u.EmployeeId != me)
                    .OrderBy(u => u.FullName)
                    .Select(u => new
                    {
                        u.EmployeeId,
                        u.FullName,
                        u.Role,
                        u.Designation
                    })
                    .ToList();

                rptPeople.DataSource = people;
                rptPeople.DataBind();
            }
        }

        private void BindRooms()
        {
            int me = Common.CurrentEmployeeId;
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var roomIds = db.ChatRoomMembers
                    .Where(m => m.EmployeeId == me)
                    .Select(m => m.RoomId)
                    .ToList();

                var rooms = db.ChatRooms
                    .Where(r => roomIds.Contains(r.RoomId))
                    .OrderBy(r => r.RoomName)
                    .Select(r => new { r.RoomId, r.RoomName })
                    .ToList();

                rptRooms.DataSource = rooms;
                rptRooms.DataBind();
            }
        }
    }
}

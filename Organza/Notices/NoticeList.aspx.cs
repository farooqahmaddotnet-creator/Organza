using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Notices
{
    public partial class NoticeList : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureAuthenticated(this);
            Page.Title = "Notice Board";
            lnkCreate.Visible = Common.IsHRorAdmin;

            if (!IsPostBack)
            {
                BindNotices();
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            BindNotices();
        }

        protected void ddlFilter_Changed(object sender, EventArgs e)
        {
            BindNotices();
        }

        protected void btnMarkAllRead_Click(object sender, EventArgs e)
        {
            int empId = Common.CurrentEmployeeId;
            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var currentRead = db.NoticeReads
                    .Where(r => r.EmployeeId == empId)
                    .Select(r => r.NoticeId)
                    .ToList();

                var unread = db.Notices
                    .Where(n => n.IsActive && !currentRead.Contains(n.NoticeId))
                    .Select(n => n.NoticeId)
                    .ToList();

                foreach (long id in unread)
                {
                    db.NoticeReads.InsertOnSubmit(new Organza.App_Code.NoticeRead
                    {
                        NoticeId = id,
                        EmployeeId = empId,
                        ReadOn = DateTime.Now
                    });
                }
                db.SubmitChanges();
            }

            Common.ShowMessage(lblMessage, "All notices marked as read.", false);
            BindNotices();
        }

        protected void rptNotices_ItemDataBound(object sender, System.Web.UI.WebControls.RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != System.Web.UI.WebControls.ListItemType.Item &&
                e.Item.ItemType != System.Web.UI.WebControls.ListItemType.AlternatingItem) return;

            var btnDelete = e.Item.FindControl("btnDelete") as System.Web.UI.WebControls.Button;
            if (btnDelete != null)
            {
                btnDelete.Visible = Common.IsHRorAdmin;
            }
        }

        protected void rptNotices_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            long noticeId;
            if (!long.TryParse(e.CommandArgument.ToString(), out noticeId)) return;

            try
            {
                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    if (e.CommandName == "MarkRead")
                    {
                        int empId = Common.CurrentEmployeeId;
                        bool exists = db.NoticeReads.Any(r => r.NoticeId == noticeId && r.EmployeeId == empId);
                        if (!exists)
                        {
                            db.NoticeReads.InsertOnSubmit(new Organza.App_Code.NoticeRead
                            {
                                NoticeId = noticeId,
                                EmployeeId = empId,
                                ReadOn = DateTime.Now
                            });
                            db.SubmitChanges();
                        }
                        Common.ShowMessage(lblMessage, "Notice marked as read.", false);
                    }
                    else if (e.CommandName == "Delete")
                    {
                        if (!Common.IsHRorAdmin) return;
                        var notice = db.Notices.FirstOrDefault(n => n.NoticeId == noticeId);
                        if (notice != null)
                        {
                            db.Notices.DeleteOnSubmit(notice);
                            db.SubmitChanges();
                        }
                        Common.ShowMessage(lblMessage, "Notice deleted.", false);
                    }
                }

                BindNotices();
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Action failed: " + ex.Message, true);
            }
        }

        private void BindNotices()
        {
            string category = ddlCategory.SelectedValue;
            string keyword = (txtKeyword.Text ?? "").Trim();
            int empId = Common.CurrentEmployeeId;
            string role = Common.CurrentRole;
            DateTime now = DateTime.Now;

            using (OrganzaDataContext db = Common.CreateDataContext())
            {
                var readIds = db.NoticeReads
                    .Where(r => r.EmployeeId == empId)
                    .Select(r => r.NoticeId)
                    .ToList();

                bool hasCategory = string.IsNullOrEmpty(category);
                bool hasKeyword = string.IsNullOrEmpty(keyword);

                var q = from n in db.Notices
                        join u in db.Users on n.CreatedBy equals u.EmployeeId
                        where n.IsActive
                              && (n.PublishFrom == null || n.PublishFrom <= now)
                              && (n.PublishTo == null || n.PublishTo >= now)
                              && (hasCategory || n.Category == category)
                              && (hasKeyword ||
                                  n.Title.Contains(keyword) ||
                                  n.Content.Contains(keyword))
                        orderby n.Priority == "Critical" ? 0 : n.Priority == "High" ? 1 : n.Priority == "Normal" ? 2 : 3,
                                 n.CreatedOn descending
                        select new
                        {
                            n.NoticeId,
                            n.Title,
                            n.Content,
                            n.Category,
                            n.Priority,
                            n.TargetRole,
                            n.CreatedOn,
                            CreatorName = u.FullName
                        };

                var items = q.ToList()
                    .Where(n => n.TargetRole == null ||
                                string.Equals(n.TargetRole, role, StringComparison.OrdinalIgnoreCase))
                    .Select(n => new
                    {
                        n.NoticeId,
                        n.Title,
                        n.Content,
                        n.Category,
                        n.Priority,
                        n.CreatedOn,
                        n.CreatorName,
                        IsUnread = !readIds.Contains(n.NoticeId),
                        PriorityBadge = n.Priority == "Critical" ? "critical"
                            : n.Priority == "High" ? "high"
                            : n.Priority == "Low" ? "low" : "normal",
                        TargetRoleText = string.IsNullOrEmpty(n.TargetRole) ? "" : " · for " + n.TargetRole + "s"
                    })
                    .ToList();

                rptNotices.DataSource = items;
                rptNotices.DataBind();
                pnlEmpty.Visible = items.Count == 0;
            }
        }
    }
}

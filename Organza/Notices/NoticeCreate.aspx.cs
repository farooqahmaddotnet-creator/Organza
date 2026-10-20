using System;
using System.Linq;
using Organza.App_Code;

namespace Organza.Notices
{
    public partial class NoticeCreate : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.EnsureRole(this, "Admin", "HR");
            Page.Title = "Create Notice";

            if (!IsPostBack)
            {
                txtPublishFrom.Text = DateTime.Today.ToString("yyyy-MM-dd");
            }
        }

        protected void btnPublish_Click(object sender, EventArgs e)
        {
            try
            {
                string title = (txtTitle.Text ?? "").Trim();
                string content = (txtContent.Text ?? "").Trim();

                if (title.Length < 3)
                {
                    Common.ShowMessage(lblMessage, "Please enter a title (at least 3 characters).", true);
                    return;
                }
                if (content.Length < 10)
                {
                    Common.ShowMessage(lblMessage, "Please enter notice content (at least 10 characters).", true);
                    return;
                }

                DateTime? from = null, to = null;
                DateTime parsed;
                if (!string.IsNullOrWhiteSpace(txtPublishFrom.Text) && DateTime.TryParse(txtPublishFrom.Text, out parsed))
                    from = parsed.Date;
                if (!string.IsNullOrWhiteSpace(txtPublishTo.Text) && DateTime.TryParse(txtPublishTo.Text, out parsed))
                    to = parsed.Date;

                if (from.HasValue && to.HasValue && to.Value < from.Value)
                {
                    Common.ShowMessage(lblMessage, "Publish-to date must be on or after publish-from date.", true);
                    return;
                }

                using (OrganzaDataContext db = Common.CreateDataContext())
                {
                    db.Notices.InsertOnSubmit(new Organza.App_Code.Notice
                    {
                        Title = title,
                        Content = content,
                        Category = ddlCategory.SelectedValue,
                        Priority = ddlPriority.SelectedValue,
                        TargetRole = string.IsNullOrWhiteSpace(ddlTargetRole.SelectedValue) ? null : ddlTargetRole.SelectedValue,
                        CreatedBy = Common.CurrentEmployeeId,
                        CreatedOn = DateTime.Now,
                        PublishFrom = from,
                        PublishTo = to,
                        IsActive = true
                    });
                    db.SubmitChanges();
                }

                Common.ShowMessage(lblMessage, "Notice published successfully.", false);
                txtTitle.Text = "";
                txtContent.Text = "";
                txtPublishFrom.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtPublishTo.Text = "";
            }
            catch (Exception ex)
            {
                Common.ShowMessage(lblMessage, "Publish failed: " + ex.Message, true);
            }
        }
    }
}

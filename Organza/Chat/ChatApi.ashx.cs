using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Text;
using System.Web;
using System.Web.Security;
using Organza.App_Code;

namespace Organza.Chat
{
    /// <summary>
    /// jQuery AJAX endpoint for Organzza Chat.
    /// Uses ADO.NET (SqlConnection / SqlCommand / SqlDataReader) exclusively.
    /// </summary>
    public class ChatApi : IHttpHandler, System.Web.SessionState.IRequiresSessionState
    {
        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json; charset=utf-8";

            int currentUserId = ResolveUserId(context);
            if (currentUserId <= 0)
            {
                WriteJson(context, "{\"error\":\"Not authenticated\"}");
                return;
            }

            string action = (context.Request["action"] ?? "").ToLowerInvariant();

            try
            {
                switch (action)
                {
                    case "fetch":
                        HandleFetch(context, currentUserId);
                        break;
                    case "send":
                        HandleSend(context, currentUserId);
                        break;
                    case "unread":
                        HandleUnread(context, currentUserId);
                        break;
                    default:
                        WriteJson(context, "{\"error\":\"Unknown action\"}");
                        break;
                }
            }
            catch (Exception ex)
            {
                WriteJson(context, "{\"error\":" + JsonString(ex.Message) + "}");
            }
        }

        private static int ResolveUserId(HttpContext context)
        {
            if (context.Session != null && context.Session[Common.SessionKeyEmployeeId] != null)
            {
                return Convert.ToInt32(context.Session[Common.SessionKeyEmployeeId]);
            }

            HttpCookie cookie = context.Request.Cookies[FormsAuthentication.FormsCookieName];
            if (cookie != null && !string.IsNullOrEmpty(cookie.Value))
            {
                try
                {
                    FormsAuthenticationTicket ticket = FormsAuthentication.Decrypt(cookie.Value);
                    if (ticket != null && !string.IsNullOrEmpty(ticket.Name))
                    {
                        const string sql = "SELECT EmployeeId FROM dbo.Users WHERE UserName = @u AND IsActive = 1";
                        object id = Common.ExecuteScalar(sql, new SqlParameter("@u", ticket.Name));
                        if (id != null) return Convert.ToInt32(id);
                    }
                }
                catch
                {
                    // fall through
                }
            }
            return 0;
        }

        private void HandleFetch(HttpContext context, int currentUserId)
        {
            int contactId = 0;
            int.TryParse(context.Request["contactId"], out contactId);
            long roomId = 0;
            long.TryParse(context.Request["roomId"], out roomId);
            long afterId = 0;
            long.TryParse(context.Request["afterId"], out afterId);

            var messages = new List<object>();

            if (contactId != 0 || roomId != 0)
            {
                const string sql = @"
SELECT m.MessageId, m.SenderId, u.FullName AS SenderName,
       m.Message, m.SentOn, m.IsRead
FROM dbo.ChatMessages m
INNER JOIN dbo.Users u ON u.EmployeeId = m.SenderId
WHERE m.SentOn >= DATEADD(DAY, -7, GETDATE())
  AND ((@roomId > 0 AND m.RoomId = @roomId)
       OR (@roomId = 0 AND ((m.SenderId = @me AND m.ReceiverId = @contact)
            OR (m.SenderId = @contact AND m.ReceiverId = @me))))
  AND m.MessageId > @afterId
ORDER BY m.SentOn ASC, m.MessageId ASC";

                using (SqlConnection con = new SqlConnection(Common.ConnectionString))
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@roomId", roomId);
                    cmd.Parameters.AddWithValue("@contact", contactId);
                    cmd.Parameters.AddWithValue("@me", currentUserId);
                    cmd.Parameters.AddWithValue("@afterId", afterId);

                    con.Open();
                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        while (rdr.Read())
                        {
                            messages.Add(new
                            {
                                id = rdr.GetInt64(0),
                                senderId = rdr.GetInt32(1),
                                senderName = rdr.GetString(2),
                                message = rdr.GetString(3),
                                sentOn = rdr.GetDateTime(4).ToString("dd MMM HH:mm"),
                                isRead = rdr.GetBoolean(5)
                            });
                        }
                    }
                }

                if (contactId > 0)
                {
                    const string markSql = @"
UPDATE dbo.ChatMessages
SET IsRead = 1, ReadOn = GETDATE()
WHERE ReceiverId = @me AND SenderId = @contact AND IsRead = 0";
                    Common.ExecuteNonQuery(markSql,
                        new SqlParameter("@me", currentUserId),
                        new SqlParameter("@contact", contactId));
                }
            }

            long lastMessageId = afterId;
            var sb = new StringBuilder();
            sb.Append("{\"messages\":[");
            bool first = true;
            foreach (object m in messages)
            {
                Type mt = m.GetType();
                if (!first) sb.Append(",");
                first = false;
                sb.Append("{\"id\":").Append(Convert.ToInt64(mt.GetProperty("id").GetValue(m, null)));
                sb.Append(",\"senderId\":").Append(Convert.ToInt32(mt.GetProperty("senderId").GetValue(m, null)));
                sb.Append(",\"senderName\":").Append(JsonString(Convert.ToString(mt.GetProperty("senderName").GetValue(m, null))));
                sb.Append(",\"message\":").Append(JsonString(Convert.ToString(mt.GetProperty("message").GetValue(m, null))));
                sb.Append(",\"sentOn\":").Append(JsonString(Convert.ToString(mt.GetProperty("sentOn").GetValue(m, null))));
                object isRead = mt.GetProperty("isRead").GetValue(m, null);
                sb.Append(",\"isRead\":").Append(isRead != null && Convert.ToBoolean(isRead) ? "true" : "false");
                sb.Append("}");
                lastMessageId = Convert.ToInt64(mt.GetProperty("id").GetValue(m, null));
            }
            sb.Append("],\"unreadCount\":").Append(CountUnread(currentUserId));
            sb.Append(",\"lastMessageId\":").Append(lastMessageId);
            sb.Append("}");
            WriteJson(context, sb.ToString());
        }

        private void HandleSend(HttpContext context, int currentUserId)
        {
            int contactId = 0;
            int.TryParse(context.Request["contactId"], out contactId);
            long roomId = 0;
            long.TryParse(context.Request["roomId"], out roomId);
            string message = (context.Request["message"] ?? "").Trim();

            if (message.Length == 0)
            {
                WriteJson(context, "{\"error\":\"Empty message\"}");
                return;
            }
            if (message.Length > 1000) message = message.Substring(0, 1000);
            if (contactId == 0 && roomId == 0)
            {
                WriteJson(context, "{\"error\":\"No recipient selected\"}");
                return;
            }

            const string sql = @"
INSERT INTO dbo.ChatMessages (SenderId, ReceiverId, RoomId, Message, SentOn, IsRead)
VALUES (@sender, @receiver, @room, @message, GETDATE(), 0);
SELECT CAST(SCOPE_IDENTITY() AS BIGINT);";

            long newId = 0;
            using (SqlConnection con = new SqlConnection(Common.ConnectionString))
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@sender", currentUserId);
                cmd.Parameters.AddWithValue("@receiver", contactId > 0 ? (object)contactId : DBNull.Value);
                cmd.Parameters.AddWithValue("@room", roomId > 0 ? (object)roomId : DBNull.Value);
                cmd.Parameters.AddWithValue("@message", message);
                con.Open();
                object scalar = cmd.ExecuteScalar();
                if (scalar != null && scalar != DBNull.Value) newId = Convert.ToInt64(scalar);
            }

            WriteJson(context, "{\"messageId\":" + newId + "}");
        }

        private void HandleUnread(HttpContext context, int currentUserId)
        {
            WriteJson(context, "{\"unreadCount\":" + CountUnread(currentUserId) + "}");
        }

        private static int CountUnread(int currentUserId)
        {
            const string sql = @"
SELECT COUNT(*)
FROM dbo.ChatMessages
WHERE IsRead = 0
  AND (ReceiverId = @me
       OR (RoomId > 0 AND SenderId <> @me
           AND EXISTS (SELECT 1 FROM dbo.ChatRoomMembers m
                       WHERE m.RoomId = ChatMessages.RoomId AND m.EmployeeId = @me)))";

            object count = Common.ExecuteScalar(sql, new SqlParameter("@me", currentUserId));
            return count == null ? 0 : Convert.ToInt32(count);
        }

        private static void WriteJson(HttpContext context, string json)
        {
            context.Response.Write(json);
        }

        private static string JsonString(string value)
        {
            if (value == null) return "null";
            var sb = new StringBuilder(value.Length + 16);
            sb.Append('"');
            foreach (char c in value)
            {
                switch (c)
                {
                    case '"': sb.Append("\\\""); break;
                    case '\\': sb.Append("\\\\"); break;
                    case '\b': sb.Append("\\b"); break;
                    case '\f': sb.Append("\\f"); break;
                    case '\n': sb.Append("\\n"); break;
                    case '\r': sb.Append("\\r"); break;
                    case '\t': sb.Append("\\t"); break;
                    default:
                        if (c < 0x20)
                        {
                            sb.Append("\\u").Append(((int)c).ToString("x4"));
                        }
                        else
                        {
                            sb.Append(c);
                        }
                        break;
                }
            }
            sb.Append('"');
            return sb.ToString();
        }

        public bool IsReusable
        {
            get { return false; }
        }
    }
}
